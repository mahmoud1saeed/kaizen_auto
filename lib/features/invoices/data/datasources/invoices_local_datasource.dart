import 'dart:async';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/invoice_entity.dart';

/// Joined read model pairing an [Invoice] row with its optional [Party] row.
class InvoiceWithPartyRow {
  const InvoiceWithPartyRow({required this.invoice, required this.party});

  final Invoice invoice;
  final Party? party;
}

/// Full local read model for the invoice details view.
class InvoiceDetailsRow {
  const InvoiceDetailsRow({
    required this.invoice,
    required this.party,
    required this.items,
    required this.payments,
  });

  final Invoice invoice;
  final Party? party;
  final List<InvoiceItem> items;
  final List<Payment> payments;
}

/// Local Drift data source coordinating `InvoicesDao`, `ProductsDao`,
/// `StockMovementsDao`, `PartiesDao`, and `PaymentsDao` atomically.
class InvoicesLocalDataSource {
  const InvoicesLocalDataSource({
    required this._database,
    required this._invoicesDao,
    required this._productsDao,
    required this._stockMovementsDao,
    required this._partiesDao,
    required this._paymentsDao,
  });

  final AppDatabase _database;
  final InvoicesDao _invoicesDao;
  final ProductsDao _productsDao;
  final StockMovementsDao _stockMovementsDao;
  final PartiesDao _partiesDao;
  final PaymentsDao _paymentsDao;

  /// Reactively watches all invoices joined with their optional party record.
  Stream<List<InvoiceWithPartyRow>> watchInvoices() {
    final query =
        _database.select(_database.invoices).join([
          leftOuterJoin(
            _database.parties,
            _database.parties.id.equalsExp(_database.invoices.partyId),
          ),
        ])..orderBy([
          OrderingTerm.desc(_database.invoices.createdAt),
          OrderingTerm.desc(_database.invoices.id),
        ]);

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => InvoiceWithPartyRow(
              invoice: row.readTable(_database.invoices),
              party: row.readTableOrNull(_database.parties),
            ),
          )
          .toList(growable: false),
    );
  }

  /// Reactively watches an invoice alongside its items and linked payments.
  Stream<InvoiceDetailsRow?> watchInvoiceDetails(int invoiceId) {
    final controller = StreamController<InvoiceDetailsRow?>();
    StreamSubscription<TypedResult?>? invoiceSub;
    StreamSubscription<List<InvoiceItem>>? itemsSub;
    StreamSubscription<List<Payment>>? paymentsSub;

    Invoice? latestInvoice;
    Party? latestParty;
    List<InvoiceItem>? latestItems;
    List<Payment>? latestPayments;
    bool hasInvoiceEvent = false;

    void emitIfReady() {
      if (controller.isClosed || !hasInvoiceEvent) return;
      final invoice = latestInvoice;
      if (invoice == null) {
        controller.add(null);
        return;
      }
      if (latestItems == null || latestPayments == null) return;
      controller.add(
        InvoiceDetailsRow(
          invoice: invoice,
          party: latestParty,
          items: latestItems!,
          payments: latestPayments!,
        ),
      );
    }

    final invoiceQuery = _database.select(_database.invoices).join([
      leftOuterJoin(
        _database.parties,
        _database.parties.id.equalsExp(_database.invoices.partyId),
      ),
    ])..where(_database.invoices.id.equals(invoiceId));

    invoiceSub = invoiceQuery.watchSingleOrNull().listen(
      (row) {
        hasInvoiceEvent = true;
        latestInvoice = row?.readTable(_database.invoices);
        latestParty = row?.readTableOrNull(_database.parties);
        emitIfReady();
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!controller.isClosed) controller.addError(error, stackTrace);
      },
    );

    itemsSub = _invoicesDao
        .watchItemsForInvoice(invoiceId)
        .listen(
          (items) {
            latestItems = items;
            emitIfReady();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) controller.addError(error, stackTrace);
          },
        );

    paymentsSub = _paymentsDao
        .watchByInvoice(invoiceId)
        .listen(
          (payments) {
            latestPayments = payments;
            emitIfReady();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) controller.addError(error, stackTrace);
          },
        );

    controller.onCancel = () async {
      await invoiceSub?.cancel();
      await itemsSub?.cancel();
      await paymentsSub?.cancel();
    };

    return controller.stream;
  }

  Stream<List<Party>> watchParties(PartyType type) =>
      _partiesDao.watchByType(type);

  Stream<List<Product>> watchActiveProducts() => _productsDao.watchActive();

  Future<Party> insertParty({
    required String name,
    required PartyType type,
    String? phone,
    String? notes,
  }) async {
    final id = await _partiesDao.insertParty(
      PartiesCompanion.insert(
        name: name,
        type: type,
        phone: Value(phone),
        notes: Value(notes),
      ),
    );
    final created = await _partiesDao.getById(id);
    if (created == null) {
      throw const InvoicesDataException('تعذر استرجاع بيانات الطرف الجديد');
    }
    return created;
  }

  /// Atomically validates stock, inserts invoice + line items with product name
  /// snapshots, updates product quantities, records stock movements, and logs
  /// an initial payment when `paidAmount > 0 && partyId != null`.
  Future<InvoiceWithPartyRow> createInvoiceAtomically({
    required InvoiceType type,
    required int? partyId,
    required List<CreateInvoiceLineInput> items,
    required double discount,
    required PaymentStatus paymentStatus,
    required double paidAmount,
  }) {
    return _database.transaction(() async {
      if (items.isEmpty) {
        throw const InvoicesDataException(
          'أضف صنفاً واحداً على الأقل قبل حفظ الفاتورة',
        );
      }

      Party? party;
      if (partyId != null) {
        party = await _partiesDao.getById(partyId);
        if (party == null) {
          throw const InvoicesDataException('العميل أو المورد غير موجود');
        }
      }

      if (paymentStatus != PaymentStatus.paid && party == null) {
        final partyLabel = type == InvoiceType.sale ? 'العميل' : 'المورد';
        throw InvoicesDataException(
          'اختيار $partyLabel إجباري في حالة الدفع الجزئي أو الآجل',
        );
      }

      // Aggregate requested quantity per product to guarantee no negative stock
      // even if a product appears more than once in the payload.
      final requestedQtyByProduct = <int, double>{};
      final productsById = <int, Product>{};
      for (final item in items) {
        if (item.quantity <= 0) {
          throw const InvoicesDataException(
            'يجب أن تكون كمية كل صنف أكبر من صفر',
          );
        }
        if (item.unitPrice < 0) {
          throw const InvoicesDataException(
            'لا يمكن أن يكون سعر الوحدة قيمة سالبة',
          );
        }
        final product =
            productsById[item.productId] ??
            await _productsDao.getById(item.productId);
        if (product == null || product.isArchived) {
          throw const InvoicesDataException('أحد الأصناف غير موجود أو مؤرشف');
        }
        productsById[item.productId] = product;
        requestedQtyByProduct[item.productId] =
            (requestedQtyByProduct[item.productId] ?? 0) + item.quantity;
      }

      if (type == InvoiceType.sale) {
        for (final entry in requestedQtyByProduct.entries) {
          final product = productsById[entry.key]!;
          final requested = entry.value;
          if (requested > product.quantity) {
            throw InvoicesDataException(
              'الكمية المتاحة من "${product.name}" غير كافية '
              '(المتاح: ${_fmtQty(product.quantity)}، المطلوب: ${_fmtQty(requested)})',
            );
          }
        }
      }

      double subtotal = 0;
      for (final item in items) {
        subtotal += item.quantity * item.unitPrice;
      }

      if (discount < 0 || discount > subtotal) {
        throw const InvoicesDataException(
          'قيمة الخصم لا يمكن أن تتجاوز المجموع الفرعي',
        );
      }

      final total = subtotal - discount;
      if (total <= 0) {
        throw const InvoicesDataException(
          'الإجمالي النهائي للفاتورة يجب أن يكون أكبر من صفر',
        );
      }

      final double normalizedPaid;
      switch (paymentStatus) {
        case PaymentStatus.paid:
          normalizedPaid = total;
        case PaymentStatus.credit:
          normalizedPaid = 0;
        case PaymentStatus.partial:
          if (paidAmount <= 0 || paidAmount >= total) {
            throw const InvoicesDataException(
              'المبلغ المدفوع في الدفع الجزئي يجب أن يكون أكبر من صفر وأقل من الإجمالي النهائي',
            );
          }
          normalizedPaid = paidAmount;
      }

      final remaining = total - normalizedPaid;
      final invoiceNumber = await _generateInvoiceNumber(type);

      final invoiceId = await _invoicesDao.insertInvoice(
        InvoicesCompanion.insert(
          invoiceNumber: invoiceNumber,
          type: type,
          partyId: Value(party?.id),
          subtotal: subtotal,
          discount: Value(discount),
          total: total,
          paidAmount: Value(normalizedPaid),
          remainingAmount: remaining,
          paymentStatus: paymentStatus,
          createdAt: Value(DateTime.now()),
        ),
      );

      final itemCompanions = items
          .map(
            (item) => InvoiceItemsCompanion.insert(
              invoiceId: invoiceId,
              productId: item.productId,
              productNameSnapshot: productsById[item.productId]!.name,
              quantity: item.quantity,
              unitPrice: item.unitPrice,
              lineTotal: item.quantity * item.unitPrice,
            ),
          )
          .toList(growable: false);
      await _invoicesDao.insertInvoiceItems(itemCompanions);

      final movementType = type == InvoiceType.sale
          ? StockMovementType.sale
          : StockMovementType.purchase;
      final movementLabel = type == InvoiceType.sale
          ? 'فاتورة بيع $invoiceNumber'
          : 'فاتورة شراء $invoiceNumber';
      final movementCompanions = <StockMovementsCompanion>[];

      for (final entry in requestedQtyByProduct.entries) {
        final delta = type == InvoiceType.sale ? -entry.value : entry.value;
        await _productsDao.adjustQuantity(entry.key, delta);
        movementCompanions.add(
          StockMovementsCompanion.insert(
            productId: entry.key,
            type: movementType,
            quantityDelta: delta,
            referenceId: Value(invoiceId),
            note: Value(movementLabel),
          ),
        );
      }
      await _stockMovementsDao.insertMovementsBatch(movementCompanions);

      if (normalizedPaid > 0 && party != null) {
        final paymentNote = paymentStatus == PaymentStatus.paid
            ? 'سداد كامل - $invoiceNumber'
            : 'دفعة مقدمة - $invoiceNumber';
        await _paymentsDao.insertPayment(
          PaymentsCompanion.insert(
            partyId: party.id,
            invoiceId: Value(invoiceId),
            amount: normalizedPaid,
            note: Value(paymentNote),
          ),
        );
      }

      final createdInvoice = await _invoicesDao.getById(invoiceId);
      if (createdInvoice == null) {
        throw const InvoicesDataException('تعذر استرجاع الفاتورة بعد حفظها');
      }
      return InvoiceWithPartyRow(invoice: createdInvoice, party: party);
    });
  }

  /// Atomically marks an invoice as voided, reverses product stock, and logs
  /// `stock_movements(type: 'void')` entries.
  Future<void> voidInvoiceAtomically(int invoiceId) {
    return _database.transaction(() async {
      final invoice = await _invoicesDao.getById(invoiceId);
      if (invoice == null) {
        throw const InvoicesDataException('الفاتورة غير موجودة');
      }
      if (invoice.isVoided) {
        throw const InvoicesDataException('تم إلغاء هذه الفاتورة مسبقاً');
      }

      final items = await _invoicesDao.getItemsForInvoice(invoiceId);

      // Aggregate reversal per product so purchase void checks exact stock.
      final reverseDeltaByProduct = <int, double>{};
      final productsById = <int, Product>{};
      for (final item in items) {
        final product =
            productsById[item.productId] ??
            await _productsDao.getById(item.productId);
        if (product == null) {
          throw const InvoicesDataException(
            'تعذر العثور على أحد أصناف الفاتورة',
          );
        }
        productsById[item.productId] = product;
        final delta = invoice.type == InvoiceType.sale
            ? item.quantity
            : -item.quantity;
        reverseDeltaByProduct[item.productId] =
            (reverseDeltaByProduct[item.productId] ?? 0) + delta;
      }

      if (invoice.type == InvoiceType.purchase) {
        for (final entry in reverseDeltaByProduct.entries) {
          final product = productsById[entry.key]!;
          final delta = entry.value;
          if (product.quantity + delta < 0) {
            throw InvoicesDataException(
              'لا يمكن إلغاء فاتورة الشراء لأن جزءاً من كمية "${product.name}" '
              'غير متاح بالمخزون حالياً (المتاح: ${_fmtQty(product.quantity)}، '
              'المطلوب خصمه: ${_fmtQty(delta.abs())})',
            );
          }
        }
      }

      await _invoicesDao.markVoided(invoiceId);

      final movements = <StockMovementsCompanion>[];
      for (final entry in reverseDeltaByProduct.entries) {
        await _productsDao.adjustQuantity(entry.key, entry.value);
        movements.add(
          StockMovementsCompanion.insert(
            productId: entry.key,
            type: StockMovementType.voidMovement,
            quantityDelta: entry.value,
            referenceId: Value(invoiceId),
            note: Value('إلغاء فاتورة ${invoice.invoiceNumber}'),
          ),
        );
      }

      if (movements.isNotEmpty) {
        await _stockMovementsDao.insertMovementsBatch(movements);
      }
    });
  }

  Future<String> _generateInvoiceNumber(InvoiceType type) async {
    final latest =
        await (_database.select(_database.invoices)
              ..orderBy([(i) => OrderingTerm.desc(i.id)])
              ..limit(1))
            .getSingleOrNull();
    final nextSeq = (latest?.id ?? 0) + 1;
    final prefix = type == InvoiceType.sale ? 'INV' : 'PUR';
    return '$prefix-${nextSeq.toString().padLeft(4, '0')}';
  }

  String _fmtQty(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}

/// Internal data-layer exception carrying a safe Arabic message.
class InvoicesDataException implements Exception {
  const InvoicesDataException(this.message);

  final String message;
}

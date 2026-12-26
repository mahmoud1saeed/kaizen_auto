import 'package:drift/drift.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_create_validator.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_read_models.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';

/// Persists a validated invoice draft, its items, stock movements, and payment.
Future<InvoiceWithPartyRow> persistCreatedInvoice({
  required InvoicesDao invoicesDao,
  required ProductsDao productsDao,
  required StockMovementsDao stockMovementsDao,
  required PaymentsDao paymentsDao,
  required InvoiceType type,
  required List<CreateInvoiceLineInput> items,
  required double discount,
  required PaymentStatus paymentStatus,
  required ValidatedInvoiceDraft draft,
  required String invoiceNumber,
}) async {
  final invoiceId = await invoicesDao.insertInvoice(
    InvoicesCompanion.insert(
      invoiceNumber: invoiceNumber,
      type: type,
      partyId: Value(draft.party?.id),
      subtotal: draft.subtotal,
      discount: Value(discount),
      total: draft.total,
      paidAmount: Value(draft.normalizedPaid),
      remainingAmount: draft.remaining,
      paymentStatus: paymentStatus,
      createdAt: Value(DateTime.now()),
    ),
  );

  await invoicesDao.insertInvoiceItems(
    items
        .map(
          (item) => InvoiceItemsCompanion.insert(
            invoiceId: invoiceId,
            productId: item.productId,
            productNameSnapshot: draft.productsById[item.productId]!.name,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            lineTotal: item.quantity * item.unitPrice,
          ),
        )
        .toList(growable: false),
  );

  final isSale = type == InvoiceType.sale;
  final label = isSale
      ? 'فاتورة بيع $invoiceNumber'
      : 'فاتورة شراء $invoiceNumber';
  final movements = <StockMovementsCompanion>[];

  for (final entry in draft.requestedQtyByProduct.entries) {
    final delta = isSale ? -entry.value : entry.value;
    await productsDao.adjustQuantity(entry.key, delta);
    movements.add(
      StockMovementsCompanion.insert(
        productId: entry.key,
        type: isSale ? StockMovementType.sale : StockMovementType.purchase,
        quantityDelta: delta,
        referenceId: Value(invoiceId),
        note: Value(label),
      ),
    );
  }
  await stockMovementsDao.insertMovementsBatch(movements);

  if (draft.normalizedPaid > 0 && draft.party != null) {
    final note = paymentStatus == PaymentStatus.paid
        ? 'سداد كامل - $invoiceNumber'
        : 'دفعة مقدمة - $invoiceNumber';
    await paymentsDao.insertPayment(
      PaymentsCompanion.insert(
        partyId: draft.party!.id,
        invoiceId: Value(invoiceId),
        amount: draft.normalizedPaid,
        note: Value(note),
      ),
    );
  }

  final createdInvoice = await invoicesDao.getById(invoiceId);
  if (createdInvoice == null) {
    throw const InvoicesDataException('تعذر استرجاع الفاتورة بعد حفظها');
  }
  return InvoiceWithPartyRow(invoice: createdInvoice, party: draft.party);
}

/// Applies stock reversals and records void stock movements for an invoice.
Future<void> persistVoidedInvoice({
  required InvoicesDao invoicesDao,
  required ProductsDao productsDao,
  required StockMovementsDao stockMovementsDao,
  required Invoice invoice,
  required Map<int, double> reverseDeltaByProduct,
}) async {
  await invoicesDao.markVoided(invoice.id);

  final movements = <StockMovementsCompanion>[];
  for (final entry in reverseDeltaByProduct.entries) {
    await productsDao.adjustQuantity(entry.key, entry.value);
    movements.add(
      StockMovementsCompanion.insert(
        productId: entry.key,
        type: StockMovementType.voidMovement,
        quantityDelta: entry.value,
        referenceId: Value(invoice.id),
        note: Value('إلغاء فاتورة ${invoice.invoiceNumber}'),
      ),
    );
  }

  if (movements.isNotEmpty) {
    await stockMovementsDao.insertMovementsBatch(movements);
  }
}

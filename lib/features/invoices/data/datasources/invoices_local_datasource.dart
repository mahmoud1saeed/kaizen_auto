import 'package:drift/drift.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_create_validator.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_details_stream.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_read_models.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_transaction_writers.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_void_validator.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';

export 'package:kaizen_auto/features/invoices/data/datasources/invoice_read_models.dart';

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
  Stream<InvoiceDetailsRow?> watchInvoiceDetails(int invoiceId) =>
      watchInvoiceDetailsStream(
        database: _database,
        invoicesDao: _invoicesDao,
        paymentsDao: _paymentsDao,
        invoiceId: invoiceId,
      );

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
      final draft = await validateAndPrepareInvoiceCreate(
        partiesDao: _partiesDao,
        productsDao: _productsDao,
        type: type,
        partyId: partyId,
        items: items,
        discount: discount,
        paymentStatus: paymentStatus,
        paidAmount: paidAmount,
      );
      final invoiceNumber = await generateNextInvoiceNumber(_database, type);
      return persistCreatedInvoice(
        invoicesDao: _invoicesDao,
        productsDao: _productsDao,
        stockMovementsDao: _stockMovementsDao,
        paymentsDao: _paymentsDao,
        type: type,
        items: items,
        discount: discount,
        paymentStatus: paymentStatus,
        draft: draft,
        invoiceNumber: invoiceNumber,
      );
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
      final reverseDeltaByProduct = await validateAndPrepareInvoiceVoid(
        productsDao: _productsDao,
        invoice: invoice,
        items: items,
      );
      await persistVoidedInvoice(
        invoicesDao: _invoicesDao,
        productsDao: _productsDao,
        stockMovementsDao: _stockMovementsDao,
        invoice: invoice,
        reverseDeltaByProduct: reverseDeltaByProduct,
      );
    });
  }
}

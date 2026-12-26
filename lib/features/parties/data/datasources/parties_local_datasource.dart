import 'package:drift/drift.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/parties/data/datasources/parties_local_datasource_models.dart';
import 'package:kaizen_auto/features/parties/data/datasources/watch_parties_ledger.dart';
import 'package:kaizen_auto/features/parties/data/datasources/watch_party_details.dart';

export 'package:kaizen_auto/features/parties/data/datasources/parties_local_datasource_models.dart'
    show
        PartiesDataException,
        PartyDetailsRow,
        PartyLedgerRow,
        PaymentWithInvoiceNumberRow;

/// Local Drift data source coordinating `PartiesDao`, `InvoicesDao`,
/// and `PaymentsDao` including atomic settlement transactions.
class PartiesLocalDataSource {
  const PartiesLocalDataSource({
    required this._database,
    required this._partiesDao,
    required this._invoicesDao,
    required this._paymentsDao,
  });

  final AppDatabase _database;
  final PartiesDao _partiesDao;
  final InvoicesDao _invoicesDao;
  final PaymentsDao _paymentsDao;

  /// Reactively watches parties of [type] paired with non-voided remaining
  /// balances from invoices in the optional `[startDate, endDate]` window.
  Stream<List<PartyLedgerRow>> watchPartiesLedger({
    required PartyType type,
    DateTime? startDate,
    DateTime? endDate,
  }) => watchPartiesLedgerStream(
    partiesDao: _partiesDao,
    invoicesDao: _invoicesDao,
    type: type,
    startDate: startDate,
    endDate: endDate,
  );

  /// Reactively watches a party, its filtered invoices and payments, plus all
  /// currently open (unpaid/partial, non-voided) invoices for settlement.
  Stream<PartyDetailsRow?> watchPartyDetails({
    required int partyId,
    DateTime? startDate,
    DateTime? endDate,
  }) => watchPartyDetailsStream(
    database: _database,
    invoicesDao: _invoicesDao,
    paymentsDao: _paymentsDao,
    partyId: partyId,
    startDate: startDate,
    endDate: endDate,
  );

  Future<List<Invoice>> getOpenInvoicesForParty(int partyId) =>
      _invoicesDao.getOpenByParty(partyId);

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
      throw const PartiesDataException('تعذر استرجاع بيانات الحساب الجديد');
    }
    return created;
  }

  Future<void> updateParty({
    required int id,
    required String name,
    required PartyType type,
    String? phone,
    String? notes,
  }) async {
    final updated = await _partiesDao.updateParty(
      Party(id: id, name: name, type: type, phone: phone, notes: notes),
    );
    if (!updated) {
      throw const PartiesDataException('تعذر تحديث بيانات الحساب');
    }
  }

  /// Atomically inserts a `payments` row and updates the target invoice's
  /// `paidAmount`, `remainingAmount`, and `paymentStatus`.
  Future<void> recordPaymentAtomically({
    required int partyId,
    required int invoiceId,
    required double amount,
    String? note,
  }) {
    return _database.transaction(() async {
      final party = await _partiesDao.getById(partyId);
      if (party == null) {
        throw const PartiesDataException('الحساب غير موجود');
      }

      final invoice = await _invoicesDao.getById(invoiceId);
      if (invoice == null || invoice.partyId != partyId) {
        throw const PartiesDataException(
          'الفاتورة المحددة غير مرتبطة بهذا الحساب',
        );
      }
      if (invoice.isVoided) {
        throw const PartiesDataException('لا يمكن تسجيل سداد على فاتورة ملغاة');
      }

      final currentRemaining = roundPartyMoney(invoice.remainingAmount);
      if (currentRemaining <= 0.009) {
        throw const PartiesDataException('تم سداد هذه الفاتورة بالكامل مسبقاً');
      }

      final roundedAmount = roundPartyMoney(amount);
      if (!amount.isFinite || roundedAmount <= 0) {
        throw const PartiesDataException('مبلغ السداد يجب أن يكون أكبر من صفر');
      }
      if (roundedAmount > currentRemaining + 0.001) {
        throw const PartiesDataException(
          'مبلغ السداد لا يمكن أن يتجاوز المبلغ المتبقي للفاتورة',
        );
      }

      final effectiveAmount = roundedAmount > currentRemaining
          ? currentRemaining
          : roundedAmount;
      final rawRemaining = roundPartyMoney(currentRemaining - effectiveAmount);
      final newRemaining = rawRemaining <= 0.009 ? 0.0 : rawRemaining;
      final newPaid = roundPartyMoney(invoice.total - newRemaining);
      final newStatus = newRemaining == 0
          ? PaymentStatus.paid
          : PaymentStatus.partial;

      final defaultNote = newRemaining == 0
          ? 'سداد باقي الفاتورة - ${invoice.invoiceNumber}'
          : 'دفعة سداد - ${invoice.invoiceNumber}';

      await _paymentsDao.insertPayment(
        PaymentsCompanion.insert(
          partyId: partyId,
          invoiceId: Value(invoiceId),
          amount: effectiveAmount,
          note: Value((note == null || note.isEmpty) ? defaultNote : note),
          paidAt: Value(DateTime.now()),
        ),
      );

      await _invoicesDao.updatePaymentTotals(
        invoiceId: invoiceId,
        paidAmount: newPaid,
        remainingAmount: newRemaining,
        paymentStatus: newStatus,
      );
    });
  }
}

import '../../../../core/database/app_database.dart';
import '../../domain/entities/invoice_entity.dart';
import '../../domain/entities/invoice_enums.dart';
import '../../domain/entities/invoice_failure.dart';
import '../../domain/repositories/invoices_repository.dart';
import '../datasources/invoices_local_datasource.dart';

/// Drift-backed implementation of [InvoicesRepository].
class InvoicesRepositoryImpl implements InvoicesRepository {
  const InvoicesRepositoryImpl({required this._localDataSource});

  final InvoicesLocalDataSource _localDataSource;

  @override
  Stream<List<InvoiceEntity>> watchInvoices() => _localDataSource
      .watchInvoices()
      .map((rows) => rows.map(_mapInvoiceWithParty).toList(growable: false));

  @override
  Stream<InvoiceDetailsEntity?> watchInvoiceDetails(int invoiceId) =>
      _localDataSource.watchInvoiceDetails(invoiceId).map((row) {
        if (row == null) return null;
        return InvoiceDetailsEntity(
          invoice: _mapInvoice(row.invoice, row.party?.name),
          items: row.items.map(_mapItem).toList(growable: false),
          payments: row.payments.map(_mapPayment).toList(growable: false),
        );
      });

  @override
  Stream<List<InvoicePartyOption>> watchParties(InvoicePartyType type) =>
      _localDataSource
          .watchParties(_toDbPartyType(type))
          .map((rows) => rows.map(_mapParty).toList(growable: false));

  @override
  Stream<List<InvoiceProductOption>> watchActiveProducts() => _localDataSource
      .watchActiveProducts()
      .map((rows) => rows.map(_mapProduct).toList(growable: false));

  @override
  Future<InvoicePartyOption> createParty(CreatePartyInput input) async {
    try {
      final party = await _localDataSource.insertParty(
        name: input.name,
        type: _toDbPartyType(input.type),
        phone: input.phone,
        notes: input.notes,
      );
      return _mapParty(party);
    } on InvoicesDataException catch (e) {
      throw InvoiceFailure(e.message);
    }
  }

  @override
  Future<InvoiceEntity> createInvoice(CreateInvoiceInput input) async {
    try {
      final created = await _localDataSource.createInvoiceAtomically(
        type: _toDbInvoiceType(input.type),
        partyId: input.partyId,
        items: input.items,
        discount: input.discount,
        paymentStatus: _toDbPaymentStatus(input.paymentStatus),
        paidAmount: input.paidAmount,
      );
      return _mapInvoiceWithParty(created);
    } on InvoicesDataException catch (e) {
      throw InvoiceFailure(e.message);
    }
  }

  @override
  Future<void> voidInvoice(int invoiceId) async {
    try {
      await _localDataSource.voidInvoiceAtomically(invoiceId);
    } on InvoicesDataException catch (e) {
      throw InvoiceFailure(e.message);
    }
  }

  InvoiceEntity _mapInvoiceWithParty(InvoiceWithPartyRow row) =>
      _mapInvoice(row.invoice, row.party?.name);

  InvoiceEntity _mapInvoice(Invoice invoice, String? partyName) =>
      InvoiceEntity(
        id: invoice.id,
        invoiceNumber: invoice.invoiceNumber,
        type: _fromDbInvoiceType(invoice.type),
        partyId: invoice.partyId,
        partyName: partyName,
        subtotal: invoice.subtotal,
        discount: invoice.discount,
        total: invoice.total,
        paidAmount: invoice.paidAmount,
        remainingAmount: invoice.remainingAmount,
        paymentStatus: _fromDbPaymentStatus(invoice.paymentStatus),
        isVoided: invoice.isVoided,
        createdAt: invoice.createdAt,
      );

  InvoiceItemEntity _mapItem(InvoiceItem item) => InvoiceItemEntity(
    id: item.id,
    invoiceId: item.invoiceId,
    productId: item.productId,
    productNameSnapshot: item.productNameSnapshot,
    quantity: item.quantity,
    unitPrice: item.unitPrice,
    lineTotal: item.lineTotal,
  );

  InvoicePaymentEntity _mapPayment(Payment payment) => InvoicePaymentEntity(
    id: payment.id,
    partyId: payment.partyId,
    invoiceId: payment.invoiceId,
    amount: payment.amount,
    note: payment.note,
    paidAt: payment.paidAt,
  );

  InvoicePartyOption _mapParty(Party party) => InvoicePartyOption(
    id: party.id,
    name: party.name,
    phone: party.phone,
    type: _fromDbPartyType(party.type),
  );

  InvoiceProductOption _mapProduct(Product product) => InvoiceProductOption(
    id: product.id,
    name: product.name,
    quantity: product.quantity,
    purchasePrice: product.purchasePrice,
    sellPrice: product.sellPrice,
    minStock: product.minStock,
  );

  PartyType _toDbPartyType(InvoicePartyType type) => switch (type) {
    InvoicePartyType.customer => PartyType.customer,
    InvoicePartyType.supplier => PartyType.supplier,
  };

  InvoicePartyType _fromDbPartyType(PartyType type) => switch (type) {
    PartyType.customer => InvoicePartyType.customer,
    PartyType.supplier => InvoicePartyType.supplier,
  };

  InvoiceType _toDbInvoiceType(InvoiceDirection type) => switch (type) {
    InvoiceDirection.sale => InvoiceType.sale,
    InvoiceDirection.purchase => InvoiceType.purchase,
  };

  InvoiceDirection _fromDbInvoiceType(InvoiceType type) => switch (type) {
    InvoiceType.sale => InvoiceDirection.sale,
    InvoiceType.purchase => InvoiceDirection.purchase,
  };

  PaymentStatus _toDbPaymentStatus(InvoicePaymentStatus status) =>
      switch (status) {
        InvoicePaymentStatus.paid => PaymentStatus.paid,
        InvoicePaymentStatus.partial => PaymentStatus.partial,
        InvoicePaymentStatus.credit => PaymentStatus.credit,
      };

  InvoicePaymentStatus _fromDbPaymentStatus(PaymentStatus status) =>
      switch (status) {
        PaymentStatus.paid => InvoicePaymentStatus.paid,
        PaymentStatus.partial => InvoicePaymentStatus.partial,
        PaymentStatus.credit => InvoicePaymentStatus.credit,
      };
}

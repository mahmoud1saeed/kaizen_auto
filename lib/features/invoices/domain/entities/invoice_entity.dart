import 'invoice_enums.dart';

/// Pure-domain invoice summary entity.
class InvoiceEntity {
  const InvoiceEntity({
    required this.id,
    required this.invoiceNumber,
    required this.type,
    required this.partyId,
    required this.partyName,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.paidAmount,
    required this.remainingAmount,
    required this.paymentStatus,
    required this.isVoided,
    required this.createdAt,
  });

  final int id;
  final String invoiceNumber;
  final InvoiceDirection type;
  final int? partyId;
  final String? partyName;
  final double subtotal;
  final double discount;
  final double total;
  final double paidAmount;
  final double remainingAmount;
  final InvoicePaymentStatus paymentStatus;
  final bool isVoided;
  final DateTime createdAt;

  String get displayPartyName {
    final name = partyName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return type == InvoiceDirection.sale ? 'عميل نقدي' : 'مورد نقدي';
  }
}

/// Pure-domain invoice line item snapshot.
class InvoiceItemEntity {
  const InvoiceItemEntity({
    required this.id,
    required this.invoiceId,
    required this.productId,
    required this.productNameSnapshot,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final int id;
  final int invoiceId;
  final int productId;
  final String productNameSnapshot;
  final double quantity;
  final double unitPrice;
  final double lineTotal;
}

/// Pure-domain payment entry linked to an invoice.
class InvoicePaymentEntity {
  const InvoicePaymentEntity({
    required this.id,
    required this.partyId,
    required this.invoiceId,
    required this.amount,
    required this.note,
    required this.paidAt,
  });

  final int id;
  final int partyId;
  final int? invoiceId;
  final double amount;
  final String? note;
  final DateTime paidAt;
}

/// Full invoice aggregate shown on the invoice details screen.
class InvoiceDetailsEntity {
  const InvoiceDetailsEntity({
    required this.invoice,
    required this.items,
    required this.payments,
  });

  final InvoiceEntity invoice;
  final List<InvoiceItemEntity> items;
  final List<InvoicePaymentEntity> payments;
}

/// Minimal party option for invoice creation pickers.
class InvoicePartyOption {
  const InvoicePartyOption({
    required this.id,
    required this.name,
    required this.phone,
    required this.type,
  });

  final int id;
  final String name;
  final String? phone;
  final InvoicePartyType type;
}

/// Minimal active product option for invoice line-item pickers.
class InvoiceProductOption {
  const InvoiceProductOption({
    required this.id,
    required this.name,
    required this.quantity,
    required this.purchasePrice,
    required this.sellPrice,
    required this.minStock,
  });

  final int id;
  final String name;
  final double quantity;
  final double? purchasePrice;
  final double? sellPrice;
  final double? minStock;

  bool get isLowStock => minStock != null && quantity <= minStock!;

  double? defaultUnitPriceFor(InvoiceDirection direction) =>
      switch (direction) {
        InvoiceDirection.sale => sellPrice,
        InvoiceDirection.purchase => purchasePrice,
      };
}

/// Line item payload submitted when creating an invoice.
class CreateInvoiceLineInput {
  const CreateInvoiceLineInput({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
  });

  final int productId;
  final double quantity;
  final double unitPrice;
}

/// Invoice creation payload passed to [InvoicesRepository.createInvoice].
class CreateInvoiceInput {
  const CreateInvoiceInput({
    required this.type,
    required this.partyId,
    required this.items,
    required this.discount,
    required this.paymentStatus,
    required this.paidAmount,
  });

  final InvoiceDirection type;
  final int? partyId;
  final List<CreateInvoiceLineInput> items;
  final double discount;
  final InvoicePaymentStatus paymentStatus;
  final double paidAmount;
}

/// Quick party creation payload used inside the invoice creation screen.
class CreatePartyInput {
  const CreatePartyInput({
    required this.name,
    required this.type,
    this.phone,
    this.notes,
  });

  final String name;
  final InvoicePartyType type;
  final String? phone;
  final String? notes;
}

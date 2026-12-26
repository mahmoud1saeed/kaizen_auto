/// Pure-domain invoice direction (`sale` or `purchase`).
enum InvoiceDirection {
  sale,
  purchase;

  String get arabicLabel => switch (this) {
    InvoiceDirection.sale => 'بيع',
    InvoiceDirection.purchase => 'شراء',
  };

  String get fullArabicLabel => switch (this) {
    InvoiceDirection.sale => 'فاتورة بيع',
    InvoiceDirection.purchase => 'فاتورة شراء',
  };

  InvoicePartyType get partyType => switch (this) {
    InvoiceDirection.sale => InvoicePartyType.customer,
    InvoiceDirection.purchase => InvoicePartyType.supplier,
  };
}

/// Pure-domain payment status (`paid`, `partial`, or `credit`).
enum InvoicePaymentStatus {
  paid,
  partial,
  credit;

  String get arabicLabel => switch (this) {
    InvoicePaymentStatus.paid => 'مدفوع كامل',
    InvoicePaymentStatus.partial => 'دفع جزئي',
    InvoicePaymentStatus.credit => 'آجل',
  };

  String get shortArabicLabel => switch (this) {
    InvoicePaymentStatus.paid => 'مدفوع',
    InvoicePaymentStatus.partial => 'جزئي',
    InvoicePaymentStatus.credit => 'آجل',
  };
}

/// Pure-domain party role (`customer` or `supplier`).
enum InvoicePartyType {
  customer,
  supplier;

  String get arabicLabel => switch (this) {
    InvoicePartyType.customer => 'عميل',
    InvoicePartyType.supplier => 'مورد',
  };
}

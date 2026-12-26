/// Pure-domain party role (`customer` or `supplier`).
enum LedgerPartyType {
  customer,
  supplier;

  String get arabicLabel => switch (this) {
    LedgerPartyType.customer => 'عميل',
    LedgerPartyType.supplier => 'مورد',
  };

  String get pluralArabicLabel => switch (this) {
    LedgerPartyType.customer => 'العملاء',
    LedgerPartyType.supplier => 'الموردين',
  };

  String get balancePrefix => switch (this) {
    LedgerPartyType.customer => 'عليه',
    LedgerPartyType.supplier => 'له',
  };

  String get summaryTitle => switch (this) {
    LedgerPartyType.customer => 'إجمالي المستحق على العملاء',
    LedgerPartyType.supplier => 'إجمالي المستحق للموردين',
  };

  String get detailsBalanceTitle => switch (this) {
    LedgerPartyType.customer => 'المتبقي على العميل',
    LedgerPartyType.supplier => 'المتبقي للمورد',
  };
}

/// Pure-domain invoice payment status mirror used inside the parties ledger.
enum LedgerPaymentStatus {
  paid,
  partial,
  credit;

  String get arabicLabel => switch (this) {
    LedgerPaymentStatus.paid => 'مدفوع',
    LedgerPaymentStatus.partial => 'جزئي',
    LedgerPaymentStatus.credit => 'آجل',
  };
}

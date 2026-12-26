import 'package:drift/drift.dart';

/// Party role stored in `parties.type`.
enum PartyType {
  customer('customer'),
  supplier('supplier');

  const PartyType(this.dbValue);
  final String dbValue;

  static PartyType fromDb(String value) => switch (value) {
    'customer' => PartyType.customer,
    'supplier' => PartyType.supplier,
    _ => throw ArgumentError.value(value, 'value', 'Unknown PartyType'),
  };
}

class PartyTypeConverter extends TypeConverter<PartyType, String> {
  const PartyTypeConverter();

  @override
  PartyType fromSql(String fromDb) => PartyType.fromDb(fromDb);

  @override
  String toSql(PartyType value) => value.dbValue;
}

/// Invoice direction stored in `invoices.type`.
enum InvoiceType {
  sale('sale'),
  purchase('purchase');

  const InvoiceType(this.dbValue);
  final String dbValue;

  static InvoiceType fromDb(String value) => switch (value) {
    'sale' => InvoiceType.sale,
    'purchase' => InvoiceType.purchase,
    _ => throw ArgumentError.value(value, 'value', 'Unknown InvoiceType'),
  };
}

class InvoiceTypeConverter extends TypeConverter<InvoiceType, String> {
  const InvoiceTypeConverter();

  @override
  InvoiceType fromSql(String fromDb) => InvoiceType.fromDb(fromDb);

  @override
  String toSql(InvoiceType value) => value.dbValue;
}

/// Invoice payment status stored in `invoices.payment_status`.
enum PaymentStatus {
  paid('paid'),
  partial('partial'),
  credit('credit');

  const PaymentStatus(this.dbValue);
  final String dbValue;

  static PaymentStatus fromDb(String value) => switch (value) {
    'paid' => PaymentStatus.paid,
    'partial' => PaymentStatus.partial,
    'credit' => PaymentStatus.credit,
    _ => throw ArgumentError.value(value, 'value', 'Unknown PaymentStatus'),
  };
}

class PaymentStatusConverter extends TypeConverter<PaymentStatus, String> {
  const PaymentStatusConverter();

  @override
  PaymentStatus fromSql(String fromDb) => PaymentStatus.fromDb(fromDb);

  @override
  String toSql(PaymentStatus value) => value.dbValue;
}

/// Inventory stock movement reason stored in `stock_movements.type`.
enum StockMovementType {
  sale('sale'),
  purchase('purchase'),
  adjustment('adjustment'),
  voidMovement('void');

  const StockMovementType(this.dbValue);
  final String dbValue;

  static StockMovementType fromDb(String value) => switch (value) {
    'sale' => StockMovementType.sale,
    'purchase' => StockMovementType.purchase,
    'adjustment' => StockMovementType.adjustment,
    'void' => StockMovementType.voidMovement,
    _ => throw ArgumentError.value(value, 'value', 'Unknown StockMovementType'),
  };
}

class StockMovementTypeConverter
    extends TypeConverter<StockMovementType, String> {
  const StockMovementTypeConverter();

  @override
  StockMovementType fromSql(String fromDb) => StockMovementType.fromDb(fromDb);

  @override
  String toSql(StockMovementType value) => value.dbValue;
}

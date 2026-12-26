import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';

enum CreateInvoiceLoadStatus { initial, loading, ready, error }

/// Editable draft invoice line item shown on the Create Invoice screen.
class DraftInvoiceItem {
  const DraftInvoiceItem({
    required this.productId,
    required this.productName,
    required this.availableStock,
    required this.quantity,
    required this.unitPrice,
    required this.defaultSellPrice,
    required this.defaultPurchasePrice,
  });

  final int productId;
  final String productName;
  final double availableStock;
  final double quantity;
  final double unitPrice;
  final double? defaultSellPrice;
  final double? defaultPurchasePrice;

  double get lineTotal => quantity * unitPrice;

  bool exceedsStockFor(InvoiceDirection type) =>
      type == InvoiceDirection.sale && quantity > availableStock;

  DraftInvoiceItem copyWith({
    double? availableStock,
    double? quantity,
    double? unitPrice,
    double? defaultSellPrice,
    double? defaultPurchasePrice,
    String? productName,
  }) => DraftInvoiceItem(
    productId: productId,
    productName: productName ?? this.productName,
    availableStock: availableStock ?? this.availableStock,
    quantity: quantity ?? this.quantity,
    unitPrice: unitPrice ?? this.unitPrice,
    defaultSellPrice: defaultSellPrice ?? this.defaultSellPrice,
    defaultPurchasePrice: defaultPurchasePrice ?? this.defaultPurchasePrice,
  );
}

/// Immutable state for [CreateInvoiceCubit].
class CreateInvoiceState {
  const CreateInvoiceState({
    this.loadStatus = CreateInvoiceLoadStatus.initial,
    this.type = InvoiceDirection.sale,
    this.customers = const [],
    this.suppliers = const [],
    this.products = const [],
    this.categories = const [],
    this.selectedPartyId,
    this.items = const [],
    this.discount = 0,
    this.paymentStatus = InvoicePaymentStatus.paid,
    this.paidAmount = 0,
    this.priceSyncRevision = 0,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final CreateInvoiceLoadStatus loadStatus;
  final InvoiceDirection type;
  final List<InvoicePartyOption> customers;
  final List<InvoicePartyOption> suppliers;
  final List<InvoiceProductOption> products;
  final List<CategoryEntity> categories;
  final int? selectedPartyId;
  final List<DraftInvoiceItem> items;
  final double discount;
  final InvoicePaymentStatus paymentStatus;
  final double paidAmount;

  /// Incremented when unit prices are replaced programmatically (e.g. toggling
  /// sale/purchase) so text inputs sync without jumping cursors during typing.
  final int priceSyncRevision;

  final bool isSubmitting;
  final String? errorMessage;

  List<InvoicePartyOption> get availableParties =>
      type == InvoiceDirection.sale ? customers : suppliers;

  InvoicePartyOption? get selectedParty {
    final id = selectedPartyId;
    if (id == null) return null;
    for (final party in availableParties) {
      if (party.id == id) return party;
    }
    return null;
  }

  double get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);

  double get total {
    final raw = subtotal - discount;
    return raw < 0 ? 0 : raw;
  }

  double get remainingAmount => switch (paymentStatus) {
    InvoicePaymentStatus.paid => 0,
    InvoicePaymentStatus.credit => total,
    InvoicePaymentStatus.partial => (total - paidAmount).clamp(0, total),
  };

  bool get partyRequired => paymentStatus != InvoicePaymentStatus.paid;

  bool get hasStockIssue =>
      type == InvoiceDirection.sale &&
      items.any((item) => item.exceedsStockFor(type));

  CreateInvoiceState copyWith({
    CreateInvoiceLoadStatus? loadStatus,
    InvoiceDirection? type,
    List<InvoicePartyOption>? customers,
    List<InvoicePartyOption>? suppliers,
    List<InvoiceProductOption>? products,
    List<CategoryEntity>? categories,
    int? selectedPartyId,
    bool clearSelectedParty = false,
    List<DraftInvoiceItem>? items,
    double? discount,
    InvoicePaymentStatus? paymentStatus,
    double? paidAmount,
    int? priceSyncRevision,
    bool? isSubmitting,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) => CreateInvoiceState(
    loadStatus: loadStatus ?? this.loadStatus,
    type: type ?? this.type,
    customers: customers ?? this.customers,
    suppliers: suppliers ?? this.suppliers,
    products: products ?? this.products,
    categories: categories ?? this.categories,
    selectedPartyId: clearSelectedParty
        ? null
        : (selectedPartyId ?? this.selectedPartyId),
    items: items ?? this.items,
    discount: discount ?? this.discount,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    paidAmount: paidAmount ?? this.paidAmount,
    priceSyncRevision: priceSyncRevision ?? this.priceSyncRevision,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
  );
}

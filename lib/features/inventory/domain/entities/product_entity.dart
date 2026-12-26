/// Immutable domain entity representing an inventory product.
class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.quantity,
    required this.isArchived,
    required this.updatedAt,
    this.purchasePrice,
    this.sellPrice,
    this.minStock,
    this.notes,
  });

  final int id;
  final int categoryId;
  final String name;
  final double quantity;
  final double? purchasePrice;
  final double? sellPrice;
  final double? minStock;
  final String? notes;
  final bool isArchived;
  final DateTime updatedAt;

  /// True when a minimum stock threshold is configured and quantity is at or
  /// below it.
  bool get isLowStock => minStock != null && quantity <= minStock!;

  ProductEntity copyWith({
    int? id,
    int? categoryId,
    String? name,
    double? quantity,
    double? purchasePrice,
    double? sellPrice,
    double? minStock,
    String? notes,
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellPrice: sellPrice ?? this.sellPrice,
      minStock: minStock ?? this.minStock,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductEntity &&
        other.id == id &&
        other.categoryId == categoryId &&
        other.name == name &&
        other.quantity == quantity &&
        other.purchasePrice == purchasePrice &&
        other.sellPrice == sellPrice &&
        other.minStock == minStock &&
        other.notes == notes &&
        other.isArchived == isArchived &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    name,
    quantity,
    purchasePrice,
    sellPrice,
    minStock,
    notes,
    isArchived,
    updatedAt,
  );
}

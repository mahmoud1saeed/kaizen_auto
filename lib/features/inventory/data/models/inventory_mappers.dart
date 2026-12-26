import '../../../../core/database/app_database.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';

/// Maps Drift `Category` rows to domain [CategoryEntity] instances.
extension CategoryRowMapper on Category {
  CategoryEntity toEntity() =>
      CategoryEntity(id: id, name: name, createdAt: createdAt);
}

/// Maps Drift `Product` rows to domain [ProductEntity] instances.
extension ProductRowMapper on Product {
  ProductEntity toEntity() => ProductEntity(
    id: id,
    categoryId: categoryId,
    name: name,
    quantity: quantity,
    purchasePrice: purchasePrice,
    sellPrice: sellPrice,
    minStock: minStock,
    notes: notes,
    isArchived: isArchived,
    updatedAt: updatedAt,
  );
}

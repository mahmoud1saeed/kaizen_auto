import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/product_entity.dart';

/// Lifecycle status for the inventory screen.
enum InventoryStatus { initial, loading, ready, error }

/// Immutable state for [InventoryCubit].
class InventoryState {
  const InventoryState({
    this.status = InventoryStatus.initial,
    this.categories = const [],
    this.allProducts = const [],
    this.selectedCategoryId,
    this.searchQuery = '',
    this.lowStockOnly = false,
    this.errorMessage,
  });

  final InventoryStatus status;
  final List<CategoryEntity> categories;
  final List<ProductEntity> allProducts;
  final int? selectedCategoryId;
  final String searchQuery;
  final bool lowStockOnly;
  final String? errorMessage;

  /// Active products matching current search, category, and low-stock filters.
  List<ProductEntity> get filteredProducts {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return allProducts.where((product) {
      if (selectedCategoryId != null &&
          product.categoryId != selectedCategoryId) {
        return false;
      }
      if (lowStockOnly && !product.isLowStock) {
        return false;
      }
      if (normalizedQuery.isNotEmpty &&
          !product.name.toLowerCase().contains(normalizedQuery)) {
        return false;
      }
      return true;
    }).toList();
  }

  /// True when any search text, category filter, or low-stock toggle is active.
  bool get hasActiveFilters =>
      selectedCategoryId != null ||
      lowStockOnly ||
      searchQuery.trim().isNotEmpty;

  /// Resolves a category's display name by ID.
  String categoryNameById(int id) {
    for (final category in categories) {
      if (category.id == id) return category.name;
    }
    return 'غير مصنف';
  }

  InventoryState copyWith({
    InventoryStatus? status,
    List<CategoryEntity>? categories,
    List<ProductEntity>? allProducts,
    int? selectedCategoryId,
    bool clearSelectedCategory = false,
    String? searchQuery,
    bool? lowStockOnly,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InventoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      allProducts: allProducts ?? this.allProducts,
      selectedCategoryId: clearSelectedCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      searchQuery: searchQuery ?? this.searchQuery,
      lowStockOnly: lowStockOnly ?? this.lowStockOnly,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

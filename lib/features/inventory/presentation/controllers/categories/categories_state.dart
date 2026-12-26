import '../../../domain/entities/category_entity.dart';

/// Lifecycle status for the categories management screen.
enum CategoriesStatus { initial, loading, ready, error }

/// Immutable state for [CategoriesCubit].
class CategoriesState {
  const CategoriesState({
    this.status = CategoriesStatus.initial,
    this.categories = const [],
    this.activeProductCounts = const {},
    this.errorMessage,
  });

  final CategoriesStatus status;
  final List<CategoryEntity> categories;
  final Map<int, int> activeProductCounts;
  final String? errorMessage;

  int productCountFor(int categoryId) => activeProductCounts[categoryId] ?? 0;

  CategoriesState copyWith({
    CategoriesStatus? status,
    List<CategoryEntity>? categories,
    Map<int, int>? activeProductCounts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CategoriesState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      activeProductCounts: activeProductCounts ?? this.activeProductCounts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

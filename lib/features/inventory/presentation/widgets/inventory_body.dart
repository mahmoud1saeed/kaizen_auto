import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_entity.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_cubit.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_state.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/category_filter_bar.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/inventory_empty_state.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/inventory_search_bar.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_card.dart';

/// Main content body of [InventoryPage] handling loading, error, filters, and
/// the product list.
class InventoryBody extends StatelessWidget {
  const InventoryBody({
    required this.searchController,
    required this.onAddProduct,
    required this.onEditProduct,
    required this.onAdjustStock,
    required this.onClearFilters,
    super.key,
  });

  final TextEditingController searchController;
  final ValueChanged<InventoryState> onAddProduct;
  final void Function(InventoryState state, ProductEntity product)
  onEditProduct;
  final void Function(ProductEntity product, double initialDelta) onAdjustStock;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryCubit, InventoryState>(
      builder: (context, state) {
        if (state.status == InventoryStatus.initial ||
            state.status == InventoryStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == InventoryStatus.error) {
          return InventoryEmptyState(
            icon: Icons.error_outline,
            title: 'حدث خطأ أثناء تحميل المخزون',
            subtitle: state.errorMessage ?? 'يرجى المحاولة مرة أخرى',
            actionLabel: 'إعادة المحاولة',
            onAction: () => context.read<InventoryCubit>().retry(),
            isError: true,
          );
        }

        final products = state.filteredProducts;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.pageMargin,
                AppSpacing.gutterLg,
                AppSpacing.pageMargin,
                AppSpacing.gutterMd,
              ),
              child: Column(
                children: [
                  InventorySearchBar(
                    controller: searchController,
                    onChanged: context.read<InventoryCubit>().setSearchQuery,
                    onClear: () {
                      searchController.clear();
                      context.read<InventoryCubit>().setSearchQuery('');
                    },
                  ),
                  const SizedBox(height: AppSpacing.gutterMd),
                  CategoryFilterBar(
                    categories: state.categories,
                    selectedCategoryId: state.selectedCategoryId,
                    lowStockOnly: state.lowStockOnly,
                    onSelectCategory: context
                        .read<InventoryCubit>()
                        .selectCategory,
                    onToggleLowStock: context
                        .read<InventoryCubit>()
                        .toggleLowStockOnly,
                  ),
                ],
              ),
            ),
            Expanded(
              child: products.isEmpty
                  ? state.hasActiveFilters
                        ? InventoryEmptyState(
                            icon: Icons.search_off_outlined,
                            title: 'لا توجد أصناف مطابقة',
                            subtitle:
                                'جرّب تغيير كلمة البحث أو إزالة الفلاتر الحالية',
                            actionLabel: 'مسح الفلاتر',
                            onAction: onClearFilters,
                          )
                        : InventoryEmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: 'المخزون فارغ حالياً',
                            subtitle:
                                'ابدأ بإضافة الزيوت والفلاتر وقطع الغيار من زر + إضافة صنف',
                            actionLabel: '+ إضافة صنف',
                            onAction: () => onAddProduct(state),
                          )
                  : ListView.separated(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.pageMargin,
                        AppSpacing.gutterXs,
                        AppSpacing.pageMargin,
                        96,
                      ),
                      itemCount: products.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.gutterSm),
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ProductCard(
                          product: product,
                          categoryName: state.categoryNameById(
                            product.categoryId,
                          ),
                          onTap: () => onEditProduct(state, product),
                          onDecrease: () => onAdjustStock(product, -1),
                          onIncrease: () => onAdjustStock(product, 1),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

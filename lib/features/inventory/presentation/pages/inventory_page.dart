import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/inventory_failure.dart';
import '../../domain/entities/product_delete_outcome.dart';
import '../../domain/entities/product_entity.dart';
import '../controllers/inventory/inventory_cubit.dart';
import '../controllers/inventory/inventory_state.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/inventory_app_bar.dart';
import '../widgets/inventory_empty_state.dart';
import '../widgets/inventory_search_bar.dart';
import '../widgets/product_card.dart';
import '../widgets/product_form_sheet.dart';
import '../widgets/stock_adjustment_dialog.dart';

/// Main inventory screen (`المخزون`) matching `kaizen_auto_2/stores.png`.
class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? AppColors.crimsonText
              : AppColors.deepSlateNavy,
        ),
      );
  }

  Future<void> _openAddSheet(InventoryState state) async {
    if (state.categories.isEmpty) {
      _showMessage('أضف تصنيفاً واحداً على الأقل قبل إضافة صنف', isError: true);
      return;
    }

    final cubit = context.read<InventoryCubit>();
    await ProductFormSheet.show(
      context,
      categories: state.categories,
      initialCategoryId: state.selectedCategoryId,
      onSubmit: (input) async {
        final result = await cubit.addProduct(input);
        switch (result) {
          case InventorySuccess():
            _showMessage('تمت إضافة الصنف بنجاح');
            return const InventorySuccess(null);
          case InventoryError(:final failure):
            return InventoryError(failure);
        }
      },
    );
  }

  Future<void> _openEditSheet(
    InventoryState state,
    ProductEntity product,
  ) async {
    final cubit = context.read<InventoryCubit>();
    await ProductFormSheet.show(
      context,
      categories: state.categories,
      initialProduct: product,
      onSubmit: (input) async {
        final result = await cubit.updateProduct(id: product.id, input: input);
        if (result is InventorySuccess<void>) {
          _showMessage('تم تحديث بيانات الصنف');
        }
        return result;
      },
      onDelete: () => _confirmDeleteProduct(product),
    );
  }

  Future<void> _confirmDeleteProduct(ProductEntity product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الصنف'),
        content: Text(
          'هل تريد حذف "${product.name}"؟ سيتم أرشفة الصنف تلقائياً إذا كان مرتبطاً بفواتير سابقة، أو حذفه نهائياً خلاف ذلك.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.crimson,
              foregroundColor: AppColors.crispWhite,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final result = await context.read<InventoryCubit>().deleteProduct(
      product.id,
    );
    if (!mounted) return;

    switch (result) {
      case InventorySuccess(:final value):
        Navigator.of(context).pop();
        _showMessage(
          value == ProductDeleteOutcome.archived
              ? 'تمت أرشفة الصنف لارتباطه بفواتير سابقة'
              : 'تم حذف الصنف نهائياً',
        );
      case InventoryError(:final failure):
        _showMessage(failure.message, isError: true);
    }
  }

  Future<void> _openStockAdjustment(
    ProductEntity product,
    double initialDelta,
  ) async {
    final cubit = context.read<InventoryCubit>();
    final updated = await StockAdjustmentDialog.show(
      context,
      product: product,
      initialDelta: initialDelta,
      onConfirm: (delta, note) =>
          cubit.adjustStock(productId: product.id, delta: delta, note: note),
    );
    if (updated) {
      _showMessage('تم تعديل المخزون وتسجيل الحركة بنجاح');
    }
  }

  void _clearFilters() {
    _searchController.clear();
    context.read<InventoryCubit>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: InventoryAppBar(
        onManageCategories: () =>
            context.pushNamed(AppRoutes.inventoryCategoriesName),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: BlocBuilder<InventoryCubit, InventoryState>(
        buildWhen: (prev, curr) =>
            prev.categories != curr.categories ||
            prev.selectedCategoryId != curr.selectedCategoryId,
        builder: (context, state) => FloatingActionButton.extended(
          heroTag: 'inventory_add_product_fab',
          onPressed: () => _openAddSheet(state),
          backgroundColor: AppColors.automotiveAmber,
          foregroundColor: AppColors.onAmber,
          elevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          highlightElevation: 0,
          shape: const StadiumBorder(
            side: BorderSide(color: AppColors.cardBorder, width: 1),
          ),
          label: Text(
            '+ إضافة صنف',
            style: textTheme.labelLarge?.copyWith(color: AppColors.onAmber),
          ),
        ),
      ),
      body: BlocBuilder<InventoryCubit, InventoryState>(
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
                      controller: _searchController,
                      onChanged: context.read<InventoryCubit>().setSearchQuery,
                      onClear: () {
                        _searchController.clear();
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
                              subtitle: 'جرّب تغيير كلمة البحث أو إزالة الفلاتر الحالية',
                              actionLabel: 'مسح الفلاتر',
                              onAction: _clearFilters,
                            )
                          : InventoryEmptyState(
                              icon: Icons.inventory_2_outlined,
                              title: 'المخزون فارغ حالياً',
                              subtitle: 'ابدأ بإضافة الزيوت والفلاتر وقطع الغيار من زر + إضافة صنف',
                              actionLabel: '+ إضافة صنف',
                              onAction: () => _openAddSheet(state),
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
                            onTap: () => _openEditSheet(state, product),
                            onDecrease: () => _openStockAdjustment(product, -1),
                            onIncrease: () => _openStockAdjustment(product, 1),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

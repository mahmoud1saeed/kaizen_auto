import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/inventory_failure.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_delete_outcome.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_entity.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_cubit.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_state.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/inventory_add_product_fab.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/inventory_app_bar.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/inventory_body.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/inventory_delete_product_dialog.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_sheet.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/stock_adjustment_dialog.dart';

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
    final confirmed = await InventoryDeleteProductDialog.show(context, product);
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
    return Scaffold(
      appBar: InventoryAppBar(
        onManageCategories: () =>
            context.pushNamed(AppRoutes.inventoryCategoriesName),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: InventoryAddProductFab(onPressed: _openAddSheet),
      body: InventoryBody(
        searchController: _searchController,
        onAddProduct: _openAddSheet,
        onEditProduct: _openEditSheet,
        onAdjustStock: _openStockAdjustment,
        onClearFilters: _clearFilters,
      ),
    );
  }
}

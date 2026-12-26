import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/inventory_failure.dart';
import '../controllers/categories/categories_cubit.dart';
import '../controllers/categories/categories_state.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/inventory_empty_state.dart';

/// Categories CRUD management screen (`إدارة التصنيفات`).
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  void _showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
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

  Future<void> _openAddDialog(BuildContext context) async {
    final cubit = context.read<CategoriesCubit>();
    final added = await CategoryFormDialog.show(
      context,
      title: 'إضافة تصنيف جديد',
      submitLabel: 'إضافة',
      onSubmit: (name) async {
        final result = await cubit.addCategory(name);
        switch (result) {
          case InventorySuccess():
            return const InventorySuccess(null);
          case InventoryError(:final failure):
            return InventoryError(failure);
        }
      },
    );
    if (added && context.mounted) {
      _showMessage(context, 'تمت إضافة التصنيف بنجاح');
    }
  }

  Future<void> _openRenameDialog(
    BuildContext context,
    CategoryEntity category,
  ) async {
    final cubit = context.read<CategoriesCubit>();
    final renamed = await CategoryFormDialog.show(
      context,
      title: 'تعديل اسم التصنيف',
      submitLabel: 'حفظ',
      initialName: category.name,
      onSubmit: (name) => cubit.renameCategory(id: category.id, name: name),
    );
    if (renamed && context.mounted) {
      _showMessage(context, 'تم تعديل اسم التصنيف بنجاح');
    }
  }

  Future<void> _handleDelete(
    BuildContext context,
    CategoryEntity category,
    int activeProductCount,
  ) async {
    if (activeProductCount > 0) {
      _showMessage(
        context,
        'لا يمكن حذف التصنيف لوجود $activeProductCount صنف نشط مرتبط به',
        isError: true,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف التصنيف'),
        content: Text('هل تريد حذف تصنيف "${category.name}"؟'),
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

    if (confirmed != true || !context.mounted) return;
    final result = await context.read<CategoriesCubit>().deleteCategory(
      category.id,
    );
    if (!context.mounted) return;

    switch (result) {
      case InventorySuccess():
        _showMessage(context, 'تم حذف التصنيف بنجاح');
      case InventoryError(:final failure):
        _showMessage(context, failure.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('إدارة التصنيفات')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'categories_add_fab',
        onPressed: () => _openAddDialog(context),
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
          '+ إضافة تصنيف',
          style: textTheme.labelLarge?.copyWith(color: AppColors.onAmber),
        ),
      ),
      body: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) {
          if (state.status == CategoriesStatus.initial ||
              state.status == CategoriesStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CategoriesStatus.error) {
            return InventoryEmptyState(
              icon: Icons.error_outline,
              title: 'حدث خطأ أثناء تحميل التصنيفات',
              subtitle: state.errorMessage ?? 'يرجى المحاولة مرة أخرى',
              actionLabel: 'إعادة المحاولة',
              onAction: () => context.read<CategoriesCubit>().retry(),
              isError: true,
            );
          }

          if (state.categories.isEmpty) {
            return InventoryEmptyState(
              icon: Icons.category_outlined,
              title: 'لا توجد تصنيفات بعد',
              subtitle: 'أضف تصنيفات لتنظيم الأصناف داخل المخزون',
              actionLabel: '+ إضافة تصنيف',
              onAction: () => _openAddDialog(context),
            );
          }

          return ListView.separated(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.pageMargin,
              AppSpacing.gutterLg,
              AppSpacing.pageMargin,
              96,
            ),
            itemCount: state.categories.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.gutterSm),
            itemBuilder: (context, index) {
              final category = state.categories[index];
              final productCount = state.productCountFor(category.id);

              return _CategoryTile(
                category: category,
                activeProductCount: productCount,
                onRename: () => _openRenameDialog(context, category),
                onDelete: () => _handleDelete(context, category, productCount),
              );
            },
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.activeProductCount,
    required this.onRename,
    required this.onDelete,
  });

  final CategoryEntity category;
  final int activeProductCount;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadii.cardMd,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.category_outlined,
              size: 18,
              color: AppColors.deepSlateNavy,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  '$activeProductCount صنف نشط',
                  style: textTheme.labelSmall?.copyWith(
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRename,
            tooltip: 'تعديل الاسم',
            style: IconButton.styleFrom(minimumSize: const Size(36, 36)),
            icon: const Icon(Icons.edit_outlined, size: 18),
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          IconButton(
            onPressed: onDelete,
            tooltip: 'حذف التصنيف',
            style: IconButton.styleFrom(
              minimumSize: const Size(36, 36),
              foregroundColor: activeProductCount > 0
                  ? AppColors.onSurfaceVariant
                  : AppColors.crimsonText,
              backgroundColor: activeProductCount > 0
                  ? AppColors.surfaceMuted
                  : AppColors.crimsonTint,
              side: BorderSide(
                color: activeProductCount > 0
                    ? AppColors.cardBorder
                    : AppColors.crimsonTint,
                width: 1,
              ),
            ),
            icon: const Icon(Icons.delete_outline, size: 18),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/inventory_failure.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_entity.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/inventory/presentation/utils/inventory_formatters.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_controllers.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_fields.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_header.dart';

/// Quick-add / edit product bottom sheet matching `kaizen_auto_3`.
class ProductFormSheet extends StatefulWidget {
  const ProductFormSheet({
    required this.categories,
    required this.onSubmit,
    this.initialProduct,
    this.initialCategoryId,
    this.onDelete,
    super.key,
  });

  final List<CategoryEntity> categories;
  final ProductEntity? initialProduct;
  final int? initialCategoryId;
  final Future<InventoryResult<void>> Function(ProductInput input) onSubmit;
  final Future<void> Function()? onDelete;

  static Future<void> show(
    BuildContext context, {
    required List<CategoryEntity> categories,
    required Future<InventoryResult<void>> Function(ProductInput input)
    onSubmit,
    ProductEntity? initialProduct,
    int? initialCategoryId,
    Future<void> Function()? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ProductFormSheet(
        categories: categories,
        initialProduct: initialProduct,
        initialCategoryId: initialCategoryId,
        onSubmit: onSubmit,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final ProductFormControllers _controllers;
  late int? _selectedCategoryId;
  late bool _optionalExpanded;
  bool _submitting = false;
  String? _errorText;

  bool get _isEditing => widget.initialProduct != null;

  @override
  void initState() {
    super.initState();
    final product = widget.initialProduct;
    _selectedCategoryId =
        product?.categoryId ??
        widget.initialCategoryId ??
        (widget.categories.isNotEmpty ? widget.categories.first.id : null);
    _controllers = ProductFormControllers.fromProduct(product);
    _optionalExpanded =
        product != null &&
        (product.purchasePrice != null ||
            product.sellPrice != null ||
            product.minStock != null ||
            (product.notes?.isNotEmpty ?? false));
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategoryId == null) {
      setState(() => _errorText = 'يرجى اختيار تصنيف أولاً');
      return;
    }
    final qty = InventoryFormatters.parseOptionalNumber(_controllers.qty.text);
    if (qty == null || qty < 0) {
      setState(() => _errorText = 'يرجى إدخال كمية صحيحة');
      return;
    }
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    final result = await widget.onSubmit(
      _controllers.toInput(categoryId: _selectedCategoryId!, quantity: qty),
    );
    if (!mounted) return;
    switch (result) {
      case InventorySuccess():
        Navigator.of(context).pop();
      case InventoryError(:final failure):
        setState(() {
          _submitting = false;
          _errorText = failure.message;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.pageMargin,
          AppSpacing.gutterMd,
          AppSpacing.pageMargin,
          AppSpacing.gutterXl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProductFormHeader(
                isEditing: _isEditing,
                submitting: _submitting,
                onDelete: widget.onDelete,
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              ProductFormFields(
                categories: widget.categories,
                selectedCategoryId: _selectedCategoryId,
                nameController: _controllers.name,
                qtyController: _controllers.qty,
                purchasePriceController: _controllers.purchasePrice,
                sellPriceController: _controllers.sellPrice,
                minStockController: _controllers.minStock,
                notesController: _controllers.notes,
                optionalExpanded: _optionalExpanded,
                submitting: _submitting,
                isEditing: _isEditing,
                errorText: _errorText,
                onCategoryChanged: (v) =>
                    setState(() => _selectedCategoryId = v),
                onStepQuantity: (delta) =>
                    setState(() => _controllers.stepQuantity(delta)),
                onToggleOptional: () =>
                    setState(() => _optionalExpanded = !_optionalExpanded),
                onSubmit: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

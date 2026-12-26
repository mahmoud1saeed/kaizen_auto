import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/inventory_failure.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../utils/inventory_formatters.dart';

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
  late final TextEditingController _nameController;
  late final TextEditingController _qtyController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _sellPriceController;
  late final TextEditingController _minStockController;
  late final TextEditingController _notesController;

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

    _nameController = TextEditingController(text: product?.name ?? '');
    _qtyController = TextEditingController(
      text: InventoryFormatters.formatQuantity(product?.quantity ?? 1),
    );
    _purchasePriceController = TextEditingController(
      text: product?.purchasePrice == null
          ? ''
          : InventoryFormatters.formatQuantity(product!.purchasePrice!),
    );
    _sellPriceController = TextEditingController(
      text: product?.sellPrice == null
          ? ''
          : InventoryFormatters.formatQuantity(product!.sellPrice!),
    );
    _minStockController = TextEditingController(
      text: product?.minStock == null
          ? ''
          : InventoryFormatters.formatQuantity(product!.minStock!),
    );
    _notesController = TextEditingController(text: product?.notes ?? '');
    _optionalExpanded =
        product != null &&
        (product.purchasePrice != null ||
            product.sellPrice != null ||
            product.minStock != null ||
            (product.notes?.isNotEmpty ?? false));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _purchasePriceController.dispose();
    _sellPriceController.dispose();
    _minStockController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _stepQuantity(int delta) {
    final current =
        InventoryFormatters.parseOptionalNumber(_qtyController.text) ?? 0;
    final next = (current + delta).clamp(0, double.infinity);
    setState(() {
      _qtyController.text = InventoryFormatters.formatQuantity(next.toDouble());
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategoryId == null) {
      setState(() => _errorText = 'يرجى اختيار تصنيف أولاً');
      return;
    }

    final quantity = InventoryFormatters.parseOptionalNumber(
      _qtyController.text,
    );
    if (quantity == null || quantity < 0) {
      setState(() => _errorText = 'يرجى إدخال كمية صحيحة');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final result = await widget.onSubmit(
      ProductInput(
        categoryId: _selectedCategoryId!,
        name: _nameController.text,
        quantity: quantity,
        purchasePrice: InventoryFormatters.parseOptionalNumber(
          _purchasePriceController.text,
        ),
        sellPrice: InventoryFormatters.parseOptionalNumber(
          _sellPriceController.text,
        ),
        minStock: InventoryFormatters.parseOptionalNumber(
          _minStockController.text,
        ),
        notes: _notesController.text,
      ),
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
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: bottomInset),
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
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outlineStrong,
                    borderRadius: AppRadii.pill,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'تعديل الصنف' : 'إضافة صنف جديد',
                      style: textTheme.headlineMedium,
                    ),
                  ),
                  if (_isEditing && widget.onDelete != null) ...[
                    IconButton(
                      onPressed: _submitting ? null : widget.onDelete,
                      tooltip: 'حذف الصنف',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.crimsonTint,
                        foregroundColor: AppColors.crimsonText,
                        minimumSize: const Size(36, 36),
                        side: const BorderSide(
                          color: AppColors.crimsonTint,
                          width: 1,
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 20),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                  ],
                  IconButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    tooltip: 'إغلاق',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(36, 36),
                    ),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              _FieldLabel(label: 'التصنيف', requiredField: true),
              const SizedBox(height: AppSpacing.gutterXs),
              DropdownButtonFormField<int>(
                initialValue: _selectedCategoryId,
                items: [
                  for (final category in widget.categories)
                    DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name, style: textTheme.bodyMedium),
                    ),
                ],
                onChanged: _submitting
                    ? null
                    : (value) => setState(() => _selectedCategoryId = value),
                validator: (value) =>
                    value == null ? 'يرجى اختيار التصنيف' : null,
                decoration: const InputDecoration(
                  hintText: 'اختر التصنيف',
                  contentPadding: EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.gutterMd,
                    vertical: AppSpacing.gutterMd,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              _FieldLabel(label: 'اسم الصنف', requiredField: true),
              const SizedBox(height: AppSpacing.gutterXs),
              TextFormField(
                controller: _nameController,
                enabled: !_submitting,
                textInputAction: TextInputAction.next,
                style: textTheme.bodyMedium,
                decoration: const InputDecoration(
                  hintText: 'مثال: زيت شل هيلكس 5W-30',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'يرجى إدخال اسم الصنف'
                    : null,
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              _FieldLabel(label: 'عدد القطع', requiredField: true),
              const SizedBox(height: AppSpacing.gutterXs),
              Row(
                children: [
                  _StepperButton(
                    icon: Icons.remove,
                    tooltip: 'إنقاص عدد القطع',
                    onPressed: _submitting ? null : () => _stepQuantity(-1),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Expanded(
                    child: TextFormField(
                      controller: _qtyController,
                      enabled: !_submitting,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: textTheme.titleMedium?.copyWith(
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.gutterMd,
                          vertical: AppSpacing.gutterSm,
                        ),
                      ),
                      validator: (value) {
                        final parsed = InventoryFormatters.parseOptionalNumber(
                          value ?? '',
                        );
                        if (parsed == null || parsed < 0) {
                          return 'أدخل كمية صحيحة';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  _StepperButton(
                    icon: Icons.add,
                    tooltip: 'زيادة عدد القطع',
                    onPressed: _submitting ? null : () => _stepQuantity(1),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              _OptionalFieldsSection(
                expanded: _optionalExpanded,
                enabled: !_submitting,
                purchasePriceController: _purchasePriceController,
                sellPriceController: _sellPriceController,
                minStockController: _minStockController,
                notesController: _notesController,
                onToggle: () =>
                    setState(() => _optionalExpanded = !_optionalExpanded),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AppSpacing.gutterMd),
                Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
                  decoration: BoxDecoration(
                    color: AppColors.crimsonTint,
                    borderRadius: AppRadii.cardMd,
                  ),
                  child: Text(
                    _errorText!,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.crimsonText,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.gutterLg),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.crispWhite,
                        ),
                      )
                    : Text(_isEditing ? 'حفظ التعديلات' : 'حفظ الصنف'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.requiredField = false});

  final String label;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: AppColors.deepSlateNavy);
    return Text.rich(
      TextSpan(
        text: label,
        style: style,
        children: [
          if (requiredField)
            TextSpan(
              text: ' *',
              style: style?.copyWith(color: AppColors.crimsonText),
            ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardMd,
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadii.cardMd,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 20, color: AppColors.deepSlateNavy),
          ),
        ),
      ),
    );
  }
}

class _OptionalFieldsSection extends StatelessWidget {
  const _OptionalFieldsSection({
    required this.expanded,
    required this.enabled,
    required this.purchasePriceController,
    required this.sellPriceController,
    required this.minStockController,
    required this.notesController,
    required this.onToggle,
  });

  final bool expanded;
  final bool enabled;
  final TextEditingController purchasePriceController;
  final TextEditingController sellPriceController;
  final TextEditingController minStockController;
  final TextEditingController notesController;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.coolOffWhite,
        borderRadius: AppRadii.cardMd,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'حقول اختيارية (السعر وحد النواقص)',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.deepSlateNavy,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: AppMotion.stateChange,
                    child: const Icon(
                      Icons.expand_more,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
              decoration: const BoxDecoration(
                color: AppColors.crispWhite,
                border: Border(
                  top: BorderSide(color: AppColors.cardBorder, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _OptionalInput(
                          label: 'سعر الشراء',
                          hint: '0 ج.م',
                          controller: purchasePriceController,
                          enabled: enabled,
                          isNumeric: true,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Expanded(
                        child: _OptionalInput(
                          label: 'سعر البيع',
                          hint: '0 ج.م',
                          controller: sellPriceController,
                          enabled: enabled,
                          isNumeric: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterMd),
                  _OptionalInput(
                    label: 'حد النواقص',
                    hint: 'مثال: 3',
                    controller: minStockController,
                    enabled: enabled,
                    isNumeric: true,
                  ),
                  const SizedBox(height: AppSpacing.gutterMd),
                  _OptionalInput(
                    label: 'ملاحظات',
                    hint: 'ملاحظات إضافية عن الصنف...',
                    controller: notesController,
                    enabled: enabled,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionalInput extends StatelessWidget {
  const _OptionalInput({
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
    this.isNumeric = false,
    this.maxLines = 1,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final bool isNumeric;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelSmall),
        const SizedBox(height: AppSpacing.gutterXs),
        TextFormField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          keyboardType: isNumeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          style: isNumeric
              ? textTheme.bodyMedium?.copyWith(
                  fontFeatures: AppTypography.tabularFeatures,
                )
              : textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: AppSpacing.gutterSm,
            ),
          ),
          validator: isNumeric
              ? (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final parsed = InventoryFormatters.parseOptionalNumber(value);
                  if (parsed == null || parsed < 0) {
                    return 'قيمة غير صحيحة';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }
}

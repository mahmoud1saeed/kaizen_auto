import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_failure.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/quick_product_form_fields.dart';

typedef QuickProductCreateCallback =
    Future<InvoiceResult<InvoiceProductOption>> Function({
      required int categoryId,
      required String name,
      double? purchasePrice,
      double? sellPrice,
      double? minStock,
    });

/// Lightweight bottom sheet to quick-add a product (with `quantity = 0`) from
/// a purchase invoice and add it directly as a line item.
class QuickProductSheet extends StatefulWidget {
  const QuickProductSheet({
    required this.categories,
    required this.onCreate,
    this.initialName,
    super.key,
  });

  final List<CategoryEntity> categories;
  final QuickProductCreateCallback onCreate;
  final String? initialName;

  static Future<InvoiceProductOption?> show(
    BuildContext context, {
    required List<CategoryEntity> categories,
    required QuickProductCreateCallback onCreate,
    String? initialName,
  }) => showModalBottomSheet<InvoiceProductOption>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.crispWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (_) => QuickProductSheet(
      categories: categories,
      onCreate: onCreate,
      initialName: initialName,
    ),
  );

  @override
  State<QuickProductSheet> createState() => _QuickProductSheetState();
}

class _QuickProductSheetState extends State<QuickProductSheet> {
  late final TextEditingController _nameController;
  final _purchasePriceController = TextEditingController();
  final _sellPriceController = TextEditingController();
  final _minStockController = TextEditingController();
  int? _categoryId;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    if (widget.categories.isNotEmpty) _categoryId = widget.categories.first.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _purchasePriceController.dispose();
    _sellPriceController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final categoryId = _categoryId;
    if (categoryId == null) {
      setState(() => _errorMessage = 'يرجى اختيار التصنيف أولاً');
      return;
    }
    if (_nameController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'اسم الصنف مطلوب');
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final result = await widget.onCreate(
      categoryId: categoryId,
      name: _nameController.text,
      purchasePrice: InvoiceFormatters.parseOptionalNumber(
        _purchasePriceController.text,
      ),
      sellPrice: InvoiceFormatters.parseOptionalNumber(
        _sellPriceController.text,
      ),
      minStock: InvoiceFormatters.parseOptionalNumber(_minStockController.text),
    );
    if (!mounted) return;
    switch (result) {
      case InvoiceSuccess(:final value):
        Navigator.of(context).pop(value);
      case InvoiceError(:final failure):
        setState(() {
          _isSaving = false;
          _errorMessage = failure.message;
        });
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: AppSpacing.pageMargin,
      end: AppSpacing.pageMargin,
      top: AppSpacing.gutterMd,
      bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.gutterLg,
    ),
    child: SingleChildScrollView(
      child: QuickProductFormFields(
        categories: widget.categories,
        selectedCategoryId: _categoryId,
        nameController: _nameController,
        purchasePriceController: _purchasePriceController,
        sellPriceController: _sellPriceController,
        minStockController: _minStockController,
        isSaving: _isSaving,
        errorMessage: _errorMessage,
        onCategoryChanged: (v) => setState(() => _categoryId = v),
        onSubmit: _submit,
        onClose: () => Navigator.of(context).pop(),
      ),
    ),
  );
}

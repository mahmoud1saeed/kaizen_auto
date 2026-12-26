import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/inventory_failure.dart';

/// Dialog used for adding a new category or renaming an existing one.
class CategoryFormDialog extends StatefulWidget {
  const CategoryFormDialog({
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    this.initialName = '',
    super.key,
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final Future<InventoryResult<void>> Function(String name) onSubmit;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String submitLabel,
    required Future<InventoryResult<void>> Function(String name) onSubmit,
    String initialName = '',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => CategoryFormDialog(
        title: title,
        submitLabel: submitLabel,
        initialName: initialName,
        onSubmit: onSubmit,
      ),
    );
    return result ?? false;
  }

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final result = await widget.onSubmit(_nameController.text);
    if (!mounted) return;
    switch (result) {
      case InventorySuccess():
        Navigator.of(context).pop(true);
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

    return AlertDialog(
      title: Text(widget.title, style: textTheme.headlineMedium),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              enabled: !_submitting,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              style: textTheme.bodyMedium,
              decoration: const InputDecoration(
                labelText: 'اسم التصنيف',
                hintText: 'مثال: بطاريات',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'يرجى إدخال اسم التصنيف'
                  : null,
            ),
            if (_errorText != null) ...[
              const SizedBox(height: AppSpacing.gutterSm),
              Text(
                _errorText!,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.crimsonText,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.crispWhite,
                  ),
                )
              : Text(widget.submitLabel),
        ),
      ],
    );
  }
}

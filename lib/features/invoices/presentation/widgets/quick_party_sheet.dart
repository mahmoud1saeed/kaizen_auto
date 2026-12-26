import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/invoice_entity.dart';
import '../../domain/entities/invoice_enums.dart';
import '../../domain/entities/invoice_failure.dart';

/// Quick-create bottom sheet for adding a customer or supplier mid-invoice.
class QuickPartySheet extends StatefulWidget {
  const QuickPartySheet({
    required this.partyType,
    required this.onCreate,
    super.key,
  });

  final InvoicePartyType partyType;
  final Future<InvoiceResult<InvoicePartyOption>> Function({
    required String name,
    String? phone,
    String? notes,
  })
  onCreate;

  static Future<InvoicePartyOption?> show(
    BuildContext context, {
    required InvoicePartyType partyType,
    required Future<InvoiceResult<InvoicePartyOption>> Function({
      required String name,
      String? phone,
      String? notes,
    })
    onCreate,
  }) => showModalBottomSheet<InvoicePartyOption>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.crispWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (_) => QuickPartySheet(partyType: partyType, onCreate: onCreate),
  );

  @override
  State<QuickPartySheet> createState() => _QuickPartySheetState();
}

class _QuickPartySheetState extends State<QuickPartySheet> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final result = await widget.onCreate(
      name: _nameController.text,
      phone: _phoneController.text,
      notes: _notesController.text,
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
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final roleLabel = widget.partyType == InvoicePartyType.customer
        ? 'عميل جديد'
        : 'مورد جديد';

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.pageMargin,
        end: AppSpacing.pageMargin,
        top: AppSpacing.gutterMd,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.gutterLg,
      ),
      child: SingleChildScrollView(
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
            const SizedBox(height: AppSpacing.gutterMd),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('إضافة $roleLabel', style: textTheme.headlineMedium),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            TextField(
              controller: _nameController,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'الاسم *',
                filled: true,
                fillColor: AppColors.coolOffWhite,
                border: OutlineInputBorder(borderRadius: AppRadii.cardMd),
              ),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'رقم الهاتف (اختياري)',
                filled: true,
                fillColor: AppColors.coolOffWhite,
                border: OutlineInputBorder(borderRadius: AppRadii.cardMd),
              ),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                filled: true,
                fillColor: AppColors.coolOffWhite,
                border: OutlineInputBorder(borderRadius: AppRadii.cardMd),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: AppSpacing.gutterMd),
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
                decoration: BoxDecoration(
                  color: AppColors.crimsonTint,
                  borderRadius: AppRadii.cardMd,
                ),
                child: Text(
                  _errorMessage!,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.crimsonText,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.gutterLg),
            FilledButton(
              onPressed: _isSaving ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepSlateNavy,
                foregroundColor: AppColors.crispWhite,
                padding: const EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.gutterMd,
                ),
                shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.crispWhite,
                      ),
                    )
                  : const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}

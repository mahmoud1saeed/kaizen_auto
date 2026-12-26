import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/party_entity.dart';
import '../../domain/entities/party_enums.dart';
import 'parties_segmented_tabs.dart';

/// Opens the Add/Edit customer or supplier dialog and saves via [onSubmit].
Future<bool> showPartyFormDialog({
  required BuildContext context,
  required LedgerPartyType initialType,
  required Future<String?> Function(PartyFormInput input) onSubmit,
  PartyEntity? existingParty,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PartyFormDialog(
      initialType: existingParty?.type ?? initialType,
      existingParty: existingParty,
      onSubmit: onSubmit,
    ),
  );
  return result ?? false;
}

class _PartyFormDialog extends StatefulWidget {
  const _PartyFormDialog({
    required this.initialType,
    required this.onSubmit,
    this.existingParty,
  });

  final LedgerPartyType initialType;
  final PartyEntity? existingParty;
  final Future<String?> Function(PartyFormInput input) onSubmit;

  @override
  State<_PartyFormDialog> createState() => _PartyFormDialogState();
}

class _PartyFormDialogState extends State<_PartyFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _notesController;
  late LedgerPartyType _type;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEdit => widget.existingParty != null;

  @override
  void initState() {
    super.initState();
    final party = widget.existingParty;
    _type = widget.initialType;
    _nameController = TextEditingController(text: party?.name ?? '');
    _phoneController = TextEditingController(text: party?.phone ?? '');
    _notesController = TextEditingController(text: party?.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final error = await widget.onSubmit(
      PartyFormInput(
        id: widget.existingParty?.id,
        name: _nameController.text.trim(),
        type: _type,
        phone: _phoneController.text.trim(),
        notes: _notesController.text.trim(),
      ),
    );

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSaving = false;
        _errorMessage = error;
      });
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(
        _isEdit ? 'تعديل بيانات الحساب' : 'إضافة حساب جديد',
        style: theme.textTheme.headlineMedium,
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PartiesSegmentedTabs<LedgerPartyType>(
                firstValue: LedgerPartyType.customer,
                firstLabel: 'عميل',
                secondValue: LedgerPartyType.supplier,
                secondLabel: 'مورد',
                selectedValue: _type,
                onSelected: (value) => setState(() => _type = value),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'الاسم *',
                  hintText: 'مثال: ورشة النور لصيانة السيارات',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال الاسم';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف (اختياري)',
                  hintText: '01012345678',
                ),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  hintText: 'العنوان أو تفاصيل إضافية...',
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.gutterMd),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.gutterSm),
                  decoration: BoxDecoration(
                    color: AppColors.crimsonTint,
                    borderRadius: AppRadii.cardSm,
                  ),
                  child: Text(
                    _errorMessage!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.crimsonText,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _handleSave,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.crispWhite,
                  ),
                )
              : Text(_isEdit ? 'حفظ التعديلات' : 'إضافة'),
        ),
      ],
    );
  }
}

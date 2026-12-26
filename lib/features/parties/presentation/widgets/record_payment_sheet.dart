import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/party_entity.dart';
import '../utils/parties_formatters.dart';

/// Opens the `"تسجيل دفعة سداد"` modal bottom sheet.
Future<bool> showRecordPaymentSheet({
  required BuildContext context,
  required PartyEntity party,
  required List<PartyInvoiceSummary> openInvoices,
  required Future<String?> Function(RecordPaymentInput input) onSubmit,
  PartyInvoiceSummary? initialInvoice,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _RecordPaymentSheet(
      party: party,
      openInvoices: openInvoices,
      initialInvoice: initialInvoice,
      onSubmit: onSubmit,
    ),
  );
  return result ?? false;
}

class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet({
    required this.party,
    required this.openInvoices,
    required this.onSubmit,
    this.initialInvoice,
  });

  final PartyEntity party;
  final List<PartyInvoiceSummary> openInvoices;
  final PartyInvoiceSummary? initialInvoice;
  final Future<String?> Function(RecordPaymentInput input) onSubmit;

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late PartyInvoiceSummary _selectedInvoice;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isInvoiceLocked => widget.initialInvoice != null;

  @override
  void initState() {
    super.initState();
    _selectedInvoice = widget.initialInvoice ?? widget.openInvoices.first;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double? _parseAmount(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  void _fillFullRemaining() {
    _amountController.text = PartiesFormatters.formatInputAmount(
      _selectedInvoice.remainingAmount,
    );
    _formKey.currentState?.validate();
    setState(() => _errorMessage = null);
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = _parseAmount(_amountController.text);
    if (amount == null) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final error = await widget.onSubmit(
      RecordPaymentInput(
        partyId: widget.party.id,
        invoiceId: _selectedInvoice.id,
        amount: amount,
        note: _noteController.text.trim(),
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
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxAmount = _selectedInvoice.remainingAmount;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterMd,
        AppSpacing.pageMargin,
        AppSpacing.gutterLg + bottomInset,
      ),
      child: SingleChildScrollView(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تسجيل دفعة سداد',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.party.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                    tooltip: 'إغلاق',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              if (_isInvoiceLocked || widget.openInvoices.length == 1)
                _SelectedInvoiceBanner(invoice: _selectedInvoice)
              else
                DropdownButtonFormField<int>(
                  initialValue: _selectedInvoice.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'اختر الفاتورة',
                  ),
                  items: widget.openInvoices
                      .map(
                        (inv) => DropdownMenuItem<int>(
                          value: inv.id,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                inv.invoiceNumber,
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.deepSlateNavy,
                                ),
                                textDirection: TextDirection.ltr,
                              ),
                              Text(
                                'متبقي ${PartiesFormatters.formatCurrency(inv.remainingAmount)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.crimsonText,
                                  fontFeatures: AppTypography.tabularFeatures,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (selectedId) {
                    if (selectedId == null) return;
                    final next = widget.openInvoices.firstWhere(
                      (i) => i.id == selectedId,
                    );
                    setState(() {
                      _selectedInvoice = next;
                      _errorMessage = null;
                    });
                    _formKey.currentState?.validate();
                  },
                ),
              const SizedBox(height: AppSpacing.gutterMd),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterSm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.crimsonTint,
                  borderRadius: AppRadii.cardMd,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المتبقي على الفاتورة',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.crimsonText,
                      ),
                    ),
                    Text(
                      PartiesFormatters.formatCurrency(maxAmount),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.crimsonText,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'مبلغ السداد *',
                  hintText: '0',
                  suffixText: 'ج.م',
                ),
                validator: (value) {
                  final parsed = _parseAmount(value ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'أدخل مبلغاً أكبر من صفر';
                  }
                  if (parsed > maxAmount + 0.001) {
                    return 'المبلغ يتجاوز المتبقي (${PartiesFormatters.formatCurrency(maxAmount)})';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ActionChip(
                  avatar: const Icon(
                    Icons.done_all,
                    size: 16,
                    color: AppColors.amberText,
                  ),
                  label: Text(
                    'سداد كامل المتبقي (${PartiesFormatters.formatCurrency(maxAmount)})',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.amberText,
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                  ),
                  backgroundColor: AppColors.amberTint,
                  side: const BorderSide(
                    color: AppColors.automotiveAmber,
                    width: 1,
                  ),
                  onPressed: _isSaving ? null : _fillFullRemaining,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'ملاحظة (اختياري)',
                  hintText: 'مثال: دفعة نقدية / تحويل إنستاباي',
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
              const SizedBox(height: AppSpacing.gutterLg),
              FilledButton(
                onPressed: _isSaving ? null : _handleSave,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.crispWhite,
                        ),
                      )
                    : const Text('تأكيد السداد'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedInvoiceBanner extends StatelessWidget {
  const _SelectedInvoiceBanner({required this.invoice});

  final PartyInvoiceSummary invoice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadii.cardMd,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الفاتورة المستهدفة', style: theme.textTheme.labelSmall),
              const SizedBox(height: 2),
              Text(
                invoice.invoiceNumber,
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.deepSlateNavy,
                  fontWeight: FontWeight.w600,
                ),
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
          Text(
            PartiesFormatters.formatDate(invoice.createdAt),
            style: theme.textTheme.labelSmall,
            textDirection: TextDirection.ltr,
          ),
        ],
      ),
    );
  }
}

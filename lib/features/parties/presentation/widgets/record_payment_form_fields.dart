import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/parties/presentation/utils/parties_formatters.dart';

/// Header section for the record payment bottom sheet.
class RecordPaymentHeader extends StatelessWidget {
  const RecordPaymentHeader({
    required this.partyName,
    required this.isSaving,
    required this.onClose,
    super.key,
  });

  final String partyName;
  final bool isSaving;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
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
                    partyName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: isSaving ? null : onClose,
              icon: const Icon(Icons.close),
              tooltip: 'إغلاق',
            ),
          ],
        ),
      ],
    );
  }
}

/// Amount input, full-remaining quick chip, note field, and error banner.
class RecordPaymentFormFields extends StatelessWidget {
  const RecordPaymentFormFields({
    required this.amountController,
    required this.noteController,
    required this.maxAmount,
    required this.isSaving,
    required this.amountValidator,
    required this.onFillFullRemaining,
    this.errorMessage,
    super.key,
  });

  final TextEditingController amountController;
  final TextEditingController noteController;
  final double maxAmount;
  final bool isSaving;
  final FormFieldValidator<String> amountValidator;
  final VoidCallback onFillFullRemaining;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
          validator: amountValidator,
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
            side: const BorderSide(color: AppColors.automotiveAmber, width: 1),
            onPressed: isSaving ? null : onFillFullRemaining,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        TextFormField(
          controller: noteController,
          maxLines: 2,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'ملاحظة (اختياري)',
            hintText: 'مثال: دفعة نقدية / تحويل إنستاباي',
          ),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsets.all(AppSpacing.gutterSm),
            decoration: BoxDecoration(
              color: AppColors.crimsonTint,
              borderRadius: AppRadii.cardSm,
            ),
            child: Text(
              errorMessage!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.crimsonText,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

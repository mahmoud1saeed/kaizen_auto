import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Inline validation error banner shown on the create invoice screen.
class CreateInvoiceErrorBanner extends StatelessWidget {
  const CreateInvoiceErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.crimsonTint,
        borderRadius: AppRadii.cardMd,
        border: Border.all(color: AppColors.crimson.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            size: 18,
            color: AppColors.crimsonText,
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: Text(
              message,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.crimsonText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky bottom save button bar staying above the keyboard.
class CreateInvoiceSaveBar extends StatelessWidget {
  const CreateInvoiceSaveBar({
    super.key,
    required this.isSubmitting,
    required this.onSave,
  });

  final bool isSubmitting;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.crispWhite,
        border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.gutterMd,
          ),
          child: FilledButton(
            onPressed: isSubmitting ? null : onSave,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.deepSlateNavy,
              foregroundColor: AppColors.crispWhite,
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.gutterMd + 2,
              ),
              shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
            ),
            child: isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.crispWhite,
                    ),
                  )
                : Text(
                    'حفظ الفاتورة',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.crispWhite,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

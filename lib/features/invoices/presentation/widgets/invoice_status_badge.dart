import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/invoice_enums.dart';

/// Semantic pill badge for invoice payment status or voided state.
class InvoicePaymentStatusBadge extends StatelessWidget {
  const InvoicePaymentStatusBadge({
    required this.status,
    required this.isVoided,
    super.key,
  });

  final InvoicePaymentStatus status;
  final bool isVoided;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final (bg, fg, label) = isVoided
        ? (AppColors.surfaceMuted, AppColors.onSurfaceVariant, 'ملغاة')
        : switch (status) {
            InvoicePaymentStatus.paid => (
              AppColors.emeraldTint,
              AppColors.emeraldText,
              status.shortArabicLabel,
            ),
            InvoicePaymentStatus.partial => (
              AppColors.amberTint,
              AppColors.amberText,
              status.shortArabicLabel,
            ),
            InvoicePaymentStatus.credit => (
              AppColors.crimsonTint,
              AppColors.crimsonText,
              status.shortArabicLabel,
            ),
          };

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterXs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.pill),
      child: Text(label, style: textTheme.labelSmall?.copyWith(color: fg)),
    );
  }
}

/// Compact pill badge indicating invoice direction (`بيع` / `شراء`).
class InvoiceTypeBadge extends StatelessWidget {
  const InvoiceTypeBadge({required this.type, super.key});

  final InvoiceDirection type;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isSale = type == InvoiceDirection.sale;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.gutterSm + 2,
        vertical: AppSpacing.gutterXs,
      ),
      decoration: BoxDecoration(
        color: isSale ? AppColors.surfaceMuted : AppColors.amberTint,
        borderRadius: AppRadii.pill,
      ),
      child: Text(
        type.arabicLabel,
        style: textTheme.labelSmall?.copyWith(
          color: isSale ? AppColors.deepSlateNavy : AppColors.amberText,
        ),
      ),
    );
  }
}

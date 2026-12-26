import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/party_entity.dart';
import '../utils/parties_formatters.dart';

/// Card representing a recorded payment row inside the Party Details screen.
class PartyPaymentCard extends StatelessWidget {
  const PartyPaymentCard({required this.payment, super.key});

  final PartyPaymentEntity payment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = payment.note?.trim();
    final invoiceNumber = payment.invoiceNumber?.trim();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.emeraldTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check_circle_outline,
              size: 20,
              color: AppColors.emeraldText,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PartiesFormatters.formatCurrency(payment.amount),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.emeraldText,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  PartiesFormatters.formatDateTime(payment.paidAt),
                  style: theme.textTheme.labelSmall,
                  textDirection: TextDirection.ltr,
                ),
                if (note != null && note.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    note,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (invoiceNumber != null && invoiceNumber.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.gutterSm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterSm,
                vertical: AppSpacing.gutterXs,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: AppRadii.cardSm,
                border: Border.all(color: AppColors.cardBorder, width: 1),
              ),
              child: Text(
                invoiceNumber,
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.deepSlateNavy,
                ),
                textDirection: TextDirection.ltr,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

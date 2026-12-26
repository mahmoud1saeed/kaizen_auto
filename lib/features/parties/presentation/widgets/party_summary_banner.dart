import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../utils/parties_formatters.dart';

/// Dark slate summary banner showing total receivables/payables and active period.
class PartySummaryBanner extends StatelessWidget {
  const PartySummaryBanner({
    required this.title,
    required this.periodCaption,
    required this.amount,
    required this.icon,
    this.footer,
    super.key,
  });

  final String title;
  final String periodCaption;
  final double amount;
  final IconData icon;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.deepSlateNavy,
        borderRadius: AppRadii.cardLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.crispWhite.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      periodCaption,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.crispWhite.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      PartiesFormatters.formatCurrency(amount),
                      style: theme.textTheme.displayMedium?.copyWith(
                        color: AppColors.crispWhite,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.crispWhite.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 24, color: AppColors.crispWhite),
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            footer!,
          ],
        ],
      ),
    );
  }
}

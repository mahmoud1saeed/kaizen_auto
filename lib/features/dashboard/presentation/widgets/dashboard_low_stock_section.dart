import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:kaizen_auto/features/dashboard/presentation/utils/dashboard_formatters.dart';

/// Low-stock alerts list section matching `kaizen_auto_1/code.html`.
class DashboardLowStockSection extends StatelessWidget {
  const DashboardLowStockSection({
    required this.alerts,
    required this.onViewAll,
    super.key,
  });

  final List<LowStockAlertItem> alerts;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('تنبيهات النواقص', style: textTheme.titleMedium),
            InkWell(
              onTap: onViewAll,
              borderRadius: AppRadii.cardSm,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.gutterXs,
                  vertical: 2,
                ),
                child: Text('عرض الكل', style: textTheme.labelMedium),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (alerts.isEmpty)
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.crispWhite,
              borderRadius: AppRadii.cardMd,
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.emeraldText,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Text(
                    'المخزون ممتاز — لا توجد نواقص حالياً',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < alerts.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
                _AlertCard(alert: alerts[i], onTap: onViewAll),
              ],
            ],
          ),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, required this.onTap});

  final LowStockAlertItem alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.crispWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardMd,
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.productName,
                      style: textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.gutterSm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: AppRadii.pill,
                      ),
                      child: Text(
                        alert.categoryName,
                        style: textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.crimsonTint,
                  borderRadius: AppRadii.pill,
                ),
                child: Text(
                  'متبقي ${DashboardFormatters.formatQuantity(alert.quantity)}',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.crimsonText,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

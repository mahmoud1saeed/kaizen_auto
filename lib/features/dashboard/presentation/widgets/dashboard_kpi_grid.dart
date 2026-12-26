import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:kaizen_auto/features/dashboard/presentation/utils/dashboard_formatters.dart';
import 'package:kaizen_auto/features/dashboard/presentation/widgets/dashboard_kpi_card.dart';

/// 2x2 KPI summary grid matching `kaizen_auto_1/code.html`.
class DashboardKpiGrid extends StatelessWidget {
  const DashboardKpiGrid({
    required this.summary,
    required this.onLowStockTap,
    required this.onAccountsTap,
    super.key,
  });

  final DashboardSummary summary;
  final VoidCallback onLowStockTap;
  final VoidCallback onAccountsTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: DashboardKpiCard(
                  title: 'مبيعات اليوم',
                  icon: Icons.payments_outlined,
                  iconColor: AppColors.deepSlateNavy,
                  backgroundColor: AppColors.crispWhite,
                  titleColor: AppColors.onSurfaceVariant,
                  child: Text(
                    DashboardFormatters.formatCurrency(summary.todaySalesTotal),
                    style: textTheme.headlineMedium?.copyWith(
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(
                child: DashboardKpiCard(
                  title: 'نواقص المخزون',
                  icon: Icons.warning_amber_rounded,
                  iconColor: AppColors.crimson,
                  backgroundColor: AppColors.crispWhite,
                  titleColor: AppColors.onSurfaceVariant,
                  onTap: onLowStockTap,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: AppSpacing.gutterXs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.crimsonTint,
                      borderRadius: AppRadii.pill,
                    ),
                    child: Text(
                      DashboardFormatters.formatItemsCount(
                        summary.lowStockCount,
                      ),
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.crimsonText,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: DashboardKpiCard(
                  title: 'مستحقات لك',
                  icon: Icons.arrow_downward,
                  iconColor: AppColors.emeraldText,
                  backgroundColor: AppColors.emeraldTint,
                  titleColor: AppColors.emeraldText,
                  onTap: onAccountsTap,
                  child: Text(
                    DashboardFormatters.formatCurrency(
                      summary.totalReceivables,
                    ),
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.emeraldText,
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(
                child: DashboardKpiCard(
                  title: 'مستحقات عليك',
                  icon: Icons.arrow_upward,
                  iconColor: AppColors.amberText,
                  backgroundColor: AppColors.amberTint,
                  titleColor: AppColors.amberText,
                  onTap: onAccountsTap,
                  child: Text(
                    DashboardFormatters.formatCurrency(summary.totalPayables),
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.amberText,
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

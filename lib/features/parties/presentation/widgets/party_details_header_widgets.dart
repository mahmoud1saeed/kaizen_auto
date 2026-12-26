import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/parties/presentation/utils/parties_formatters.dart';

/// Card displaying a party's optional phone number and notes.
class PartyInfoCard extends StatelessWidget {
  const PartyInfoCard({this.phone, this.notes, super.key});

  final String? phone;
  final String? notes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (phone != null && phone!.isNotEmpty)
            Row(
              children: [
                const Icon(
                  Icons.phone_outlined,
                  size: 16,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Text(
                  phone!,
                  style: AppTypography.monoSmall.copyWith(
                    color: AppColors.deepSlateNavy,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          if (phone != null &&
              phone!.isNotEmpty &&
              notes != null &&
              notes!.isNotEmpty)
            const SizedBox(height: AppSpacing.gutterSm),
          if (notes != null && notes!.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.notes_outlined,
                  size: 16,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Text(
                    notes!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Footer inside the party details summary banner showing billed/paid totals.
class PartyBannerFooter extends StatelessWidget {
  const PartyBannerFooter({
    required this.totalBilled,
    required this.totalPaid,
    required this.canSettle,
    required this.onSettle,
    super.key,
  });

  final double totalBilled;
  final double totalPaid;
  final bool canSettle;
  final VoidCallback onSettle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(color: AppColors.crispWhite.withValues(alpha: 0.14)),
        const SizedBox(height: AppSpacing.gutterSm),
        Row(
          children: [
            Expanded(
              child: _MiniStat(
                label: 'إجمالي الفواتير',
                value: PartiesFormatters.formatCurrency(totalBilled),
              ),
            ),
            Expanded(
              child: _MiniStat(
                label: 'إجمالي المدفوع',
                value: PartiesFormatters.formatCurrency(totalPaid),
              ),
            ),
          ],
        ),
        if (canSettle) ...[
          const SizedBox(height: AppSpacing.gutterMd),
          FilledButton.icon(
            onPressed: onSettle,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.automotiveAmber,
              foregroundColor: AppColors.crispWhite,
              textStyle: theme.textTheme.labelLarge,
            ),
            icon: const Icon(Icons.payments_outlined, size: 18),
            label: const Text('تسجيل دفعة سداد'),
          ),
        ],
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.crispWhite.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: AppColors.crispWhite,
            fontFeatures: AppTypography.tabularFeatures,
          ),
        ),
      ],
    );
  }
}

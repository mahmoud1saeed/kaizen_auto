import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/party_entity.dart';
import '../utils/parties_formatters.dart';

/// Party ledger card matching `kaizen_auto_5/code.html` and `prices.png`.
class PartyCard extends StatelessWidget {
  const PartyCard({
    required this.summary,
    required this.onTap,
    required this.onSettlePayment,
    super.key,
  });

  final PartyLedgerSummary summary;
  final VoidCallback onTap;
  final VoidCallback onSettlePayment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final party = summary.party;
    final isSettled = summary.isSettled;
    final phone = party.phone?.trim();

    return Material(
      color: AppColors.crispWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardLg,
        side: const BorderSide(color: AppColors.cardBorder, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardLg,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      party.name,
                      style: theme.textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (phone != null && phone.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        phone,
                        style: AppTypography.monoSmall,
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _BalanceBadge(
                    isSettled: isSettled,
                    label: isSettled
                        ? 'خالص'
                        : '${party.type.balancePrefix} ${PartiesFormatters.formatCurrency(summary.remainingBalance)}',
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  _SettleButton(enabled: !isSettled, onTap: onSettlePayment),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceBadge extends StatelessWidget {
  const _BalanceBadge({required this.isSettled, required this.label});

  final bool isSettled;
  final String label;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSettled ? AppColors.emeraldTint : AppColors.crimsonTint;
    final fgColor = isSettled ? AppColors.emeraldText : AppColors.crimsonText;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterXs,
      ),
      decoration: BoxDecoration(color: bgColor, borderRadius: AppRadii.pill),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fgColor,
          fontFeatures: AppTypography.tabularFeatures,
        ),
      ),
    );
  }
}

class _SettleButton extends StatelessWidget {
  const _SettleButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = enabled ? AppColors.crispWhite : AppColors.surfaceMuted;
    final borderColor = enabled
        ? AppColors.automotiveAmber
        : AppColors.cardBorder;
    final fgColor = enabled
        ? AppColors.amberText
        : AppColors.onSurfaceVariant.withValues(alpha: 0.6);

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardMd,
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: AppRadii.cardMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: 6,
          ),
          child: Text(
            'سداد دفعة',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: fgColor),
          ),
        ),
      ),
    );
  }
}

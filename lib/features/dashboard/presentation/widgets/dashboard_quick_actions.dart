import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Three quick-action buttons matching `kaizen_auto_1/code.html`.
class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({
    required this.onNewSale,
    required this.onNewPurchase,
    required this.onAddProduct,
    super.key,
  });

  final VoidCallback onNewSale;
  final VoidCallback onNewPurchase;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _QuickActionButton(
              label: '+ فاتورة بيع',
              backgroundColor: AppColors.deepSlateNavy,
              foregroundColor: AppColors.crispWhite,
              onPressed: onNewSale,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _QuickActionButton(
              label: '+ فاتورة شراء',
              backgroundColor: AppColors.crispWhite,
              foregroundColor: AppColors.amberText,
              borderColor: AppColors.automotiveAmber,
              overlayColor: AppColors.amberTint,
              onPressed: onNewPurchase,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: _QuickActionButton(
              label: '+ إضافة صنف',
              backgroundColor: AppColors.crispWhite,
              foregroundColor: AppColors.deepSlateNavy,
              borderColor: AppColors.cardBorder,
              overlayColor: AppColors.surfaceMuted,
              onPressed: onAddProduct,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
    this.borderColor,
    this.overlayColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final Color? overlayColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardMd,
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor!, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        splashColor: overlayColor,
        highlightColor: overlayColor?.withValues(alpha: 0.6),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.gutterSm,
            vertical: AppSpacing.gutterMd,
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(color: foregroundColor),
            ),
          ),
        ),
      ),
    );
  }
}

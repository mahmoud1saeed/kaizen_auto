import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Top bar matching `kaizen_auto_1/code.html` (brand badge, title, settings icon).
class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DashboardAppBar({required this.onSettingsTap, super.key});

  final VoidCallback onSettingsTap;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.crispWhite,
        border: Border(
          bottom: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.gutterMd,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.deepSlateNavy,
                      borderRadius: AppRadii.cardMd,
                    ),
                    child: const Icon(
                      Icons.oil_barrel_outlined,
                      size: 20,
                      color: AppColors.crispWhite,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'Kaizen Auto',
                      style: textTheme.headlineMedium?.copyWith(
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: onSettingsTap,
                tooltip: 'الإعدادات',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.crispWhite,
                  foregroundColor: AppColors.deepSlateNavy,
                  minimumSize: const Size(40, 40),
                  fixedSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                  side: const BorderSide(color: AppColors.cardBorder),
                ),
                icon: const Icon(Icons.settings_outlined, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

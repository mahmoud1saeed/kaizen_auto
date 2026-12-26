import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Section 3: Security placeholder (PIN lock ready for M6) and version footer.
class SecuritySection extends StatelessWidget {
  const SecuritySection({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('الأمان', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
          decoration: BoxDecoration(
            color: AppColors.crispWhite,
            borderRadius: AppRadii.cardLg,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: AppRadii.cardMd,
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 20,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'قفل التطبيق برمز PIN',
                            style: textTheme.titleSmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterSm),
                        Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.gutterSm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: AppRadii.pill,
                          ),
                          child: Text('قريباً', style: textTheme.labelSmall),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'حماية بيانات المحل برمز سري (متاح في التحديث القادم)',
                      style: textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const Switch(value: false, onChanged: null),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        Center(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              'Kaizen Auto — v1.0.0 (Offline)',
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

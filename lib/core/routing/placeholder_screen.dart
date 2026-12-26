import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_routes.dart';

/// Temporary Milestone M1 placeholder view for top-level tabs and settings.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    required this.title,
    required this.icon,
    this.subtitle,
    this.showSettingsAction = false,
    this.isBrandHeader = false,
    super.key,
  });

  final String title;
  final IconData icon;
  final String? subtitle;
  final bool showSettingsAction;
  final bool isBrandHeader;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: isBrandHeader
            ? Row(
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
                  const Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('Kaizen Auto'),
                  ),
                ],
              )
            : Text(title),
        actions: showSettingsAction
            ? [
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: AppSpacing.gutterSm,
                  ),
                  child: IconButton(
                    tooltip: 'الإعدادات',
                    onPressed: () => context.pushNamed(AppRoutes.settingsName),
                    icon: const Icon(Icons.settings_outlined, size: 20),
                  ),
                ),
              ]
            : null,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.section),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.section),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: AppRadii.cardLg,
                    ),
                    child: Icon(icon, size: 28, color: AppColors.deepSlateNavy),
                  ),
                  const SizedBox(height: AppSpacing.gutterLg),
                  Text(title, style: textTheme.headlineMedium),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.gutterSm),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fallback view displayed when `go_router` receives an unmatched path.
class RouteNotFoundScreen extends StatelessWidget {
  const RouteNotFoundScreen({this.error, super.key});

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('صفحة غير موجودة')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.section),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.crimson,
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              Text(
                'تعذر العثور على الصفحة المطلوبة',
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              FilledButton(
                onPressed: () => context.goNamed(AppRoutes.homeName),
                child: const Text('العودة للرئيسية'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

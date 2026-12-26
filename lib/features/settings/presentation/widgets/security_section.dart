import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_cubit.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_state.dart';
import 'package:kaizen_auto/features/auth/presentation/widgets/pin_entry_sheet.dart';

/// Section 3: Local 4-digit PIN lock controls and offline version footer.
class SecuritySection extends StatelessWidget {
  const SecuritySection({super.key});

  Future<void> _onTogglePin(BuildContext context, bool enable) async {
    final mode = enable ? PinFlowMode.enable : PinFlowMode.disable;
    final ok = await PinEntrySheet.show(context, mode: mode);
    if (!context.mounted || !ok) return;
    _showSnack(
      context,
      enable ? 'تم تفعيل قفل التطبيق برمز PIN' : 'تم تعطيل قفل التطبيق',
    );
  }

  Future<void> _onChangePin(BuildContext context) async {
    final ok = await PinEntrySheet.show(context, mode: PinFlowMode.change);
    if (!context.mounted || !ok) return;
    _showSnack(context, 'تم تغيير رمز الـ PIN بنجاح');
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.deepSlateNavy,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('الأمان', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.gutterSm),
        BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final isEnabled = state.isEnabled;

            return Container(
              decoration: BoxDecoration(
                color: AppColors.crispWhite,
                borderRadius: AppRadii.cardLg,
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.all(
                      AppSpacing.gutterLg,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isEnabled
                                ? AppColors.emeraldTint
                                : AppColors.surfaceMuted,
                            borderRadius: AppRadii.cardMd,
                          ),
                          child: Icon(
                            isEnabled
                                ? Icons.lock_outline_rounded
                                : Icons.lock_open_rounded,
                            size: 20,
                            color: isEnabled
                                ? AppColors.emeraldText
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'قفل التطبيق برمز PIN',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isEnabled
                                    ? 'مفعّل — يُطلب رمز PIN عند فتح التطبيق'
                                    : 'حماية بيانات المحل برمز سري من 4 أرقام',
                                style: textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: isEnabled,
                          onChanged: state.isBusy
                              ? null
                              : (value) => _onTogglePin(context, value),
                        ),
                      ],
                    ),
                  ),
                  if (isEnabled) ...[
                    const Divider(height: 1, color: AppColors.cardBorder),
                    InkWell(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(AppRadii.lg),
                      ),
                      onTap: state.isBusy ? null : () => _onChangePin(context),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacing.gutterLg,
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
                                Icons.pin_outlined,
                                size: 20,
                                color: AppColors.deepSlateNavy,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterMd),
                            Expanded(
                              child: Text(
                                'تغيير رمز الـ PIN',
                                style: textTheme.titleSmall,
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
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

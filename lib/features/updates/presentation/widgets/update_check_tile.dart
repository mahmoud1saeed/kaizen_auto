import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/core/di/service_locator.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_cubit.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_state.dart';
import 'package:kaizen_auto/features/updates/presentation/widgets/update_dialog.dart';

/// Settings section tile (`التحقق من التحديثات`) showing current version and
/// triggering a manual GitHub Releases check.
class UpdateCheckTile extends StatefulWidget {
  const UpdateCheckTile({super.key});

  @override
  State<UpdateCheckTile> createState() => _UpdateCheckTileState();
}

class _UpdateCheckTileState extends State<UpdateCheckTile> {
  late final UpdateCubit _cubit = sl<UpdateCubit>()..loadCurrentVersion();
  bool _dialogOpen = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    if (!_dialogOpen) {
      _cubit.close();
    }
    super.dispose();
  }

  Future<void> _onCheckPressed() async {
    await _cubit.checkForUpdates();
    if (!mounted) return;

    final state = _cubit.state;
    if (state.status == UpdateStatus.available) {
      _dialogOpen = true;
      await UpdateDialog.show(context, cubit: _cubit);
      _dialogOpen = false;
      if (_disposed) {
        await _cubit.close();
      }
      return;
    }

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (state.status == UpdateStatus.upToDate) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('التطبيق محدّث إلى آخر إصدار'),
          backgroundColor: AppColors.deepSlateNavy,
        ),
      );
    } else if (state.status == UpdateStatus.error &&
        state.errorMessage != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(state.errorMessage!),
          backgroundColor: AppColors.crimsonText,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('التحديثات', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.gutterSm),
        BlocBuilder<UpdateCubit, UpdateState>(
          bloc: _cubit,
          builder: (context, state) {
            final isChecking = state.status == UpdateStatus.checking;
            final versionLabel = state.currentVersion.isNotEmpty
                ? 'الإصدار الحالي: v${state.currentVersion}'
                : 'التحقق من وجود إصدار جديد عبر GitHub';

            return Container(
              decoration: BoxDecoration(
                color: AppColors.crispWhite,
                borderRadius: AppRadii.cardLg,
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: InkWell(
                borderRadius: AppRadii.cardLg,
                onTap: isChecking ? null : _onCheckPressed,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.amberTint,
                          borderRadius: AppRadii.cardMd,
                        ),
                        child: const Icon(
                          Icons.system_update_alt_rounded,
                          size: 20,
                          color: AppColors.automotiveAmber,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'التحقق من التحديثات',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isChecking
                                  ? 'جاري التحقق من التحديثات...'
                                  : versionLabel,
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      if (isChecking)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 22,
                          color: AppColors.onSurfaceVariant,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

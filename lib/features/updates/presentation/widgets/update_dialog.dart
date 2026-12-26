import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_cubit.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_state.dart';
import 'package:kaizen_auto/features/updates/presentation/widgets/update_dialog_content.dart';

/// Arabic RTL Material 3 dialog presenting release details, live download
/// progress, and one-tap APK installer launch.
class UpdateDialog extends StatelessWidget {
  const UpdateDialog({super.key});

  static Future<void> show(BuildContext context, {required UpdateCubit cubit}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: cubit.state.status != UpdateStatus.downloading,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const UpdateDialog()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<UpdateCubit, UpdateState>(
      builder: (context, state) {
        final release = state.release;
        final isDownloading = state.status == UpdateStatus.downloading;
        final cubit = context.read<UpdateCubit>();

        return PopScope(
          canPop: !isDownloading,
          child: AlertDialog(
            backgroundColor: AppColors.crispWhite,
            shape: RoundedRectangleBorder(borderRadius: AppRadii.cardXl),
            titlePadding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.gutterXl,
              AppSpacing.gutterXl,
              AppSpacing.gutterXl,
              AppSpacing.gutterSm,
            ),
            contentPadding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.gutterXl,
              vertical: AppSpacing.gutterSm,
            ),
            title: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.amberTint,
                    borderRadius: AppRadii.cardMd,
                  ),
                  child: const Icon(
                    Icons.system_update_rounded,
                    color: AppColors.automotiveAmber,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تحديث جديد متوفر', style: textTheme.titleMedium),
                      if (release != null)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            state.currentVersion.isNotEmpty
                                ? 'v${state.currentVersion} → v${release.displayVersion}'
                                : 'v${release.displayVersion}',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            content: UpdateDialogContent(state: state),
            actions: _buildActions(context, cubit, state),
          ),
        );
      },
    );
  }

  List<Widget> _buildActions(
    BuildContext context,
    UpdateCubit cubit,
    UpdateState state,
  ) {
    if (state.status == UpdateStatus.downloading) {
      return [
        TextButton(onPressed: cubit.cancelDownload, child: const Text('إلغاء')),
      ];
    }

    if (state.status == UpdateStatus.readyToInstall) {
      return [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
        FilledButton(
          onPressed: cubit.installDownloadedApk,
          child: const Text('تثبيت الآن'),
        ),
      ];
    }

    final retryDownload =
        state.status == UpdateStatus.error && state.downloadedFilePath == null;
    final retryInstall =
        state.status == UpdateStatus.error && state.downloadedFilePath != null;

    return [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('لاحقاً'),
      ),
      FilledButton(
        onPressed: retryInstall
            ? cubit.installDownloadedApk
            : cubit.startDownload,
        child: Text(
          retryInstall
              ? 'إعادة التثبيت'
              : (retryDownload ? 'إعادة المحاولة' : 'تحميل وتثبيت'),
        ),
      ),
    ];
  }
}

import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_state.dart';
import 'package:kaizen_auto/features/updates/presentation/widgets/update_dialog_progress.dart';

/// Scrollable release notes, download progress bar, and status banners for
/// [UpdateDialog].
class UpdateDialogContent extends StatelessWidget {
  const UpdateDialogContent({super.key, required this.state});

  final UpdateState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDownloading = state.status == UpdateStatus.downloading;
    final isReady = state.status == UpdateStatus.readyToInstall;
    final hasError = state.status == UpdateStatus.error;
    final notes = (state.release?.releaseNotes.isNotEmpty ?? false)
        ? state.release!.releaseNotes
        : 'تحسينات عامة وإصلاحات في الأداء والاستقرار.';

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ملاحظات الإصدار', style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.gutterXs),
          Container(
            constraints: const BoxConstraints(maxHeight: 180),
            padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadii.cardMd,
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: SingleChildScrollView(
              child: Text(notes, style: textTheme.bodySmall),
            ),
          ),
          if (isDownloading) ...[
            const SizedBox(height: AppSpacing.gutterLg),
            UpdateDialogProgress(
              progress: state.progress,
              receivedBytes: state.receivedBytes,
              totalBytes: state.totalBytes,
            ),
          ],
          if (isReady) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            Text(
              'اكتمل التحميل! اضغط على "تثبيت الآن" لمتابعة التحديث.',
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.emeraldText,
              ),
            ),
          ],
          if (hasError && state.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
              decoration: BoxDecoration(
                color: AppColors.crimsonTint,
                borderRadius: AppRadii.cardMd,
              ),
              child: Text(
                state.errorMessage!,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.crimsonText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

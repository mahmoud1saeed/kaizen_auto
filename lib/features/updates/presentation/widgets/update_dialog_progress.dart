import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Displays live APK streaming progress with downloaded MB and percentage.
class UpdateDialogProgress extends StatelessWidget {
  const UpdateDialogProgress({
    super.key,
    required this.progress,
    required this.receivedBytes,
    required this.totalBytes,
  });

  final double progress;
  final int receivedBytes;
  final int totalBytes;

  String _formatMb(int bytes) {
    final mb = bytes / (1024 * 1024);
    return mb.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isIndeterminate = progress < 0 || totalBytes <= 0;
    final percentText = isIndeterminate
        ? 'جاري التحميل...'
        : '${(progress * 100).round()}%';
    final sizeText = isIndeterminate
        ? '${_formatMb(receivedBytes)} ميجابايت'
        : '${_formatMb(receivedBytes)} / ${_formatMb(totalBytes)} ميجابايت';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: AppRadii.pill,
          child: LinearProgressIndicator(
            value: isIndeterminate ? null : progress.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppColors.surfaceMuted,
            color: AppColors.automotiveAmber,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              percentText,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.deepSlateNavy,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              sizeText,
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

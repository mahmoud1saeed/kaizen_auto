import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';

/// Numeric 3x4 keypad styled to match Kaizen Auto's industrial Material 3 theme.
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onBackspacePressed,
    this.enabled = true,
  });

  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspacePressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRow(const ['1', '2', '3']),
            const SizedBox(height: AppSpacing.gutterMd),
            _buildRow(const ['4', '5', '6']),
            const SizedBox(height: AppSpacing.gutterMd),
            _buildRow(const ['7', '8', '9']),
            const SizedBox(height: AppSpacing.gutterMd),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 72, height: 60),
                _DigitKey(
                  digit: '0',
                  enabled: enabled,
                  onPressed: () => onDigitPressed('0'),
                ),
                _BackspaceKey(
                  enabled: enabled,
                  onPressed: onBackspacePressed,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: digits
          .map(
            (digit) => _DigitKey(
              digit: digit,
              enabled: enabled,
              onPressed: () => onDigitPressed(digit),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({
    required this.digit,
    required this.enabled,
    required this.onPressed,
  });

  final String digit;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 60,
      child: Material(
        color: AppColors.crispWhite,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardLg,
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: Center(
            child: Text(
              digit,
              style: AppTypography.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: AppTypography.tabularFeatures,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackspaceKey extends StatelessWidget {
  const _BackspaceKey({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 60,
      child: Material(
        color: AppColors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardLg,
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: const Center(
            child: Icon(
              Icons.backspace_outlined,
              size: 22,
              color: AppColors.deepSlateNavy,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_cubit.dart';
import 'package:kaizen_auto/features/auth/presentation/widgets/pin_dots_indicator.dart';
import 'package:kaizen_auto/features/auth/presentation/widgets/pin_flow_copy.dart';
import 'package:kaizen_auto/features/auth/presentation/widgets/pin_keypad.dart';

export 'package:kaizen_auto/features/auth/presentation/widgets/pin_flow_copy.dart'
    show PinFlowMode;

/// Modal bottom sheet handling enable, disable, and change 4-digit PIN flows.
class PinEntrySheet extends StatefulWidget {
  const PinEntrySheet({super.key, required this.mode});

  final PinFlowMode mode;

  static Future<bool> show(
    BuildContext context, {
    required PinFlowMode mode,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: context.read<AuthCubit>(),
        child: PinEntrySheet(mode: mode),
      ),
    );
    return result ?? false;
  }

  @override
  State<PinEntrySheet> createState() => _PinEntrySheetState();
}

class _PinEntrySheetState extends State<PinEntrySheet> {
  String _pin = '';
  String? _currentPin;
  String? _pendingPin;
  String? _error;
  bool _isSubmitting = false;
  int _step = 0;

  void _onDigit(String digit) {
    if (_isSubmitting || _pin.length >= 4) return;
    setState(() {
      _error = null;
      _pin += digit;
    });
    if (_pin.length == 4) _handleComplete(_pin);
  }

  void _onBackspace() {
    if (_isSubmitting || _pin.isEmpty) return;
    setState(() {
      _error = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _handleComplete(String entered) async {
    final authCubit = context.read<AuthCubit>();
    setState(() => _isSubmitting = true);

    switch (widget.mode) {
      case PinFlowMode.enable:
        if (_step == 0) {
          _advanceStep(pending: entered, nextStep: 1);
          return;
        }
        if (entered != _pendingPin) {
          _resetWithError('الرمزان غير متطابقين، حاول مرة أخرى', toStep: 0);
          return;
        }
        final err = await authCubit.enablePin(entered);
        if (!mounted) return;
        err == null ? Navigator.of(context).pop(true) : _resetWithError(err);
      case PinFlowMode.disable:
        final err = await authCubit.disablePin(entered);
        if (!mounted) return;
        err == null ? Navigator.of(context).pop(true) : _resetWithError(err);
      case PinFlowMode.change:
        if (_step == 0) {
          final ok = await authCubit.verifyCurrentPin(entered);
          if (!mounted) return;
          if (!ok) {
            _resetWithError('رمز PIN الحالي غير صحيح', toStep: 0);
            return;
          }
          _advanceStep(current: entered, nextStep: 1);
          return;
        }
        if (_step == 1) {
          _advanceStep(pending: entered, nextStep: 2);
          return;
        }
        if (entered != _pendingPin) {
          _resetWithError('الرمزان غير متطابقين، حاول مرة أخرى', toStep: 1);
          return;
        }
        final err = await authCubit.changePin(
          currentPin: _currentPin ?? '',
          newPin: entered,
        );
        if (!mounted) return;
        err == null ? Navigator.of(context).pop(true) : _resetWithError(err);
    }
  }

  void _advanceStep({String? current, String? pending, required int nextStep}) {
    setState(() {
      if (current != null) _currentPin = current;
      if (pending != null) _pendingPin = pending;
      _pin = '';
      _step = nextStep;
      _isSubmitting = false;
    });
  }

  void _resetWithError(String message, {int? toStep}) {
    setState(() {
      _error = message;
      _pin = '';
      if (toStep != null) {
        _step = toStep;
        _pendingPin = null;
      }
      _isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.gutterXl,
        AppSpacing.gutterMd,
        AppSpacing.gutterXl,
        AppSpacing.section,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.outlineStrong,
              borderRadius: AppRadii.pill,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Text(
            pinFlowTitle(widget.mode, _step),
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            pinFlowSubtitle(widget.mode, _step),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          PinDotsIndicator(filledCount: _pin.length, hasError: _error != null),
          const SizedBox(height: AppSpacing.gutterMd),
          SizedBox(
            height: 20,
            child: _error == null
                ? null
                : Text(
                    _error!,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.crimsonText,
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          PinKeypad(
            enabled: !_isSubmitting,
            onDigitPressed: _onDigit,
            onBackspacePressed: _onBackspace,
          ),
        ],
      ),
    );
  }
}

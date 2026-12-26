import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_cubit.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_state.dart';
import 'package:kaizen_auto/features/auth/presentation/widgets/pin_dots_indicator.dart';
import 'package:kaizen_auto/features/auth/presentation/widgets/pin_keypad.dart';

/// Full-screen Arabic RTL 4-digit PIN lock screen matching `AppTheme`.
class LockPage extends StatefulWidget {
  const LockPage({super.key});

  @override
  State<LockPage> createState() => _LockPageState();
}

class _LockPageState extends State<LockPage> {
  String _pin = '';

  void _onDigit(String digit) {
    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isBusy || _pin.length >= 4) return;
    authCubit.clearError();
    setState(() => _pin += digit);
    if (_pin.length == 4) {
      _submitPin(_pin);
    }
  }

  void _onBackspace() {
    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isBusy || _pin.isEmpty) return;
    authCubit.clearError();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submitPin(String entered) async {
    final ok = await context.read<AuthCubit>().unlock(entered);
    if (!mounted || ok) return;
    setState(() => _pin = '');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final hasError = state.errorMessage != null;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.gutterXl,
                  vertical: AppSpacing.section,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppColors.deepSlateNavy,
                        borderRadius: AppRadii.cardXl,
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        size: 32,
                        color: AppColors.automotiveAmber,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterLg),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        'Kaizen Auto',
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.deepSlateNavy,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      'أدخل رمز الـ PIN للمتابعة',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.section),
                    PinDotsIndicator(
                      filledCount: _pin.length,
                      hasError: hasError,
                    ),
                    const SizedBox(height: AppSpacing.gutterMd),
                    SizedBox(
                      height: 22,
                      child: state.isBusy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : hasError
                          ? Text(
                              state.errorMessage!,
                              textAlign: TextAlign.center,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.crimsonText,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.section),
                    PinKeypad(
                      enabled: !state.isBusy,
                      onDigitPressed: _onDigit,
                      onBackspacePressed: _onBackspace,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/features/auth/domain/entities/auth_exception.dart';
import 'package:kaizen_auto/features/auth/domain/repositories/auth_repository.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_state.dart';

/// App-wide session controller coordinating PIN lock state with `go_router`.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this._repository}) : super(const AuthState());

  final AuthRepository _repository;

  /// Loads persisted PIN configuration before `runApp()` to avoid route flash.
  Future<void> initialize() async {
    try {
      final enabled = await _repository.isPinEnabled();
      emit(
        AuthState(
          isInitialized: true,
          isEnabled: enabled,
          isLocked: enabled,
        ),
      );
    } catch (_) {
      emit(const AuthState(isInitialized: true));
    }
  }

  /// Verifies [pin] and unlocks the active session on match.
  Future<bool> unlock(String pin) async {
    emit(state.copyWith(isBusy: true, errorMessage: null));
    try {
      final ok = await _repository.verifyPin(pin);
      if (ok) {
        emit(state.copyWith(isLocked: false, isBusy: false, errorMessage: null));
        return true;
      }
      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'رمز PIN غير صحيح، حاول مرة أخرى',
        ),
      );
      return false;
    } catch (_) {
      emit(
        state.copyWith(
          isBusy: false,
          errorMessage: 'تعذر التحقق من رمز PIN',
        ),
      );
      return false;
    }
  }

  Future<bool> verifyCurrentPin(String pin) async {
    try {
      return await _repository.verifyPin(pin);
    } catch (_) {
      return false;
    }
  }

  /// Enables PIN lock with [pin]. Returns an error message on failure, else `null`.
  Future<String?> enablePin(String pin) async {
    emit(state.copyWith(isBusy: true, errorMessage: null));
    try {
      await _repository.enablePin(pin);
      emit(
        state.copyWith(
          isEnabled: true,
          isLocked: false,
          isBusy: false,
          errorMessage: null,
        ),
      );
      return null;
    } on AuthException catch (e) {
      emit(state.copyWith(isBusy: false, errorMessage: e.message));
      return e.message;
    } catch (_) {
      const msg = 'تعذر تفعيل رمز PIN';
      emit(state.copyWith(isBusy: false, errorMessage: msg));
      return msg;
    }
  }

  /// Disables PIN lock after verifying [currentPin]. Returns error message or `null`.
  Future<String?> disablePin(String currentPin) async {
    emit(state.copyWith(isBusy: true, errorMessage: null));
    try {
      await _repository.disablePin(currentPin);
      emit(
        state.copyWith(
          isEnabled: false,
          isLocked: false,
          isBusy: false,
          errorMessage: null,
        ),
      );
      return null;
    } on AuthException catch (e) {
      emit(state.copyWith(isBusy: false, errorMessage: e.message));
      return e.message;
    } catch (_) {
      const msg = 'تعذر تعطيل رمز PIN';
      emit(state.copyWith(isBusy: false, errorMessage: msg));
      return msg;
    }
  }

  /// Changes the stored PIN after verifying [currentPin]. Returns error or `null`.
  Future<String?> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    emit(state.copyWith(isBusy: true, errorMessage: null));
    try {
      await _repository.changePin(currentPin: currentPin, newPin: newPin);
      emit(state.copyWith(isBusy: false, errorMessage: null));
      return null;
    } on AuthException catch (e) {
      emit(state.copyWith(isBusy: false, errorMessage: e.message));
      return e.message;
    } catch (_) {
      const msg = 'تعذر تغيير رمز PIN';
      emit(state.copyWith(isBusy: false, errorMessage: msg));
      return msg;
    }
  }

  void lockSession() {
    if (!state.isEnabled || state.isLocked) return;
    emit(state.copyWith(isLocked: true, errorMessage: null));
  }

  void clearError() {
    if (state.errorMessage == null) return;
    emit(state.copyWith(errorMessage: null));
  }
}

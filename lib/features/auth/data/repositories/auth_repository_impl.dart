import 'package:kaizen_auto/features/auth/data/datasources/pin_local_datasource.dart';
import 'package:kaizen_auto/features/auth/domain/entities/auth_exception.dart';
import 'package:kaizen_auto/features/auth/domain/repositories/auth_repository.dart';

/// Implementation of [AuthRepository] backed by [PinLocalDataSource].
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required this._localDataSource});

  final PinLocalDataSource _localDataSource;

  @override
  Future<bool> isPinEnabled() => _localDataSource.isPinEnabled();

  @override
  Future<void> enablePin(String pin) async {
    try {
      await _localDataSource.savePin(pin);
    } on AuthDataException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<void> disablePin(String currentPin) async {
    try {
      await _localDataSource.disablePin(currentPin);
    } on AuthDataException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    try {
      await _localDataSource.changePin(
        currentPin: currentPin,
        newPin: newPin,
      );
    } on AuthDataException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<bool> verifyPin(String pin) => _localDataSource.verifyPin(pin);
}

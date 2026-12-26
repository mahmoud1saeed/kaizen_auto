/// Pure-domain contract for local 4-digit PIN app lock management.
abstract interface class AuthRepository {
  Future<bool> isPinEnabled();

  Future<void> enablePin(String pin);

  Future<void> disablePin(String currentPin);

  Future<void> changePin({
    required String currentPin,
    required String newPin,
  });

  Future<bool> verifyPin(String pin);
}

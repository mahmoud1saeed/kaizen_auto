import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:kaizen_auto/features/auth/data/datasources/secure_storage_client.dart';

/// Local secure-storage data source managing the SHA-256 hashed 4-digit PIN
/// and enabled flag without storing the raw PIN.
class PinLocalDataSource {
  const PinLocalDataSource({required this._storage});

  static const String pinHashKey = 'kaizen_auto_pin_hash';
  static const String pinEnabledKey = 'kaizen_auto_pin_enabled';
  static final RegExp _pinPattern = RegExp(r'^\d{4}$');

  final SecureStorageClient _storage;

  /// Returns `true` only when the enabled flag is `'true'` and a hash exists.
  Future<bool> isPinEnabled() async {
    final enabled = await _storage.read(key: pinEnabledKey);
    if (enabled != 'true') return false;
    final hash = await _storage.read(key: pinHashKey);
    return hash != null && hash.isNotEmpty;
  }

  /// Validates a 4-digit PIN, saves its SHA-256 hash, and enables app lock.
  Future<void> savePin(String pin) async {
    _validatePin(pin);
    await _storage.write(key: pinHashKey, value: hashPin(pin));
    await _storage.write(key: pinEnabledKey, value: 'true');
  }

  /// Returns `true` if [pin] is 4 digits and matches the stored SHA-256 hash.
  Future<bool> verifyPin(String pin) async {
    if (!_pinPattern.hasMatch(pin)) return false;
    final storedHash = await _storage.read(key: pinHashKey);
    if (storedHash == null || storedHash.isEmpty) return false;
    return _constantTimeEquals(hashPin(pin), storedHash);
  }

  /// Verifies [currentPin] before deleting the stored hash and disabling lock.
  Future<void> disablePin(String currentPin) async {
    final isValid = await verifyPin(currentPin);
    if (!isValid) {
      throw const AuthDataException('رمز PIN غير صحيح');
    }
    await _storage.delete(key: pinHashKey);
    await _storage.write(key: pinEnabledKey, value: 'false');
  }

  /// Verifies [currentPin], validates [newPin], and replaces the stored hash.
  Future<void> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    _validatePin(newPin);
    final isValid = await verifyPin(currentPin);
    if (!isValid) {
      throw const AuthDataException('رمز PIN الحالي غير صحيح');
    }
    await _storage.write(key: pinHashKey, value: hashPin(newPin));
    await _storage.write(key: pinEnabledKey, value: 'true');
  }

  /// Computes the lowercase hexadecimal SHA-256 digest of [pin].
  static String hashPin(String pin) =>
      sha256.convert(utf8.encode(pin)).toString();

  void _validatePin(String pin) {
    if (!_pinPattern.hasMatch(pin)) {
      throw const AuthDataException('يجب أن يتكون رمز PIN من 4 أرقام');
    }
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

/// Internal data-layer exception carrying a safe Arabic message.
class AuthDataException implements Exception {
  const AuthDataException(this.message);

  final String message;
}

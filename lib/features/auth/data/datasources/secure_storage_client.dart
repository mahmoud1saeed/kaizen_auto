import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Minimal abstraction over secure key-value storage to enable unit testing.
abstract interface class SecureStorageClient {
  Future<String?> read({required String key});

  Future<void> write({required String key, required String value});

  Future<void> delete({required String key});
}

/// Production implementation backed by [FlutterSecureStorage].
class FlutterSecureStorageClient implements SecureStorageClient {
  const FlutterSecureStorageClient(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}

import 'package:kaizen_auto/features/auth/data/datasources/secure_storage_client.dart';

/// In-memory [SecureStorageClient] double for unit testing without platform channels.
class FakeSecureStorageClient implements SecureStorageClient {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> delete({required String key}) async {
    values.remove(key);
  }
}

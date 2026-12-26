/// Domain exception representing a safe, user-facing authentication error.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

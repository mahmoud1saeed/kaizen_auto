/// Domain-level failure carrying a safe Arabic message for UI display.
class PartyFailure implements Exception {
  const PartyFailure(this.message);

  final String message;

  @override
  String toString() => 'PartyFailure($message)';
}

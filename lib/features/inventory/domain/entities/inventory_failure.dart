/// Domain failure representing user-safe Arabic inventory errors.
class InventoryFailure {
  const InventoryFailure(this.message);

  final String message;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InventoryFailure && other.message == message;
  }

  @override
  int get hashCode => message.hashCode;
}

/// Lightweight discriminated union returned by inventory use cases.
sealed class InventoryResult<T> {
  const InventoryResult();
}

/// Successful operation outcome carrying [value].
final class InventorySuccess<T> extends InventoryResult<T> {
  const InventorySuccess(this.value);

  final T value;
}

/// Failed operation outcome carrying a user-safe [failure].
final class InventoryError<T> extends InventoryResult<T> {
  const InventoryError(this.failure);

  final InventoryFailure failure;
}

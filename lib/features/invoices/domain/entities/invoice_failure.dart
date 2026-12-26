/// Domain failure representing user-safe Arabic invoicing errors.
class InvoiceFailure {
  const InvoiceFailure(this.message);

  final String message;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InvoiceFailure && other.message == message;
  }

  @override
  int get hashCode => message.hashCode;
}

/// Discriminated union returned by invoice use cases.
sealed class InvoiceResult<T> {
  const InvoiceResult();
}

/// Successful operation outcome carrying [value].
final class InvoiceSuccess<T> extends InvoiceResult<T> {
  const InvoiceSuccess(this.value);

  final T value;
}

/// Failed operation outcome carrying a user-safe [failure].
final class InvoiceError<T> extends InvoiceResult<T> {
  const InvoiceError(this.failure);

  final InvoiceFailure failure;
}

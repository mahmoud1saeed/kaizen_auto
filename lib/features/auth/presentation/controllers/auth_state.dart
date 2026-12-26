/// Immutable state representing the app's local PIN lock status.
class AuthState {
  const AuthState({
    this.isInitialized = false,
    this.isEnabled = false,
    this.isLocked = false,
    this.isBusy = false,
    this.errorMessage,
  });

  final bool isInitialized;
  final bool isEnabled;
  final bool isLocked;
  final bool isBusy;
  final String? errorMessage;

  static const Object _noChange = Object();

  AuthState copyWith({
    bool? isInitialized,
    bool? isEnabled,
    bool? isLocked,
    bool? isBusy,
    Object? errorMessage = _noChange,
  }) {
    return AuthState(
      isInitialized: isInitialized ?? this.isInitialized,
      isEnabled: isEnabled ?? this.isEnabled,
      isLocked: isLocked ?? this.isLocked,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: identical(errorMessage, _noChange)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          other.isInitialized == isInitialized &&
          other.isEnabled == isEnabled &&
          other.isLocked == isLocked &&
          other.isBusy == isBusy &&
          other.errorMessage == errorMessage;

  @override
  int get hashCode =>
      Object.hash(isInitialized, isEnabled, isLocked, isBusy, errorMessage);
}

import '../../../domain/entities/invoice_entity.dart';

enum InvoiceDetailsStatus { initial, loading, loaded, notFound, error }

/// Immutable state for [InvoiceDetailsCubit].
class InvoiceDetailsState {
  const InvoiceDetailsState({
    this.status = InvoiceDetailsStatus.initial,
    this.details,
    this.isVoiding = false,
    this.errorMessage,
  });

  final InvoiceDetailsStatus status;
  final InvoiceDetailsEntity? details;
  final bool isVoiding;
  final String? errorMessage;

  InvoiceDetailsState copyWith({
    InvoiceDetailsStatus? status,
    InvoiceDetailsEntity? details,
    bool? isVoiding,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) => InvoiceDetailsState(
    status: status ?? this.status,
    details: details ?? this.details,
    isVoiding: isVoiding ?? this.isVoiding,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
  );
}

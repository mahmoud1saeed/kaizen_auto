import '../../../domain/entities/invoice_entity.dart';
import '../../../domain/entities/invoice_enums.dart';

enum InvoicesListStatus { initial, loading, loaded, error }

/// Filter for invoice direction on the Invoices list screen.
enum InvoiceTypeFilter { all, sale, purchase }

/// Immutable state for [InvoicesListCubit].
class InvoicesListState {
  const InvoicesListState({
    this.status = InvoicesListStatus.initial,
    this.invoices = const [],
    this.typeFilter = InvoiceTypeFilter.all,
    this.paymentStatusFilter,
    this.searchQuery = '',
    this.errorMessage,
  });

  final InvoicesListStatus status;
  final List<InvoiceEntity> invoices;
  final InvoiceTypeFilter typeFilter;
  final InvoicePaymentStatus? paymentStatusFilter;
  final String searchQuery;
  final String? errorMessage;

  bool get hasActiveFilters =>
      typeFilter != InvoiceTypeFilter.all ||
      paymentStatusFilter != null ||
      searchQuery.trim().isNotEmpty;

  List<InvoiceEntity> get filteredInvoices {
    final query = searchQuery.trim().toLowerCase();
    return invoices
        .where((invoice) {
          if (typeFilter == InvoiceTypeFilter.sale &&
              invoice.type != InvoiceDirection.sale) {
            return false;
          }
          if (typeFilter == InvoiceTypeFilter.purchase &&
              invoice.type != InvoiceDirection.purchase) {
            return false;
          }
          if (paymentStatusFilter != null &&
              invoice.paymentStatus != paymentStatusFilter) {
            return false;
          }
          if (query.isNotEmpty) {
            final matchesNumber = invoice.invoiceNumber.toLowerCase().contains(
              query,
            );
            final matchesParty = invoice.displayPartyName
                .toLowerCase()
                .contains(query);
            if (!matchesNumber && !matchesParty) return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  /// Active (non-voided) filtered invoices used for summary banner metrics.
  List<InvoiceEntity> get _activeFilteredInvoices =>
      filteredInvoices.where((i) => !i.isVoided).toList(growable: false);

  int get activeFilteredCount => _activeFilteredInvoices.length;

  double get activeFilteredTotal =>
      _activeFilteredInvoices.fold(0, (sum, i) => sum + i.total);

  double get activeFilteredRemaining =>
      _activeFilteredInvoices.fold(0, (sum, i) => sum + i.remainingAmount);

  InvoicesListState copyWith({
    InvoicesListStatus? status,
    List<InvoiceEntity>? invoices,
    InvoiceTypeFilter? typeFilter,
    InvoicePaymentStatus? paymentStatusFilter,
    bool clearPaymentStatusFilter = false,
    String? searchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) => InvoicesListState(
    status: status ?? this.status,
    invoices: invoices ?? this.invoices,
    typeFilter: typeFilter ?? this.typeFilter,
    paymentStatusFilter: clearPaymentStatusFilter
        ? null
        : (paymentStatusFilter ?? this.paymentStatusFilter),
    searchQuery: searchQuery ?? this.searchQuery,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
  );
}

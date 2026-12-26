/// Pure-domain payment status enum for dashboard recent invoice rows.
enum DashboardPaymentStatus { paid, partial, credit }

/// Pure-domain invoice direction enum for dashboard recent invoice rows.
enum DashboardInvoiceType { sale, purchase }

/// Pure-domain low-stock alert item shown on the dashboard.
class LowStockAlertItem {
  const LowStockAlertItem({
    required this.productId,
    required this.productName,
    required this.categoryName,
    required this.quantity,
    required this.minStock,
  });

  final int productId;
  final String productName;
  final String categoryName;
  final double quantity;
  final double minStock;
}

/// Pure-domain recent invoice summary shown on the dashboard.
class RecentInvoiceItem {
  const RecentInvoiceItem({
    required this.id,
    required this.invoiceNumber,
    required this.type,
    required this.partyName,
    required this.total,
    required this.paymentStatus,
    required this.createdAt,
  });

  final int id;
  final String invoiceNumber;
  final DashboardInvoiceType type;
  final String? partyName;
  final double total;
  final DashboardPaymentStatus paymentStatus;
  final DateTime createdAt;

  String get displayPartyName {
    final trimmed = partyName?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return type == DashboardInvoiceType.sale ? 'عميل نقدي' : 'مورد نقدي';
  }
}

/// Aggregated KPI and preview snapshot rendered on the Home dashboard.
class DashboardSummary {
  const DashboardSummary({
    required this.todaySalesTotal,
    required this.lowStockCount,
    required this.totalReceivables,
    required this.totalPayables,
    required this.lowStockAlerts,
    required this.recentInvoices,
  });

  final double todaySalesTotal;
  final int lowStockCount;
  final double totalReceivables;
  final double totalPayables;
  final List<LowStockAlertItem> lowStockAlerts;
  final List<RecentInvoiceItem> recentInvoices;
}

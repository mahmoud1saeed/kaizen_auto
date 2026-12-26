import 'package:kaizen_auto/core/database/app_database.dart';

/// Local Drift read model for low-stock alerts paired with category name.
class LowStockAlertRow {
  const LowStockAlertRow({required this.product, required this.categoryName});

  final Product product;
  final String categoryName;
}

/// Local Drift read model for recent non-voided invoices paired with party name.
class RecentInvoiceRow {
  const RecentInvoiceRow({required this.invoice, required this.partyName});

  final Invoice invoice;
  final String? partyName;
}

/// Raw snapshot emitted by dashboard Drift queries.
class DashboardSummaryRow {
  const DashboardSummaryRow({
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
  final List<LowStockAlertRow> lowStockAlerts;
  final List<RecentInvoiceRow> recentInvoices;
}

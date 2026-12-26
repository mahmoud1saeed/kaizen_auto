import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/dashboard/data/datasources/dashboard_local_datasource.dart';
import 'package:kaizen_auto/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:kaizen_auto/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Maps reactive Drift rows from [DashboardLocalDataSource] into domain entities.
class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl({required this._localDataSource});

  final DashboardLocalDataSource _localDataSource;

  @override
  Stream<DashboardSummary> watchSummary() =>
      _localDataSource.watchSummary().map(
        (row) => DashboardSummary(
          todaySalesTotal: row.todaySalesTotal,
          lowStockCount: row.lowStockCount,
          totalReceivables: row.totalReceivables,
          totalPayables: row.totalPayables,
          lowStockAlerts: row.lowStockAlerts
              .map(
                (alert) => LowStockAlertItem(
                  productId: alert.product.id,
                  productName: alert.product.name,
                  categoryName: alert.categoryName,
                  quantity: alert.product.quantity,
                  minStock: alert.product.minStock ?? 0,
                ),
              )
              .toList(growable: false),
          recentInvoices: row.recentInvoices
              .map(
                (item) => RecentInvoiceItem(
                  id: item.invoice.id,
                  invoiceNumber: item.invoice.invoiceNumber,
                  type: _mapType(item.invoice.type),
                  partyName: item.partyName,
                  total: item.invoice.total,
                  paymentStatus: _mapPaymentStatus(item.invoice.paymentStatus),
                  createdAt: item.invoice.createdAt,
                ),
              )
              .toList(growable: false),
        ),
      );

  DashboardInvoiceType _mapType(InvoiceType type) => switch (type) {
    InvoiceType.sale => DashboardInvoiceType.sale,
    InvoiceType.purchase => DashboardInvoiceType.purchase,
  };

  DashboardPaymentStatus _mapPaymentStatus(PaymentStatus status) =>
      switch (status) {
        PaymentStatus.paid => DashboardPaymentStatus.paid,
        PaymentStatus.partial => DashboardPaymentStatus.partial,
        PaymentStatus.credit => DashboardPaymentStatus.credit,
      };
}

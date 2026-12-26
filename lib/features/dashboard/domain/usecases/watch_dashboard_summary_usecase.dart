import 'package:kaizen_auto/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:kaizen_auto/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Streams reactive dashboard KPI metrics, low-stock alerts, and recent invoices.
class WatchDashboardSummaryUseCase {
  const WatchDashboardSummaryUseCase({required this._repository});

  final DashboardRepository _repository;

  Stream<DashboardSummary> call() => _repository.watchSummary();
}

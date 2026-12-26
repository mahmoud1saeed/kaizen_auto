import 'package:kaizen_auto/features/dashboard/domain/entities/dashboard_summary.dart';

/// Abstraction for streaming live dashboard KPIs and previews.
abstract interface class DashboardRepository {
  Stream<DashboardSummary> watchSummary();
}

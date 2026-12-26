import 'package:kaizen_auto/features/dashboard/domain/entities/dashboard_summary.dart';

enum DashboardStatus { initial, loading, loaded, error }

/// Immutable state for [DashboardCubit].
class DashboardState {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.summary,
    this.errorMessage,
  });

  final DashboardStatus status;
  final DashboardSummary? summary;
  final String? errorMessage;

  DashboardState copyWith({
    DashboardStatus? status,
    DashboardSummary? summary,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) => DashboardState(
    status: status ?? this.status,
    summary: summary ?? this.summary,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
  );
}

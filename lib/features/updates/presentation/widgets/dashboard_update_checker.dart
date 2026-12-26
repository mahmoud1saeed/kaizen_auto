import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/di/service_locator.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_cubit.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_state.dart';
import 'package:kaizen_auto/features/updates/presentation/widgets/update_dialog.dart';

/// Runs a silent, non-blocking update check once per app launch after the
/// dashboard renders, presenting [UpdateDialog] only when a newer APK exists.
class DashboardUpdateChecker extends StatefulWidget {
  const DashboardUpdateChecker({super.key, required this.child});

  final Widget child;

  @override
  State<DashboardUpdateChecker> createState() => _DashboardUpdateCheckerState();
}

class _DashboardUpdateCheckerState extends State<DashboardUpdateChecker> {
  late final UpdateCubit _cubit = sl<UpdateCubit>();
  bool _dialogOpen = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runSilentCheck());
  }

  @override
  void dispose() {
    _disposed = true;
    if (!_dialogOpen) {
      _cubit.close();
    }
    super.dispose();
  }

  Future<void> _runSilentCheck() async {
    await _cubit.checkForUpdates(silent: true);
    if (!mounted || _cubit.state.status != UpdateStatus.available) return;

    _dialogOpen = true;
    await UpdateDialog.show(context, cubit: _cubit);
    _dialogOpen = false;
    if (_disposed) {
      await _cubit.close();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

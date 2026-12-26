import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_cubit.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_state.dart';

/// Bridges [AuthCubit] state emissions to `go_router`'s `refreshListenable`.
class AuthRouterRefresh extends ChangeNotifier {
  AuthRouterRefresh(AuthCubit authCubit) {
    _subscription = authCubit.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Computes the centralized PIN-lock redirect without creating redirect loops.
String? resolveAuthRedirect(AuthState state, String location) {
  final isOnLock = location == AppRoutes.lockPath;
  final shouldLock = state.isEnabled && state.isLocked;

  if (shouldLock && !isOnLock) return AppRoutes.lockPath;
  if (!shouldLock && isOnLock) return AppRoutes.homePath;
  return null;
}

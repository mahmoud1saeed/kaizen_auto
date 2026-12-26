import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/inventory/presentation/controllers/categories/categories_cubit.dart';
import '../../features/inventory/presentation/controllers/inventory/inventory_cubit.dart';
import '../../features/inventory/presentation/pages/categories_page.dart';
import '../../features/inventory/presentation/pages/inventory_page.dart';
import '../di/service_locator.dart';
import 'app_routes.dart';
import 'app_shell_scaffold.dart';
import 'placeholder_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Application `GoRouter` with a 4-tab persistent bottom navigation shell
/// and top-level `/settings` route.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.homePath,
  errorBuilder: (context, state) => RouteNotFoundScreen(error: state.error),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShellScaffold(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.homePath,
              name: AppRoutes.homeName,
              builder: (context, state) => const PlaceholderScreen(
                title: 'الرئيسية',
                subtitle: 'ملخص الأداء، تنبيهات النواقص، وآخر الفواتير',
                icon: Icons.home_outlined,
                showSettingsAction: true,
                isBrandHeader: true,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.inventoryPath,
              name: AppRoutes.inventoryName,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<InventoryCubit>()..startWatching(),
                child: const InventoryPage(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.invoicesPath,
              name: AppRoutes.invoicesName,
              builder: (context, state) => const PlaceholderScreen(
                title: 'الفواتير',
                subtitle: 'فواتير البيع والشراء وحالات السداد',
                icon: Icons.receipt_long_outlined,
                showSettingsAction: true,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.accountsPath,
              name: AppRoutes.accountsName,
              builder: (context, state) => const PlaceholderScreen(
                title: 'الحسابات',
                subtitle: 'أرصدة العملاء والموردين وسجل الدفعات',
                icon: Icons.account_balance_wallet_outlined,
                showSettingsAction: true,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: AppRoutes.inventoryCategoriesPath,
      name: AppRoutes.inventoryCategoriesName,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<CategoriesCubit>()..startWatching(),
        child: const CategoriesPage(),
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: AppRoutes.settingsPath,
      name: AppRoutes.settingsName,
      builder: (context, state) => const PlaceholderScreen(
        title: 'الإعدادات',
        subtitle: 'إعدادات المتجر، النسخ الاحتياطي، والتصنيفات',
        icon: Icons.settings_outlined,
      ),
    ),
  ],
);

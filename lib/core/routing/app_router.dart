import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/features/dashboard/presentation/controllers/dashboard_cubit.dart';
import 'package:kaizen_auto/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:kaizen_auto/features/settings/presentation/controllers/settings_cubit.dart';
import 'package:kaizen_auto/features/settings/presentation/pages/settings_page.dart';

import '../../features/inventory/presentation/controllers/categories/categories_cubit.dart';
import '../../features/inventory/presentation/controllers/inventory/inventory_cubit.dart';
import '../../features/inventory/presentation/pages/categories_page.dart';
import '../../features/inventory/presentation/pages/inventory_page.dart';
import '../../features/invoices/domain/entities/invoice_enums.dart';
import '../../features/invoices/presentation/controllers/create_invoice/create_invoice_cubit.dart';
import '../../features/invoices/presentation/controllers/invoice_details/invoice_details_cubit.dart';
import '../../features/invoices/presentation/controllers/invoices_list/invoices_list_cubit.dart';
import '../../features/invoices/presentation/pages/create_invoice_page.dart';
import '../../features/invoices/presentation/pages/invoice_details_page.dart';
import '../../features/invoices/presentation/pages/invoices_page.dart';
import '../../features/parties/presentation/controllers/parties_list/parties_list_cubit.dart';
import '../../features/parties/presentation/controllers/party_details/party_details_cubit.dart';
import '../../features/parties/presentation/pages/parties_page.dart';
import '../../features/parties/presentation/pages/party_details_page.dart';
import '../di/service_locator.dart';
import '../widgets/date_range_filter_bar.dart';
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
              builder: (context, state) => BlocProvider(
                create: (_) => sl<DashboardCubit>()..startWatching(),
                child: const DashboardPage(),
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
              builder: (context, state) => BlocProvider(
                create: (_) => sl<InvoicesListCubit>()..startWatching(),
                child: const InvoicesPage(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.accountsPath,
              name: AppRoutes.accountsName,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<PartiesListCubit>()..startWatching(),
                child: const PartiesPage(),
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
      path: AppRoutes.invoiceCreatePath,
      name: AppRoutes.invoiceCreateName,
      builder: (context, state) {
        final rawType = state.uri.queryParameters['type'];
        final initialType = rawType == InvoiceDirection.purchase.name
            ? InvoiceDirection.purchase
            : InvoiceDirection.sale;
        return BlocProvider(
          create: (_) =>
              sl<CreateInvoiceCubit>()..startWatching(initialType: initialType),
          child: const CreateInvoicePage(),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: AppRoutes.invoiceDetailsPath,
      name: AppRoutes.invoiceDetailsName,
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        if (id == null || id <= 0) {
          return RouteNotFoundScreen(error: state.error);
        }
        return BlocProvider(
          create: (_) => sl<InvoiceDetailsCubit>(param1: id)..startWatching(),
          child: const InvoiceDetailsPage(),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: AppRoutes.partyDetailsPath,
      name: AppRoutes.partyDetailsName,
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        if (id == null || id <= 0) {
          return RouteNotFoundScreen(error: state.error);
        }
        final initialFilter = _parseDateRangeFilter(state.uri.queryParameters);
        return BlocProvider(
          create: (_) =>
              sl<PartyDetailsCubit>(param1: id, param2: initialFilter)
                ..startWatching(),
          child: const PartyDetailsPage(),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: AppRoutes.settingsPath,
      name: AppRoutes.settingsName,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<SettingsCubit>()..loadSettings(),
        child: const SettingsPage(),
      ),
    ),
  ],
);

DateRangeFilter _parseDateRangeFilter(Map<String, String> query) {
  final presetName = query['preset'];
  if (presetName == null || presetName == DateRangePreset.all.name) {
    return DateRangeFilter.all;
  }
  if (presetName == DateRangePreset.week.name) {
    return DateRangeFilter.thisWeek();
  }
  if (presetName == DateRangePreset.month.name) {
    return DateRangeFilter.thisMonth();
  }
  if (presetName == DateRangePreset.custom.name) {
    final start = DateTime.tryParse(query['start'] ?? '');
    final end = DateTime.tryParse(query['end'] ?? '');
    if (start != null && end != null && !end.isBefore(start)) {
      return DateRangeFilter.custom(DateTimeRange(start: start, end: end));
    }
  }
  return DateRangeFilter.all;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/routing/auth_router_refresh.dart';
import 'package:kaizen_auto/core/routing/route_query_helpers.dart';
import 'package:kaizen_auto/core/widgets/date_range_filter_bar.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_state.dart';

void main() {
  group('parseDateRangeFilter', () {
    test('returns all when preset is missing or set to all', () {
      expect(parseDateRangeFilter(const {}), DateRangeFilter.all);
      expect(
        parseDateRangeFilter(const {'preset': 'all'}),
        DateRangeFilter.all,
      );
    });

    test('parses week preset into last 7 days inclusive', () {
      final result = parseDateRangeFilter(const {'preset': 'week'});

      expect(result.preset, DateRangePreset.week);
      expect(result.startDate, isNotNull);
      expect(result.endDate, isNotNull);
      final daySpan = DateTime(
        result.endDate!.year,
        result.endDate!.month,
        result.endDate!.day,
      ).difference(result.startDate!).inDays;
      expect(daySpan, 6);
    });

    test('parses month preset spanning full current month', () {
      final now = DateTime.now();
      final result = parseDateRangeFilter(const {'preset': 'month'});
      final expectedEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);

      expect(result.preset, DateRangePreset.month);
      expect(result.startDate, DateTime(now.year, now.month, 1));
      expect(result.endDate, expectedEnd);
    });

    test('parses valid custom date range including single-day range', () {
      final range = parseDateRangeFilter(const {
        'preset': 'custom',
        'start': '2026-05-01',
        'end': '2026-05-10',
      });
      final singleDay = parseDateRangeFilter(const {
        'preset': 'custom',
        'start': '2026-05-05',
        'end': '2026-05-05',
      });

      expect(range.preset, DateRangePreset.custom);
      expect(range.startDate, DateTime(2026, 5, 1));
      expect(range.endDate, DateTime(2026, 5, 10, 23, 59, 59, 999));
      expect(singleDay.preset, DateRangePreset.custom);
      expect(singleDay.startDate, DateTime(2026, 5, 5));
      expect(singleDay.endDate, DateTime(2026, 5, 5, 23, 59, 59, 999));
    });

    test('falls back to all for invalid, reversed, or incomplete params', () {
      const invalidCases = <Map<String, String>>[
        {'preset': 'unknown'},
        {'preset': 'custom'},
        {'preset': 'custom', 'start': '2026-05-01'},
        {'preset': 'custom', 'end': '2026-05-10'},
        {'preset': 'custom', 'start': 'not-a-date', 'end': '2026-05-10'},
        {'preset': 'custom', 'start': '2026-05-10', 'end': '2026-05-01'},
      ];

      for (final query in invalidCases) {
        expect(parseDateRangeFilter(query), DateRangeFilter.all);
      }
    });
  });

  group('resolveAuthRedirect', () {
    const routes = <String>[
      AppRoutes.homePath,
      AppRoutes.inventoryPath,
      AppRoutes.invoicesPath,
      AppRoutes.accountsPath,
      AppRoutes.settingsPath,
      AppRoutes.lockPath,
    ];

    test(
      'handles all init/enabled/locked/route combinations with zero loops',
      () {
        for (final isInitialized in const [false, true]) {
          for (final isEnabled in const [false, true]) {
            for (final isLocked in const [false, true]) {
              final state = AuthState(
                isInitialized: isInitialized,
                isEnabled: isEnabled,
                isLocked: isLocked,
              );
              final shouldLock = isEnabled && isLocked;

              for (final route in routes) {
                final redirect = resolveAuthRedirect(state, route);
                final isOnLock = route == AppRoutes.lockPath;

                if (shouldLock && !isOnLock) {
                  expect(redirect, AppRoutes.lockPath);
                } else if (!shouldLock && isOnLock) {
                  expect(redirect, AppRoutes.homePath);
                } else {
                  expect(redirect, isNull);
                }

                if (redirect != null) {
                  expect(resolveAuthRedirect(state, redirect), isNull);
                }
              }
            }
          }
        }
      },
    );
  });
}

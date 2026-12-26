import 'dart:async';

import 'package:drift/drift.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/dashboard/data/models/dashboard_rows.dart';

export 'package:kaizen_auto/features/dashboard/data/models/dashboard_rows.dart';

/// Reactive Drift SQL queries backing the Home dashboard.
class DashboardLocalDataSource {
  const DashboardLocalDataSource({required this._database});

  final AppDatabase _database;

  Stream<double> watchTodaySalesTotal() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfTomorrow = startOfDay.add(const Duration(days: 1));
    final totalExpr = _database.invoices.total.sum();

    final query = _database.selectOnly(_database.invoices)
      ..addColumns([totalExpr])
      ..where(
        _database.invoices.type.equalsValue(InvoiceType.sale) &
            _database.invoices.isVoided.equals(false) &
            _database.invoices.createdAt.isBiggerOrEqualValue(startOfDay) &
            _database.invoices.createdAt.isSmallerThanValue(startOfTomorrow),
      );

    return query.map((row) => row.read(totalExpr) ?? 0.0).watchSingle();
  }

  Stream<int> watchLowStockCount() {
    final countExpr = _database.products.id.count();
    final query = _database.selectOnly(_database.products)
      ..addColumns([countExpr])
      ..where(_lowStockExpr(_database.products));

    return query.map((row) => row.read(countExpr) ?? 0).watchSingle();
  }

  Stream<double> watchRemainingSumByType(InvoiceType type) {
    final sumExpr = _database.invoices.remainingAmount.sum();
    final query = _database.selectOnly(_database.invoices)
      ..addColumns([sumExpr])
      ..where(
        _database.invoices.type.equalsValue(type) &
            _database.invoices.isVoided.equals(false) &
            _database.invoices.remainingAmount.isBiggerThanValue(0),
      );

    return query.map((row) => row.read(sumExpr) ?? 0.0).watchSingle();
  }

  Stream<List<LowStockAlertRow>> watchLowStockAlerts({int limit = 3}) {
    final query =
        _database.select(_database.products).join([
            innerJoin(
              _database.categories,
              _database.categories.id.equalsExp(_database.products.categoryId),
            ),
          ])
          ..where(_lowStockExpr(_database.products))
          ..orderBy([OrderingTerm.asc(_database.products.quantity)])
          ..limit(limit);

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => LowStockAlertRow(
              product: row.readTable(_database.products),
              categoryName: row.readTable(_database.categories).name,
            ),
          )
          .toList(growable: false),
    );
  }

  Stream<List<RecentInvoiceRow>> watchRecentNonVoidedInvoices({int limit = 5}) {
    final query =
        _database.select(_database.invoices).join([
            leftOuterJoin(
              _database.parties,
              _database.parties.id.equalsExp(_database.invoices.partyId),
            ),
          ])
          ..where(_database.invoices.isVoided.equals(false))
          ..orderBy([
            OrderingTerm.desc(_database.invoices.createdAt),
            OrderingTerm.desc(_database.invoices.id),
          ])
          ..limit(limit);

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => RecentInvoiceRow(
              invoice: row.readTable(_database.invoices),
              partyName: row.readTableOrNull(_database.parties)?.name,
            ),
          )
          .toList(growable: false),
    );
  }

  Stream<DashboardSummaryRow> watchSummary() {
    final controller = StreamController<DashboardSummaryRow>();
    final subs = <StreamSubscription<Object?>>[];
    double? todaySales;
    int? lowStockCount;
    double? receivables;
    double? payables;
    List<LowStockAlertRow>? alerts;
    List<RecentInvoiceRow>? recentInvoices;

    void emitIfReady() {
      if (controller.isClosed ||
          todaySales == null ||
          lowStockCount == null ||
          receivables == null ||
          payables == null ||
          alerts == null ||
          recentInvoices == null) {
        return;
      }
      controller.add(
        DashboardSummaryRow(
          todaySalesTotal: todaySales!,
          lowStockCount: lowStockCount!,
          totalReceivables: receivables!,
          totalPayables: payables!,
          lowStockAlerts: alerts!,
          recentInvoices: recentInvoices!,
        ),
      );
    }

    void onErr(Object e, StackTrace st) {
      if (!controller.isClosed) controller.addError(e, st);
    }

    subs
      ..add(
        watchTodaySalesTotal().listen((v) {
          todaySales = v;
          emitIfReady();
        }, onError: onErr),
      )
      ..add(
        watchLowStockCount().listen((v) {
          lowStockCount = v;
          emitIfReady();
        }, onError: onErr),
      )
      ..add(
        watchRemainingSumByType(InvoiceType.sale).listen((v) {
          receivables = v;
          emitIfReady();
        }, onError: onErr),
      )
      ..add(
        watchRemainingSumByType(InvoiceType.purchase).listen((v) {
          payables = v;
          emitIfReady();
        }, onError: onErr),
      )
      ..add(
        watchLowStockAlerts().listen((v) {
          alerts = v;
          emitIfReady();
        }, onError: onErr),
      )
      ..add(
        watchRecentNonVoidedInvoices().listen((v) {
          recentInvoices = v;
          emitIfReady();
        }, onError: onErr),
      );

    controller.onCancel = () async {
      for (final sub in subs) {
        await sub.cancel();
      }
    };
    return controller.stream;
  }

  Expression<bool> _lowStockExpr($ProductsTable p) =>
      p.isArchived.equals(false) &
      p.minStock.isNotNull() &
      p.quantity.isSmallerOrEqual(p.minStock);
}

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/dashboard/data/datasources/dashboard_local_datasource.dart';

void main() {
  late AppDatabase db;
  late DashboardLocalDataSource dataSource;
  late int oilsId;
  late int filtersId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = DashboardLocalDataSource(database: db);
    final categories = await db.categoriesDao.getAll();
    oilsId = categories.firstWhere((c) => c.name == 'زيوت').id;
    filtersId = categories.firstWhere((c) => c.name == 'فلاتر').id;
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> insertInvoice({
    required String number,
    required InvoiceType type,
    required double total,
    required double remaining,
    required DateTime createdAt,
    int? partyId,
    bool isVoided = false,
  }) => db
      .into(db.invoices)
      .insert(
        InvoicesCompanion.insert(
          invoiceNumber: number,
          type: type,
          partyId: Value(partyId),
          subtotal: total,
          total: total,
          paidAmount: Value(total - remaining),
          remainingAmount: remaining,
          paymentStatus: remaining == 0
              ? PaymentStatus.paid
              : (remaining < total
                    ? PaymentStatus.partial
                    : PaymentStatus.credit),
          isVoided: Value(isVoided),
          createdAt: Value(createdAt),
        ),
      );

  test(
    'today sales excludes purchases, voided, and previous-day invoices',
    () async {
      final now = DateTime.now();
      final todayNoon = DateTime(now.year, now.month, now.day, 12);
      final yesterday = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(const Duration(hours: 2));

      await insertInvoice(
        number: 'S-1',
        type: InvoiceType.sale,
        total: 500,
        remaining: 0,
        createdAt: todayNoon,
      );
      await insertInvoice(
        number: 'S-2',
        type: InvoiceType.sale,
        total: 300,
        remaining: 100,
        createdAt: todayNoon,
      );
      await insertInvoice(
        number: 'S-VOID',
        type: InvoiceType.sale,
        total: 999,
        remaining: 999,
        createdAt: todayNoon,
        isVoided: true,
      );
      await insertInvoice(
        number: 'P-1',
        type: InvoiceType.purchase,
        total: 400,
        remaining: 0,
        createdAt: todayNoon,
      );
      await insertInvoice(
        number: 'S-OLD',
        type: InvoiceType.sale,
        total: 250,
        remaining: 0,
        createdAt: yesterday,
      );

      expect(await dataSource.watchTodaySalesTotal().first, 800.0);
    },
  );

  test(
    'low stock count and alerts exclude archived and null minStock',
    () async {
      await db.productsDao.insertProduct(
        ProductsCompanion.insert(
          categoryId: oilsId,
          name: 'زيت ناقص',
          quantity: const Value(1),
          minStock: const Value(5),
        ),
      );
      await db.productsDao.insertProduct(
        ProductsCompanion.insert(
          categoryId: filtersId,
          name: 'فلتر عند الحد',
          quantity: const Value(3),
          minStock: const Value(3),
        ),
      );
      await db.productsDao.insertProduct(
        ProductsCompanion.insert(
          categoryId: oilsId,
          name: 'زيت متوفر',
          quantity: const Value(8),
          minStock: const Value(3),
        ),
      );
      await db.productsDao.insertProduct(
        ProductsCompanion.insert(
          categoryId: filtersId,
          name: 'فلتر بدون حد',
          quantity: const Value(0),
        ),
      );
      await db.productsDao.insertProduct(
        ProductsCompanion.insert(
          categoryId: oilsId,
          name: 'زيت مؤرشف',
          quantity: const Value(0),
          minStock: const Value(5),
          isArchived: const Value(true),
        ),
      );

      expect(await dataSource.watchLowStockCount().first, 2);
      final alerts = await dataSource.watchLowStockAlerts().first;
      expect(alerts.map((a) => a.product.name).toList(), [
        'زيت ناقص',
        'فلتر عند الحد',
      ]);
      expect(alerts.map((a) => a.categoryName).toList(), ['زيوت', 'فلاتر']);
    },
  );

  test(
    'receivables, payables, and recent invoices respect voided and order',
    () async {
      final customerId = await db
          .into(db.parties)
          .insert(
            PartiesCompanion.insert(name: 'أحمد علي', type: PartyType.customer),
          );
      final supplierId = await db
          .into(db.parties)
          .insert(
            PartiesCompanion.insert(
              name: 'شركة النيل',
              type: PartyType.supplier,
            ),
          );
      final t1 = DateTime(2026, 12, 20, 9);
      final t2 = DateTime(2026, 12, 21, 10);
      final t3 = DateTime(2026, 12, 22, 11);

      await insertInvoice(
        number: 'S-OLD',
        type: InvoiceType.sale,
        total: 500,
        remaining: 200,
        createdAt: t1,
        partyId: customerId,
      );
      await insertInvoice(
        number: 'P-PART',
        type: InvoiceType.purchase,
        total: 1000,
        remaining: 600,
        createdAt: t2,
        partyId: supplierId,
      );
      await insertInvoice(
        number: 'S-VOID',
        type: InvoiceType.sale,
        total: 700,
        remaining: 700,
        createdAt: t3,
        isVoided: true,
      );
      await insertInvoice(
        number: 'S-NEW',
        type: InvoiceType.sale,
        total: 300,
        remaining: 150,
        createdAt: t3,
      );

      expect(
        await dataSource.watchRemainingSumByType(InvoiceType.sale).first,
        350.0,
      );
      expect(
        await dataSource.watchRemainingSumByType(InvoiceType.purchase).first,
        600.0,
      );

      final recent = await dataSource.watchRecentNonVoidedInvoices().first;
      expect(recent.map((r) => r.invoice.invoiceNumber).toList(), [
        'S-NEW',
        'P-PART',
        'S-OLD',
      ]);
      expect(recent.map((r) => r.partyName).toList(), [
        null,
        'شركة النيل',
        'أحمد علي',
      ]);

      final summary = await dataSource.watchSummary().first;
      expect(summary.totalReceivables, 350.0);
      expect(summary.totalPayables, 600.0);
      expect(summary.recentInvoices.length, 3);
    },
  );
}

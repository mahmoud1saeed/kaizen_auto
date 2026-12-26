import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/inventory/data/datasources/inventory_local_datasource.dart';
import 'package:kaizen_auto/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/inventory_failure.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_delete_outcome.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/adjust_stock_usecase.dart';

void main() {
  late AppDatabase db;
  late InventoryLocalDataSource dataSource;
  late InventoryRepositoryImpl repository;
  late AdjustStockUseCase adjustStockUseCase;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = InventoryLocalDataSource(
      database: db,
      categoriesDao: db.categoriesDao,
      productsDao: db.productsDao,
      stockMovementsDao: db.stockMovementsDao,
    );
    repository = InventoryRepositoryImpl(localDataSource: dataSource);
    adjustStockUseCase = AdjustStockUseCase(repository: repository);
  });

  tearDown(() async => db.close());

  Future<int> firstCategoryId() async =>
      (await db.categoriesDao.getAll()).first.id;

  Future<void> linkInvoiceItem(int productId, String name) async {
    final invoiceId = await db
        .into(db.invoices)
        .insert(
          InvoicesCompanion.insert(
            invoiceNumber: 'INV-$productId',
            type: InvoiceType.sale,
            subtotal: 100,
            total: 100,
            remainingAmount: 0,
            paymentStatus: PaymentStatus.paid,
          ),
        );
    await db
        .into(db.invoiceItems)
        .insert(
          InvoiceItemsCompanion.insert(
            invoiceId: invoiceId,
            productId: productId,
            productNameSnapshot: name,
            quantity: 1,
            unitPrice: 100,
            lineTotal: 100,
          ),
        );
  }

  group('Categories', () {
    test('seeds default categories on database creation', () async {
      final categories = await dataSource.watchCategories().first;
      expect(categories.map((c) => c.name).toList(), [
        'زيوت',
        'فلاتر',
        'قطع غيار',
        'إضافات',
      ]);
    });

    test('adds, renames, and rejects duplicate category names', () async {
      final id = (await repository.addCategory(
        'بطاريات',
      ) as InventorySuccess<int>).value;
      expect(
        await repository.renameCategory(id: id, name: 'إطارات'),
        isA<InventorySuccess<void>>(),
      );
      expect((await db.categoriesDao.getById(id))?.name, 'إطارات');
      expect(
        await repository.addCategory('إطارات'),
        isA<InventoryError<int>>(),
      );
      expect(
        await repository.renameCategory(id: id, name: 'زيوت'),
        isA<InventoryError<void>>(),
      );
    });

    test('blocks delete when linked to active or archived product', () async {
      final catId = await dataSource.insertCategory('اختبار');
      final productId = await dataSource.insertProduct(
        ProductInput(categoryId: catId, name: 'زيت محرك', quantity: 5),
      );
      expect(
        await repository.deleteCategory(catId),
        isA<InventoryError<void>>(),
      );
      await db.productsDao.setArchived(productId, isArchived: true);
      expect(
        await repository.deleteCategory(catId),
        isA<InventoryError<void>>(),
      );
      await dataSource.deleteProduct(productId);
      expect(
        await repository.deleteCategory(catId),
        isA<InventorySuccess<void>>(),
      );
      expect(await db.categoriesDao.getById(catId), isNull);
    });
  });

  group('Products', () {
    test('creates minimal and full products and updates fields', () async {
      final catId = await firstCategoryId();
      final minimalId = await dataSource.insertProduct(
        ProductInput(categoryId: catId, name: 'فلتر زيت', quantity: 4),
      );
      final fullId = await dataSource.insertProduct(
        ProductInput(
          categoryId: catId,
          name: 'شيل هيلكس',
          quantity: 10,
          purchasePrice: 800,
          sellPrice: 1050,
          minStock: 3,
          notes: '5W-40',
        ),
      );
      final minimal = await db.productsDao.getById(minimalId);
      expect([minimal?.name, minimal?.quantity], ['فلتر زيت', 4.0]);
      expect(
        [
          minimal?.purchasePrice,
          minimal?.sellPrice,
          minimal?.minStock,
          minimal?.notes,
        ],
        [null, null, null, null],
      );
      final full = await db.productsDao.getById(fullId);
      expect(
        [full?.purchasePrice, full?.sellPrice, full?.minStock, full?.notes],
        [800.0, 1050.0, 3.0, '5W-40'],
      );

      final updated = await dataSource.updateProduct(
        id: minimalId,
        input: ProductInput(
          categoryId: catId,
          name: 'فلتر هواء',
          quantity: 8,
          sellPrice: 150,
        ),
      );
      expect(updated, isTrue);
      final reloaded = await db.productsDao.getById(minimalId);
      expect(
        [reloaded?.name, reloaded?.quantity, reloaded?.sellPrice],
        ['فلتر هواء', 8.0, 150.0],
      );
    });

    test(
      'hard-deletes unreferenced product and soft-deletes referenced',
      () async {
        final catId = await firstCategoryId();
        final unrefId = await dataSource.insertProduct(
          ProductInput(categoryId: catId, name: 'بوجيهات', quantity: 6),
        );
        await dataSource.adjustStockAtomically(productId: unrefId, delta: 2);
        final refId = await dataSource.insertProduct(
          ProductInput(categoryId: catId, name: 'تيل فرامل', quantity: 3),
        );
        await linkInvoiceItem(refId, 'تيل فرامل');

        expect(
          await dataSource.deleteProduct(unrefId),
          ProductDeleteOutcome.deleted,
        );
        expect(await db.productsDao.getById(unrefId), isNull);
        expect(
          await db.stockMovementsDao.watchByProduct(unrefId).first,
          isEmpty,
        );

        expect(
          await dataSource.deleteProduct(refId),
          ProductDeleteOutcome.archived,
        );
        expect((await db.productsDao.getById(refId))?.isArchived, isTrue);
        expect(
          (await dataSource.watchActiveProducts().first).any(
            (p) => p.id == refId,
          ),
          isFalse,
        );
      },
    );
  });

  group('Stock adjustment', () {
    test('applies positive and negative deltas and logs movements', () async {
      final catId = await firstCategoryId();
      final id = await dataSource.insertProduct(
        ProductInput(categoryId: catId, name: 'سائل تبريد', quantity: 5),
      );
      expect(
        await adjustStockUseCase(productId: id, delta: 4, note: 'جرد'),
        isA<InventorySuccess<void>>(),
      );
      expect(
        await adjustStockUseCase(productId: id, delta: -3, note: 'تالف'),
        isA<InventorySuccess<void>>(),
      );
      expect((await db.productsDao.getById(id))?.quantity, 6);
      final movements = await db.stockMovementsDao.watchByProduct(id).first;
      expect(movements.length, 2);
      expect(
        movements.every((m) => m.type == StockMovementType.adjustment),
        isTrue,
      );
      expect(movements.map((m) => m.quantityDelta).toSet(), {4.0, -3.0});
    });

    test(
      'rejects negative resulting stock and zero delta without logging',
      () async {
        final catId = await firstCategoryId();
        final id = await dataSource.insertProduct(
          ProductInput(categoryId: catId, name: 'فلتر بنزين', quantity: 2),
        );
        expect(
          await adjustStockUseCase(productId: id, delta: 0),
          isA<InventoryError<void>>(),
        );
        expect(
          await adjustStockUseCase(productId: id, delta: -5),
          isA<InventoryError<void>>(),
        );
        expect(
          () => dataSource.adjustStockAtomically(productId: id, delta: -5),
          throwsA(isA<InventoryDataException>()),
        );
        expect((await db.productsDao.getById(id))?.quantity, 2);
        expect(await db.stockMovementsDao.watchByProduct(id).first, isEmpty);
      },
    );
  });
}

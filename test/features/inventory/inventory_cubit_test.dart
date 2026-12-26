import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/inventory/data/datasources/inventory_local_datasource.dart';
import 'package:kaizen_auto/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/add_product_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/adjust_stock_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/delete_product_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/update_product_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/watch_active_products_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/watch_categories_usecase.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_cubit.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_state.dart';
import 'package:kaizen_auto/features/inventory/presentation/utils/inventory_formatters.dart';

void main() {
  late AppDatabase db;
  late InventoryRepositoryImpl repository;
  late InventoryCubit cubit;
  late int oilsId;
  late int filtersId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final dataSource = InventoryLocalDataSource(
      database: db,
      categoriesDao: db.categoriesDao,
      productsDao: db.productsDao,
      stockMovementsDao: db.stockMovementsDao,
    );
    repository = InventoryRepositoryImpl(localDataSource: dataSource);
    cubit = InventoryCubit(
      watchCategoriesUseCase: WatchCategoriesUseCase(repository: repository),
      watchActiveProductsUseCase: WatchActiveProductsUseCase(
        repository: repository,
      ),
      addProductUseCase: AddProductUseCase(repository: repository),
      updateProductUseCase: UpdateProductUseCase(repository: repository),
      deleteProductUseCase: DeleteProductUseCase(repository: repository),
      adjustStockUseCase: AdjustStockUseCase(repository: repository),
    );

    final categories = await db.categoriesDao.getAll();
    oilsId = categories.firstWhere((c) => c.name == 'زيوت').id;
    filtersId = categories.firstWhere((c) => c.name == 'فلاتر').id;

    await repository.addProduct(
      ProductInput(
        categoryId: oilsId,
        name: 'زيت شيل 5W-30',
        quantity: 2,
        minStock: 5,
      ),
    );
    await repository.addProduct(
      ProductInput(
        categoryId: oilsId,
        name: 'زيت موبيل 10W-40',
        quantity: 3,
        minStock: 3,
      ),
    );
    await repository.addProduct(
      ProductInput(categoryId: filtersId, name: 'فلتر زيت تويوتا', quantity: 0),
    );
    await repository.addProduct(
      ProductInput(
        categoryId: filtersId,
        name: 'فلتر هواء كيا',
        quantity: 10,
        minStock: 4,
      ),
    );

    cubit.startWatching();
    await cubit.stream.firstWhere((s) => s.status == InventoryStatus.ready);
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  group('InventoryCubit filtering', () {
    test('filters products by live case-insensitive name search', () {
      cubit.setSearchQuery('  SHELL  ');
      expect(cubit.state.filteredProducts, isEmpty);

      cubit.setSearchQuery('5w-30');
      expect(cubit.state.filteredProducts.map((p) => p.name).toList(), [
        'زيت شيل 5W-30',
      ]);

      cubit.setSearchQuery('فلتر');
      expect(cubit.state.filteredProducts.length, 2);
    });

    test('filters products by selected category and resets with null', () {
      cubit.selectCategory(oilsId);
      expect(cubit.state.filteredProducts.length, 2);
      expect(
        cubit.state.filteredProducts.every((p) => p.categoryId == oilsId),
        isTrue,
      );

      cubit.selectCategory(null);
      expect(cubit.state.filteredProducts.length, 4);
    });

    test('toggles low-stock filter ignoring null minStock products', () {
      cubit.toggleLowStockOnly();
      expect(cubit.state.lowStockOnly, isTrue);
      expect(cubit.state.filteredProducts.map((p) => p.name).toSet(), {
        'زيت شيل 5W-30',
        'زيت موبيل 10W-40',
      });

      cubit.selectCategory(filtersId);
      expect(cubit.state.filteredProducts, isEmpty);

      cubit.clearFilters();
      expect(cubit.state.hasActiveFilters, isFalse);
      expect(cubit.state.filteredProducts.length, 4);
    });
  });

  group('InventoryFormatters', () {
    test('parses Arabic-Indic and Western numeric inputs safely', () {
      expect(InventoryFormatters.parseOptionalNumber('١٢٣'), 123);
      expect(InventoryFormatters.parseOptionalNumber('١٢٫٥'), 12.5);
      expect(InventoryFormatters.parseOptionalNumber('١,٤٥٠٫٧٥'), 1450.75);
      expect(InventoryFormatters.parseOptionalNumber('  25.5 '), 25.5);
      expect(InventoryFormatters.parseOptionalNumber('   '), isNull);
      expect(InventoryFormatters.parseOptionalNumber('abc'), isNull);
    });

    test('formats quantities, badges, signed deltas, and prices', () {
      expect(InventoryFormatters.formatQuantity(14.0), '14');
      expect(InventoryFormatters.formatQuantity(2.50), '2.5');
      expect(InventoryFormatters.formatQuantityBadge(14), '14 قطعة');
      expect(InventoryFormatters.formatSignedDelta(5), '+5');
      expect(InventoryFormatters.formatSignedDelta(-2.5), '-2.5');
      expect(InventoryFormatters.formatSignedDelta(0), '0');
      expect(InventoryFormatters.formatPrice(1450), '1,450 ج.م');
      expect(InventoryFormatters.formatPrice(null), 'غير محدد');
    });
  });
}

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/inventory_failure.dart';
import '../../domain/entities/product_delete_outcome.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_local_datasource.dart';
import '../models/inventory_mappers.dart';

/// Drift-backed implementation of [InventoryRepository].
class InventoryRepositoryImpl implements InventoryRepository {
  const InventoryRepositoryImpl({required this._localDataSource});

  final InventoryLocalDataSource _localDataSource;

  @override
  Stream<List<CategoryEntity>> watchCategories() => _localDataSource
      .watchCategories()
      .map((rows) => rows.map((row) => row.toEntity()).toList());

  @override
  Stream<List<ProductEntity>> watchActiveProducts() => _localDataSource
      .watchActiveProducts()
      .map((rows) => rows.map((row) => row.toEntity()).toList());

  @override
  Future<InventoryResult<int>> addCategory(String name) async {
    try {
      final id = await _localDataSource.insertCategory(name);
      return InventorySuccess(id);
    } on Object catch (error) {
      if (_isUniqueConstraint(error)) {
        return const InventoryError(
          InventoryFailure('يوجد تصنيف بهذا الاسم بالفعل'),
        );
      }
      return const InventoryError(
        InventoryFailure('تعذر إضافة التصنيف، حاول مرة أخرى'),
      );
    }
  }

  @override
  Future<InventoryResult<void>> renameCategory({
    required int id,
    required String name,
  }) async {
    try {
      final updated = await _localDataSource.renameCategory(id: id, name: name);
      if (!updated) {
        return const InventoryError(InventoryFailure('التصنيف غير موجود'));
      }
      return const InventorySuccess(null);
    } on Object catch (error) {
      if (_isUniqueConstraint(error)) {
        return const InventoryError(
          InventoryFailure('يوجد تصنيف بهذا الاسم بالفعل'),
        );
      }
      return const InventoryError(
        InventoryFailure('تعذر تعديل اسم التصنيف، حاول مرة أخرى'),
      );
    }
  }

  @override
  Future<InventoryResult<void>> deleteCategory(int id) async {
    try {
      final activeCount = await _localDataSource.countActiveProductsInCategory(
        id,
      );
      if (activeCount > 0) {
        return InventoryError(
          InventoryFailure(
            'لا يمكن حذف التصنيف لوجود $activeCount صنف نشط مرتبط به',
          ),
        );
      }
      final archivedCount = await _localDataSource
          .countArchivedProductsInCategory(id);
      if (archivedCount > 0) {
        return const InventoryError(
          InventoryFailure('لا يمكن حذف التصنيف لوجود أصناف مؤرشفة مرتبطة به'),
        );
      }

      final deletedRows = await _localDataSource.deleteCategory(id);
      if (deletedRows == 0) {
        return const InventoryError(InventoryFailure('التصنيف غير موجود'));
      }
      return const InventorySuccess(null);
    } on Object catch (error) {
      if (_isForeignKeyConstraint(error)) {
        return const InventoryError(
          InventoryFailure('لا يمكن حذف التصنيف لوجود أصناف مرتبطة به'),
        );
      }
      return const InventoryError(
        InventoryFailure('تعذر حذف التصنيف، حاول مرة أخرى'),
      );
    }
  }

  @override
  Future<InventoryResult<int>> addProduct(ProductInput input) async {
    try {
      final id = await _localDataSource.insertProduct(input);
      return InventorySuccess(id);
    } on Object {
      return const InventoryError(
        InventoryFailure('تعذر حفظ الصنف، تأكد من البيانات وحاول مرة أخرى'),
      );
    }
  }

  @override
  Future<InventoryResult<void>> updateProduct({
    required int id,
    required ProductInput input,
  }) async {
    try {
      final updated = await _localDataSource.updateProduct(
        id: id,
        input: input,
      );
      if (!updated) {
        return const InventoryError(InventoryFailure('الصنف غير موجود'));
      }
      return const InventorySuccess(null);
    } on Object {
      return const InventoryError(
        InventoryFailure('تعذر تعديل الصنف، حاول مرة أخرى'),
      );
    }
  }

  @override
  Future<InventoryResult<ProductDeleteOutcome>> deleteProduct(int id) async {
    try {
      final outcome = await _localDataSource.deleteProduct(id);
      return InventorySuccess(outcome);
    } on Object {
      return const InventoryError(
        InventoryFailure('تعذر حذف الصنف، حاول مرة أخرى'),
      );
    }
  }

  @override
  Future<InventoryResult<void>> adjustStock({
    required int productId,
    required double delta,
    String? note,
  }) async {
    try {
      await _localDataSource.adjustStockAtomically(
        productId: productId,
        delta: delta,
        note: note,
      );
      return const InventorySuccess(null);
    } on InventoryDataException catch (error) {
      return InventoryError(InventoryFailure(error.message));
    } on Object {
      return const InventoryError(
        InventoryFailure('تعذر تعديل الكمية، حاول مرة أخرى'),
      );
    }
  }

  static bool _isUniqueConstraint(Object error) =>
      error.toString().toUpperCase().contains('UNIQUE CONSTRAINT');

  static bool _isForeignKeyConstraint(Object error) =>
      error.toString().toUpperCase().contains('FOREIGN KEY CONSTRAINT');
}

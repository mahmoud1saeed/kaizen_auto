import 'package:drift/drift.dart';

import '../app_database.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.attachedDatabase);

  static const List<String> defaultCategoryNames = [
    'زيوت',
    'فلاتر',
    'قطع غيار',
    'إضافات',
  ];

  Stream<List<Category>> watchAll() =>
      (select(categories)..orderBy([(c) => OrderingTerm.asc(c.id)])).watch();

  Future<List<Category>> getAll() =>
      (select(categories)..orderBy([(c) => OrderingTerm.asc(c.id)])).get();

  Future<Category?> getById(int id) =>
      (select(categories)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<int> insertCategory(CategoriesCompanion entry) =>
      into(categories).insert(entry);

  Future<bool> updateCategory(Category entry) =>
      update(categories).replace(entry);

  Future<int> deleteCategory(int id) =>
      (delete(categories)..where((c) => c.id.equals(id))).go();

  Future<void> seedDefaults() async {
    await batch((b) {
      b.insertAll(
        categories,
        defaultCategoryNames
            .map((name) => CategoriesCompanion.insert(name: name))
            .toList(),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }
}

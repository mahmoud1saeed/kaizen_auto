import 'package:drift/drift.dart';

/// Product categories (`زيوت`, `فلاتر`, `قطع غيار`, `إضافات`, ...).
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

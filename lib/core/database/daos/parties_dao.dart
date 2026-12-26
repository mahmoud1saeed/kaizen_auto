import 'package:drift/drift.dart';

import '../app_database.dart';

part 'parties_dao.g.dart';

@DriftAccessor(tables: [Parties])
class PartiesDao extends DatabaseAccessor<AppDatabase> with _$PartiesDaoMixin {
  PartiesDao(super.attachedDatabase);

  Stream<List<Party>> watchAll() =>
      (select(parties)..orderBy([(p) => OrderingTerm.asc(p.name)])).watch();

  Stream<List<Party>> watchByType(PartyType type) =>
      (select(parties)
            ..where((p) => p.type.equalsValue(type))
            ..orderBy([(p) => OrderingTerm.asc(p.name)]))
          .watch();

  Future<Party?> getById(int id) =>
      (select(parties)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<List<Party>> searchByName(String query, {PartyType? type}) {
    final pattern = '%${query.trim()}%';
    return (select(parties)
          ..where((p) {
            final nameMatch = p.name.like(pattern);
            return type == null
                ? nameMatch
                : nameMatch & p.type.equalsValue(type);
          })
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();
  }

  Future<List<Party>> searchByNameOrPhone(String query, {PartyType? type}) {
    final pattern = '%${query.trim()}%';
    return (select(parties)
          ..where((p) {
            final textMatch = p.name.like(pattern) | p.phone.like(pattern);
            return type == null
                ? textMatch
                : textMatch & p.type.equalsValue(type);
          })
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();
  }

  Future<int> insertParty(PartiesCompanion entry) =>
      into(parties).insert(entry);

  Future<bool> updateParty(Party entry) => update(parties).replace(entry);

  Future<int> deleteParty(int id) =>
      (delete(parties)..where((p) => p.id.equals(id))).go();
}

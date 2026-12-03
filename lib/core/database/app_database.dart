import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column<Object>> get primaryKey => {key};
}

class JournalProfiles extends Table {
  TextColumn get owner => text()();
  TextColumn get fields => text()();
  IntColumn get step => integer().withDefault(const Constant(0))();
  BoolColumn get complete => boolean().withDefault(const Constant(false))();
  @override
  Set<Column<Object>> get primaryKey => {owner};
}

@TableIndex(name: 'journal_owner_kind_day', columns: {#owner, #kind, #day})
class JournalRecords extends Table {
  TextColumn get owner => text()();
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get day => text()();
  TextColumn get body => text()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  IntColumn get remoteTime => integer().withDefault(const Constant(0))();
  @override
  Set<Column<Object>> get primaryKey => {owner, id};
}

@DriftDatabase(tables: [Preferences, JournalProfiles, JournalRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);
  factory AppDatabase.local() => AppDatabase(
    driftDatabase(
      name: 'nutritrack',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
      native: DriftNativeOptions(
        databasePath: () async {
          final directory = await getApplicationSupportDirectory();
          return p.join(directory.path, 'nutritrack.sqlite');
        },
      ),
    ),
  );
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(journalProfiles);
      if (from < 3) {
        await m.createTable(journalRecords);
        await customStatement(
          'CREATE INDEX journal_owner_kind_day ON journal_records(owner, kind, day)',
        );
      }
    },
  );
}

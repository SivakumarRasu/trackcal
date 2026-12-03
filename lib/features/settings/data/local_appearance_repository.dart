import '../../../core/database/app_database.dart';
import '../domain/appearance_repository.dart';

class LocalAppearanceRepository implements AppearanceRepository {
  LocalAppearanceRepository(this.db);
  final AppDatabase db;
  @override
  Stream<Appearance> watch() =>
      (db.select(
        db.preferences,
      )..where((p) => p.key.equals('appearance'))).watchSingleOrNull().map(
        (row) => Appearance.values.firstWhere(
          (mode) => mode.name == row?.value,
          orElse: () => Appearance.system,
        ),
      );
  @override
  Future<void> save(Appearance appearance) async {
    await db
        .into(db.preferences)
        .insertOnConflictUpdate(
          Preference(key: 'appearance', value: appearance.name),
        );
  }
}

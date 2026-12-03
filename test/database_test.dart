import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackcal/core/database/app_database.dart';
import 'package:trackcal/features/settings/data/local_appearance_repository.dart';
import 'package:trackcal/features/settings/domain/appearance_repository.dart';

void main() {
  test(
    'Appearance defaults to system, reacts to edits, and survives reopening',
    () async {
      final dir = await Directory.systemTemp.createTemp('journal-test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/journal.sqlite');
      final db = AppDatabase(NativeDatabase(file));
      final repo = LocalAppearanceRepository(db);
      expect(await repo.watch().first, Appearance.system);
      final changed = repo.watch().firstWhere(
        (value) => value == Appearance.dark,
      );
      await repo.save(Appearance.light);
      await repo.save(Appearance.dark);
      expect(await changed, Appearance.dark);
      expect(await db.select(db.preferences).get(), hasLength(1));
      await db.close();
      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      expect(
        await LocalAppearanceRepository(reopened).watch().first,
        Appearance.dark,
      );
    },
  );
}

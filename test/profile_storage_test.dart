import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackcal/core/database/app_database.dart';
import 'package:trackcal/features/profile/data/profile_repository.dart';
import 'package:trackcal/features/profile/domain/profile.dart';
import 'package:trackcal/features/tracking/data/journal_repository.dart';

void main() {
  test(
    'Version 1 upgrades without losing appearance; drafts resume and copies are isolated',
    () async {
      final dir = await Directory.systemTemp.createTemp('profile-test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/test.sqlite');
      final db = AppDatabase(
        NativeDatabase(
          file,
          setup: (db) {
            db.execute(
              'CREATE TABLE preferences (key TEXT PRIMARY KEY NOT NULL,value TEXT NOT NULL)',
            );
            db.execute("INSERT INTO preferences VALUES ('appearance','dark')");
            db.execute('PRAGMA user_version=1');
          },
        ),
      );
      expect((await db.select(db.preferences).getSingle()).value, 'dark');
      await ProfileRepository(
        db,
      ).save('guest', Profile({'name': 'Guest', 'age': '30'}, 1));
      await db.close();
      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final repo = ProfileRepository(reopened);
      expect((await repo.watch('guest').first)!.step, 1);
      expect(await repo.importGuest('one'), isTrue);
      expect(await repo.importGuest('one'), isFalse);
      await repo.save(
        'account/one',
        Profile({'name': 'Account', 'age': '35'}, 2, true),
      );
      expect((await repo.watch('guest').first)!.get('name'), 'Guest');
      expect(await repo.watch('account/two').first, isNull);
      await repo.remove('account/one');
      expect(await repo.watch('account/one').first, isNull);
      expect(await repo.watch('guest').first, isNotNull);
    },
  );

  test('guest journal can be copied without a saved guest profile', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await JournalRepository(
      db,
      'guest',
    ).save('water', '2025-01-02', {'name': 'Water', 'amount': 250});

    expect(await ProfileRepository(db).importGuest('one'), isTrue);
    expect(
      (await JournalRepository(db, 'account/one').watch().first).single.data,
      containsPair('amount', 250),
    );
  });
}

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackcal/core/database/app_database.dart';
import 'package:trackcal/features/tracking/data/journal_repository.dart';
import 'package:trackcal/features/tracking/data/journal_sync.dart';
import 'package:trackcal/features/tracking/domain/tracking.dart';

void main() {
  test(
    'Diary snapshots are isolated by owner and survive copy, delete and undo',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final guest = JournalRepository(db, 'guest');
      final account = JournalRepository(db, 'account/example');
      const day = '2026-11-25';
      const food = Food('rice', 'Rice', 'Test', [
        125,
        4,
        10,
        1,
        null,
        null,
        null,
      ]);
      await guest.save('food', day, {
        'name': food.name,
        'meal': 'Lunch',
        'grams': 80,
        'values': food.portion(80),
      });
      final row = (await guest.watch(first: day, last: day).first).single;
      expect(row.values, [100, 3.2, 8, 0.8, null, null, null]);
      expect(totalNutrient([row], 4), (known: 0.0, missing: 1));
      expect(await account.watch().first, isEmpty);
      await guest.remove(row);
      expect(await guest.watch().first, isEmpty);
      await guest.put(row);
      await guest.copy([row], '2026-11-26', meal: 'Dinner');
      expect(
        (await guest.watch(first: '2026-11-26').first).single.data['meal'],
        'Dinner',
      );
      expect(await account.restore([row, row]), 1);
      expect((await account.watch().first).single.values, row.values);
    },
  );

  test('Rejects unsupported dates, record IDs and invalid portions', () {
    final json = Entry('valid', 'food', '2026-02-30', {
      'name': 'Rice',
      'meal': 'Lunch',
      'grams': 100,
      'values': List.filled(nutrients.length, null),
    }).toJson();
    expect(() => Entry.fromJson(json), throwsFormatException);
    expect(
      () => Entry.fromJson({...json, 'day': '2026-02-28', 'id': 'wrong/path'}),
      throwsFormatException,
    );
    expect(
      () => Entry.fromJson({
        ...json,
        'day': '2026-02-28',
        'data': {
          'name': 'Rice',
          'meal': 'Lunch',
          'grams': -1,
          'values': List.filled(nutrients.length, null),
        },
      }),
      throwsFormatException,
    );
  });

  test('Food streak includes today or continues from yesterday', () {
    final today = DateTime(2026, 6, 18, 12);
    final streak = [
      Entry('today', 'food', dayKey(today), {'name': 'Breakfast'}),
      Entry('yesterday', 'food', dayKey(shiftDay(today, -1)), {
        'name': 'Lunch',
      }),
      Entry('two-days', 'food', dayKey(shiftDay(today, -2)), {
        'name': 'Dinner',
      }),
    ];
    expect(currentFoodStreak(streak, today), 3);
    expect(currentFoodStreak(streak.skip(1), today), 2);
  });

  test('Food streak stops at gaps and ignores future or non-food records', () {
    final today = DateTime(2026, 6, 18);
    final entries = [
      Entry('today', 'food', dayKey(today), {'name': 'Breakfast'}),
      Entry('gap', 'food', dayKey(shiftDay(today, -3)), {'name': 'Lunch'}),
      Entry('future', 'food', dayKey(shiftDay(today, 1)), {'name': 'Dinner'}),
      Entry('water', 'water', dayKey(shiftDay(today, -1)), {'name': 'Water'}),
    ];
    expect(currentFoodStreak(entries, today), 1);
    expect(
      currentFoodStreak(entries.where((entry) => entry.id == 'future'), today),
      0,
    );
    expect(
      currentFoodStreak([
        Entry('yesterday', 'food', dayKey(shiftDay(today, -1)), {
          'name': 'Lunch',
        }),
        ...entries.where((entry) => entry.id == 'gap'),
      ], today),
      1,
    );
  });

  test(
    'Profile sync merges independent edits and reports same-field conflicts',
    () {
      final independent = mergeProfileFields(
        {'name': 'Guest', 'goal': 'Maintain weight'},
        {'name': 'Alex', 'goal': 'Maintain weight'},
        {'name': 'Guest', 'goal': 'Build muscle'},
      );
      expect(independent.fields, {'name': 'Alex', 'goal': 'Build muscle'});
      expect(independent.conflicts, 0);

      final conflict = mergeProfileFields(
        {'name': 'Guest'},
        {'name': 'Local'},
        {'name': 'Remote'},
      );
      expect(conflict.fields['name'], 'Local');
      expect(conflict.conflicts, 1);
    },
  );

  test(
    'Local journal edits retain remote revision for the next sync',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = JournalRepository(db, 'account/test');
      const day = '2026-11-26';
      await repo.save('water', day, {
        'name': 'Water',
        'amount': 250,
      }, id: 'water1');
      await (db.update(
        db.journalRecords,
      )..where((row) => row.id.equals('water1'))).write(
        const JournalRecordsCompanion(
          dirty: Value(false),
          revision: Value(4),
          remoteTime: Value(99),
        ),
      );
      await repo.put(
        Entry('water1', 'water', day, {'name': 'Water', 'amount': 500}),
      );
      final record = await (db.select(
        db.journalRecords,
      )..where((row) => row.id.equals('water1'))).getSingle();
      expect(record.revision, 4);
      expect(record.remoteTime, 99);
      expect(record.dirty, isTrue);
      expect(JournalSync.kinds, contains('steps'));
    },
  );
}

import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../domain/tracking.dart';
import 'photo_storage.dart';

class JournalRepository {
  const JournalRepository(this.db, this.owner, {this.onChanged});
  final AppDatabase db;
  final String owner;
  final Future<void> Function()? onChanged;
  Stream<List<Entry>> watch({
    Iterable<String>? kinds,
    String? first,
    String? last,
  }) {
    final query = db.select(db.journalRecords)
      ..where((t) => t.owner.equals(owner) & t.deleted.equals(false));
    if (kinds != null) query.where((t) => t.kind.isIn(kinds));
    if (first != null) query.where((t) => t.day.isBiggerOrEqualValue(first));
    if (last != null) query.where((t) => t.day.isSmallerOrEqualValue(last));
    query.orderBy([
      (t) => OrderingTerm.desc(t.day),
      (t) => OrderingTerm.desc(t.id),
    ]);
    return query.watch().map((rows) {
      final entries = rows.map(decode).toList();
      entries.sort((a, b) {
        final byDay = b.day.compareTo(a.day);
        if (byDay != 0) return byDay;
        return (b.data['loggedAt'] as String? ?? '').compareTo(
          a.data['loggedAt'] as String? ?? '',
        );
      });
      return entries;
    });
  }

  static Entry decode(JournalRecord row) => Entry.fromJson({
    'id': row.id,
    'kind': row.kind,
    'day': row.day,
    'data': jsonDecode(row.body),
  });
  Future<void> save(
    String kind,
    String day,
    Map<String, dynamic> data, {
    String? id,
  }) async {
    final entry = Entry.fromJson({
      'id': id ?? const Uuid().v4(),
      'kind': kind,
      'day': day,
      'data': {'loggedAt': DateTime.now().toUtc().toIso8601String(), ...data},
    });
    await put(entry);
  }

  Future<void> put(Entry entry) async {
    final previous =
        await (db.select(db.journalRecords)
              ..where((t) => t.owner.equals(owner) & t.id.equals(entry.id)))
            .getSingleOrNull();
    await db
        .into(db.journalRecords)
        .insertOnConflictUpdate(
          JournalRecordsCompanion.insert(
            owner: owner,
            id: entry.id,
            kind: entry.kind,
            day: entry.day,
            body: jsonEncode(entry.data),
            deleted: const Value(false),
            dirty: const Value(true),
            revision: Value(previous?.revision ?? 0),
            remoteTime: Value(previous?.remoteTime ?? 0),
          ),
        );
    _notifyChanged();
  }

  void _notifyChanged() {
    final callback = onChanged;
    if (callback != null) unawaited(callback());
  }

  Future<void> remove(Entry entry) async {
    await (db.update(
      db.journalRecords,
    )..where((t) => t.owner.equals(owner) & t.id.equals(entry.id))).write(
      const JournalRecordsCompanion(deleted: Value(true), dirty: Value(true)),
    );
    _notifyChanged();
  }

  Future<void> copy(Iterable<Entry> entries, String day, {String? meal}) =>
      db.transaction(() async {
        for (final e in entries) {
          await save(e.kind, day, {...e.data, 'meal': ?meal});
        }
      });
  Future<List<Entry>> export() async {
    final rows =
        await (db.select(db.journalRecords)..where(
              (t) =>
                  t.owner.equals(owner) &
                  t.deleted.equals(false) &
                  t.kind.isNotIn(['photo', 'productCache']),
            ))
            .get();
    return rows.map(decode).toList();
  }

  Future<int> restore(List<Entry> entries) => db.transaction(() async {
    var count = 0;
    for (final entry in entries) {
      final existing =
          await (db.select(db.journalRecords)
                ..where((t) => t.owner.equals(owner) & t.id.equals(entry.id)))
              .getSingleOrNull();
      if (existing == null) {
        await put(entry);
        count++;
      }
    }
    return count;
  });
  Future<void> erase() async {
    final photos = await watch(kinds: ['photo']).first;
    for (final photo in photos) {
      await deleteProgressPhoto(photo.data['path'] as String);
    }
    await db.transaction(() async {
      await (db.delete(
        db.journalRecords,
      )..where((t) => t.owner.equals(owner))).go();
      await (db.delete(
        db.preferences,
      )..where((t) => t.key.equals('sync-cursor-$owner'))).go();
    });
  }

  Future<void> clear() async {
    await (db.update(
      db.journalRecords,
    )..where((t) => t.owner.equals(owner))).write(
      const JournalRecordsCompanion(deleted: Value(true), dirty: Value(true)),
    );
    _notifyChanged();
  }

  Future<void> deletePhotoFile(String path) => deleteProgressPhoto(path);
}

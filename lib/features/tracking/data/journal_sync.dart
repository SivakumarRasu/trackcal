import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' hide Query;
import 'package:firebase_core/firebase_core.dart';
import '../../../core/database/app_database.dart';
import '../../profile/domain/profile.dart';
import '../domain/tracking.dart';
import 'journal_repository.dart';

const firestoreSyncEnabled = bool.fromEnvironment(
  'ENABLE_FIRESTORE_SYNC',
  defaultValue: true,
);

({Map<String, String> fields, int conflicts}) mergeProfileFields(
  Map<String, String> base,
  Map<String, String> local,
  Map<String, String> remote,
) {
  final fields = <String, String>{};
  var conflicts = 0;
  for (final key in {...base.keys, ...local.keys, ...remote.keys}) {
    final localValue = local[key];
    final remoteValue = remote[key];
    final localChanged = localValue != base[key];
    final remoteChanged = remoteValue != base[key];
    if (localChanged && remoteChanged && localValue != remoteValue) {
      conflicts++;
    }
    final value = localChanged ? localValue : remoteValue;
    if (value != null) fields[key] = value;
  }
  return (fields: fields, conflicts: conflicts);
}

class JournalSync {
  JournalSync(this.repo, this.uid);
  final JournalRepository repo;
  final String uid;
  static bool _busy = false;
  static const kinds = [
    'food',
    'custom',
    'favorite',
    'meal',
    'water',
    'weight',
    'exercise',
    'steps',
    'measurement',
    'recipe',
    'plan',
    'grocery',
    'fast',
  ];
  CollectionReference<Map<String, dynamic>> get collection => records(uid);
  static CollectionReference<Map<String, dynamic>> records(String uid) =>
      FirebaseFirestore.instanceFor(
        app: Firebase.app(),
      ).collection('users').doc(uid).collection('journal');
  Future<({int pushed, int pulled, int conflicts})> sync() async {
    if (_busy || repo.owner != 'account/$uid') {
      throw StateError('Sync unavailable');
    }
    _busy = true;
    try {
      final table = repo.db.journalRecords;
      final dirty =
          await (repo.db.select(table)
                ..where(
                  (t) =>
                      t.owner.equals(repo.owner) &
                      t.dirty.equals(true) &
                      t.kind.isIn(kinds),
                )
                ..limit(40))
              .get();
      final profileResult = await _syncProfile();
      var pushed = profileResult.pushed, conflicts = profileResult.conflicts;
      for (final item in dirty) {
        final doc = collection.doc(item.id);
        final revision = await collection.firestore.runTransaction<int?>((
          tx,
        ) async {
          final remote = (await tx.get(doc)).data();
          final current = (remote?['revision'] as int?) ?? 0;
          if (current != item.revision) return null;
          tx.set(doc, {
            'kind': item.kind,
            'day': item.day,
            'body': item.body,
            'deleted': item.deleted,
            'revision': current + 1,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          return current + 1;
        }, maxAttempts: 3);
        if (revision == null) {
          conflicts++;
          continue;
        }
        await repo.db.transaction(() async {
          final query = repo.db.update(table)
            ..where((t) => t.owner.equals(repo.owner) & t.id.equals(item.id));
          final latest =
              await (repo.db.select(table)..where(
                    (t) => t.owner.equals(repo.owner) & t.id.equals(item.id),
                  ))
                  .getSingle();
          await query.write(
            JournalRecordsCompanion(
              revision: Value(revision),
              dirty: Value(
                latest.body != item.body ||
                    latest.deleted != item.deleted ||
                    latest.day != item.day ||
                    latest.kind != item.kind,
              ),
            ),
          );
        });
        pushed++;
      }
      final cursorKey = 'sync-cursor-${repo.owner}';
      final prefs = repo.db.preferences;
      final old = await (repo.db.select(
        prefs,
      )..where((t) => t.key.equals(cursorKey))).getSingleOrNull();
      final cursor = old == null ? null : jsonDecode(old.value) as List;
      Query<Map<String, dynamic>> query = collection
          .orderBy('updatedAt')
          .orderBy(FieldPath.documentId)
          .limit(100);
      if (cursor != null) {
        query = query.startAfter([
          Timestamp(cursor[0] as int, cursor[1] as int),
          cursor[2],
        ]);
      }
      final page = await query.get(const GetOptions(source: Source.server));
      var pulled = profileResult.pulled;
      await repo.db.transaction(() async {
        for (final doc in page.docs) {
          final r = doc.data();
          final entry = Entry.fromJson({
            'id': doc.id,
            'kind': r['kind'],
            'day': r['day'],
            'data': jsonDecode(r['body'] as String),
          });
          if (!kinds.contains(entry.kind)) {
            throw const FormatException('Unsupported cloud record');
          }
          final local =
              await (repo.db.select(table)..where(
                    (t) => t.owner.equals(repo.owner) & t.id.equals(doc.id),
                  ))
                  .getSingleOrNull();
          if ((local?.revision ?? 0) >= (r['revision'] as int)) continue;
          if (local?.dirty == true) {
            if (!local!.deleted) {
              final previous = JournalRepository.decode(local);
              await repo.save(previous.kind, previous.day, previous.data);
            }
          }
          await repo.db
              .into(table)
              .insertOnConflictUpdate(
                JournalRecordsCompanion.insert(
                  owner: repo.owner,
                  id: doc.id,
                  kind: entry.kind,
                  day: entry.day,
                  body: r['body'] as String,
                  revision: Value(r['revision'] as int),
                  deleted: Value(r['deleted'] as bool),
                  dirty: const Value(false),
                ),
              );
          pulled++;
        }
        if (page.docs.isNotEmpty) {
          final doc = page.docs.last;
          final t = doc.data()['updatedAt'] as Timestamp;
          await repo.db
              .into(prefs)
              .insertOnConflictUpdate(
                Preference(
                  key: cursorKey,
                  value: jsonEncode([t.seconds, t.nanoseconds, doc.id]),
                ),
              );
        }
      });
      return (pushed: pushed, pulled: pulled, conflicts: conflicts);
    } finally {
      _busy = false;
    }
  }

  Future<({int pushed, int pulled, int conflicts})> _syncProfile() async {
    final db = repo.db;
    final owner = repo.owner;
    final profiles = db.journalProfiles;
    final localRow = await (db.select(
      profiles,
    )..where((row) => row.owner.equals(owner))).getSingleOrNull();
    final local = localRow == null
        ? null
        : _ProfileVersion(
            fields: Map<String, String>.from(
              jsonDecode(localRow.fields) as Map,
            ),
            step: localRow.step,
            complete: localRow.complete,
            revision: 0,
          );
    final key = 'sync-profile-$owner';
    final pref = await (db.select(
      db.preferences,
    )..where((row) => row.key.equals(key))).getSingleOrNull();
    final checkpoint = pref == null
        ? null
        : _decodeProfile(jsonDecode(pref.value) as Map<String, dynamic>);
    final profileDoc = FirebaseFirestore.instanceFor(
      app: Firebase.app(),
    ).collection('users').doc(uid).collection('profile').doc('current');

    final outcome = await profileDoc.firestore
        .runTransaction<_ProfileSyncOutcome>((transaction) async {
          final snapshot = await transaction.get(profileDoc);
          final remote = snapshot.exists
              ? _decodeProfile(snapshot.data()!)
              : null;
          if (local == null) {
            return _ProfileSyncOutcome(
              version: remote,
              pushed: false,
              pulled: remote != null,
              conflicts: 0,
            );
          }
          if (remote == null) {
            final pushed = local.copyWith(revision: 1);
            transaction.set(profileDoc, _encodeProfile(pushed));
            return _ProfileSyncOutcome(
              version: pushed,
              pushed: true,
              pulled: false,
              conflicts: 0,
            );
          }
          final localChanged =
              checkpoint == null || !_sameProfile(local, checkpoint);
          final remoteChanged =
              checkpoint == null || remote.revision != checkpoint.revision;
          if (!localChanged) {
            return _ProfileSyncOutcome(
              version: remote,
              pushed: false,
              pulled: remoteChanged,
              conflicts: 0,
            );
          }

          final base = checkpoint ?? _ProfileVersion.empty();
          final merged = _mergeProfiles(base, local, remote);
          if (_sameProfile(merged.version, remote)) {
            return _ProfileSyncOutcome(
              version: remote,
              pushed: false,
              pulled: !_sameProfile(local, remote),
              conflicts: merged.conflicts,
            );
          }
          final pushed = merged.version.copyWith(revision: remote.revision + 1);
          transaction.set(profileDoc, _encodeProfile(pushed));
          return _ProfileSyncOutcome(
            version: pushed,
            pushed: true,
            pulled: !_sameProfile(local, pushed),
            conflicts: merged.conflicts,
          );
        }, maxAttempts: 5);

    final synced = outcome.version;
    if (synced == null) {
      return (pushed: 0, pulled: 0, conflicts: outcome.conflicts);
    }
    await db.transaction(() async {
      final current = await (db.select(
        profiles,
      )..where((row) => row.owner.equals(owner))).getSingleOrNull();
      final unchanged = localRow == null
          ? current == null
          : current?.fields == localRow.fields &&
                current?.step == localRow.step &&
                current?.complete == localRow.complete;
      if (unchanged) {
        await db
            .into(profiles)
            .insertOnConflictUpdate(
              JournalProfile(
                owner: owner,
                fields: jsonEncode(synced.fields),
                step: synced.step,
                complete: synced.complete,
              ),
            );
      }
      await db
          .into(db.preferences)
          .insertOnConflictUpdate(
            Preference(key: key, value: jsonEncode(synced.toJson())),
          );
    });
    return (
      pushed: outcome.pushed ? 1 : 0,
      pulled: outcome.pulled ? 1 : 0,
      conflicts: outcome.conflicts,
    );
  }

  static Future<void> deleteCloud(String uid, FirebaseApp app) async {
    if (_busy) throw StateError('Sync is active');
    _busy = true;
    try {
      final parent = FirebaseFirestore.instanceFor(
        app: app,
      ).collection('users').doc(uid);
      final col = parent.collection('journal');
      final profile = parent.collection('profile');
      await parent.set({'deleting': true});
      for (var page = 0; page < 20; page++) {
        final rows = await col
            .limit(100)
            .get(const GetOptions(source: Source.server));
        if (rows.docs.isEmpty) {
          break;
        }
        final batch = col.firestore.batch();
        for (final doc in rows.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
      if ((await col.limit(1).get(const GetOptions(source: Source.server)))
          .docs
          .isNotEmpty) {
        throw StateError('Retry cloud cleanup');
      }
      final profileRows = await profile
          .limit(100)
          .get(const GetOptions(source: Source.server));
      if (profileRows.docs.isNotEmpty) {
        final batch = col.firestore.batch();
        for (final doc in profileRows.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
      if ((await profile.limit(1).get(const GetOptions(source: Source.server)))
          .docs
          .isNotEmpty) {
        throw StateError('Retry cloud cleanup');
      }
      await parent.delete();
    } finally {
      _busy = false;
    }
  }
}

class _ProfileVersion {
  const _ProfileVersion({
    required this.fields,
    required this.step,
    required this.complete,
    required this.revision,
  });

  factory _ProfileVersion.empty() =>
      const _ProfileVersion(fields: {}, step: 0, complete: false, revision: 0);

  final Map<String, String> fields;
  final int step;
  final bool complete;
  final int revision;

  _ProfileVersion copyWith({int? revision}) => _ProfileVersion(
    fields: fields,
    step: step,
    complete: complete,
    revision: revision ?? this.revision,
  );

  Map<String, Object> toJson() => {
    'fields': jsonEncode(fields),
    'step': step,
    'complete': complete,
    'revision': revision,
  };
}

class _ProfileSyncOutcome {
  const _ProfileSyncOutcome({
    required this.version,
    required this.pushed,
    required this.pulled,
    required this.conflicts,
  });

  final _ProfileVersion? version;
  final bool pushed;
  final bool pulled;
  final int conflicts;
}

_ProfileVersion _decodeProfile(Map<String, dynamic> data) {
  final rawFields = data['fields'];
  final step = data['step'];
  final complete = data['complete'];
  final revision = data['revision'];
  if (rawFields is! String ||
      rawFields.length > 24000 ||
      step is! int ||
      step < 0 ||
      step > 2 ||
      complete is! bool ||
      revision is! int ||
      revision < 1) {
    throw const FormatException('Invalid cloud profile');
  }
  final decoded = jsonDecode(rawFields);
  if (decoded is! Map ||
      decoded.length > 100 ||
      decoded.keys.any((key) => key is! String) ||
      decoded.values.any((value) => value is! String)) {
    throw const FormatException('Invalid cloud profile fields');
  }
  final profile = Profile(Map<String, String>.from(decoded), step, complete);
  for (var index = 0; index < (complete ? 3 : step); index++) {
    if (profile.validate(index) != null) {
      throw const FormatException('Invalid cloud profile');
    }
  }
  return _ProfileVersion(
    fields: Map<String, String>.from(decoded),
    step: step,
    complete: complete,
    revision: revision,
  );
}

Map<String, Object> _encodeProfile(_ProfileVersion profile) => {
  'fields': jsonEncode(profile.fields),
  'step': profile.step,
  'complete': profile.complete,
  'revision': profile.revision,
  'updatedAt': FieldValue.serverTimestamp(),
};

({int conflicts, _ProfileVersion version}) _mergeProfiles(
  _ProfileVersion base,
  _ProfileVersion local,
  _ProfileVersion remote,
) {
  final fields = mergeProfileFields(base.fields, local.fields, remote.fields);
  var conflicts = fields.conflicts;
  int mergeInt(int before, int localValue, int remoteValue) {
    final localChanged = localValue != before;
    final remoteChanged = remoteValue != before;
    if (localChanged && remoteChanged && localValue != remoteValue) {
      conflicts++;
    }
    return localChanged ? localValue : remoteValue;
  }

  bool mergeBool(bool before, bool localValue, bool remoteValue) {
    final localChanged = localValue != before;
    final remoteChanged = remoteValue != before;
    if (localChanged && remoteChanged && localValue != remoteValue) {
      conflicts++;
    }
    return localChanged ? localValue : remoteValue;
  }

  return (
    conflicts: conflicts,
    version: _ProfileVersion(
      fields: fields.fields,
      step: mergeInt(base.step, local.step, remote.step),
      complete: mergeBool(base.complete, local.complete, remote.complete),
      revision: remote.revision,
    ),
  );
}

bool _sameProfile(_ProfileVersion first, _ProfileVersion second) =>
    first.step == second.step &&
    first.complete == second.complete &&
    first.fields.length == second.fields.length &&
    first.fields.entries.every(
      (entry) => second.fields[entry.key] == entry.value,
    );

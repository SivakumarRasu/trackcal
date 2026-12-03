import 'dart:convert';
import '../../../core/database/app_database.dart';
import '../domain/profile.dart';
import '../../tracking/data/journal_repository.dart';

class ProfileRepository {
  const ProfileRepository(this.db);
  final AppDatabase db;
  Stream<Profile?> watch(String owner) =>
      (db.select(
        db.journalProfiles,
      )..where((t) => t.owner.equals(owner))).watchSingleOrNull().map(
        (row) => row == null
            ? null
            : Profile(
                Map<String, String>.from(jsonDecode(row.fields) as Map),
                row.step,
                row.complete,
              ),
      );
  Future<void> save(String owner, Profile profile) async {
    for (var i = 0; i < (profile.complete ? 3 : profile.step); i++) {
      final problem = profile.validate(i);
      if (problem != null) throw FormatException(problem);
    }
    await db
        .into(db.journalProfiles)
        .insertOnConflictUpdate(
          JournalProfile(
            owner: owner,
            fields: jsonEncode(profile.fields),
            step: profile.step,
            complete: profile.complete,
          ),
        );
  }

  Future<void> remove(String owner) =>
      (db.delete(db.journalProfiles)..where((t) => t.owner.equals(owner))).go();
  Future<bool> importGuest(String uid) => db.transaction(() async {
    final owner = 'account/$uid';
    final guest = await (db.select(
      db.journalProfiles,
    )..where((t) => t.owner.equals('guest'))).getSingleOrNull();
    final existingAccount = await (db.select(
      db.journalProfiles,
    )..where((t) => t.owner.equals(owner))).getSingleOrNull();
    if (existingAccount != null) {
      return false;
    }
    final records = await JournalRepository(db, 'guest').export();
    if (guest == null && records.isEmpty) return false;
    if (guest != null) {
      await db.into(db.journalProfiles).insert(guest.copyWith(owner: owner));
    }
    await JournalRepository(db, owner).restore(records);
    return true;
  });
}

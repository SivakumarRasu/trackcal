import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../data/local_appearance_repository.dart';
import '../domain/appearance_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.local();
  ref.onDispose(db.close);
  return db;
});
final appearanceRepositoryProvider = Provider<AppearanceRepository>(
  (ref) => LocalAppearanceRepository(ref.watch(databaseProvider)),
);
final appearanceProvider =
    StreamNotifierProvider<AppearanceController, Appearance>(
      AppearanceController.new,
    );

class AppearanceController extends StreamNotifier<Appearance> {
  @override
  Stream<Appearance> build() => ref.watch(appearanceRepositoryProvider).watch();
  Future<void> save(Appearance value) =>
      ref.read(appearanceRepositoryProvider).save(value);
}

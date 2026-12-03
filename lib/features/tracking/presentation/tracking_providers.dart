import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/data/accounts.dart';
import '../../profile/presentation/profile_providers.dart';

import '../../settings/presentation/appearance_controller.dart';
import '../data/journal_repository.dart';
import '../data/journal_sync.dart';
import '../data/device_speech.dart';
import '../data/health_import.dart';
import '../domain/tracking.dart';

final journalRepositoryProvider = Provider((ref) {
  return JournalRepository(
    ref.watch(databaseProvider),
    ref.watch(activeOwnerProvider),
    onChanged: () async {
      ref.read(cloudSyncProvider.notifier).requestSync();
    },
  );
});
final deviceSpeechProvider = Provider((ref) => DeviceSpeechService());
final healthImportProvider = Provider(
  (ref) => HealthImportService(ref.watch(journalRepositoryProvider)),
);

class SelectedDay extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();
  void select(DateTime day) => state = day;
}

final selectedDayProvider = NotifierProvider<SelectedDay, DateTime>(
  SelectedDay.new,
);
final dayEntriesProvider = StreamProvider.family<List<Entry>, String>(
  (ref, day) =>
      ref.watch(journalRepositoryProvider).watch(first: day, last: day),
);
final libraryProvider = StreamProvider<List<Entry>>(
  (ref) => ref
      .watch(journalRepositoryProvider)
      .watch(
        kinds: ['custom', 'favorite', 'meal', 'recipe', 'grocery', 'fast'],
      ),
);
final historyProvider = StreamProvider.family<List<Entry>, int>(
  (ref, days) => ref
      .watch(journalRepositoryProvider)
      .watch(
        kinds: [
          'food',
          'water',
          'weight',
          'exercise',
          'steps',
          'measurement',
          'photo',
        ],
        first: dayKey(shiftDay(DateTime.now(), 1 - days)),
        last: dayKey(DateTime.now()),
      ),
);
final streakProvider = StreamProvider<int>((ref) {
  final repository = ref.watch(journalRepositoryProvider);
  final controller = StreamController<int>();
  var entries = <Entry>[];
  void emit() => controller.add(currentFoodStreak(entries, DateTime.now()));

  final subscription = repository
      .watch(kinds: ['food'])
      .listen(
        (value) {
          entries = value;
          emit();
        },
        onError: (Object error, StackTrace stackTrace) =>
            controller.addError(error, stackTrace),
      );
  Timer? rollover;
  void scheduleRollover() {
    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    rollover = Timer(nextDay.difference(now), () {
      emit();
      scheduleRollover();
    });
  }

  scheduleRollover();
  ref.onDispose(() {
    rollover?.cancel();
    unawaited(subscription.cancel());
    unawaited(controller.close());
  });
  return controller.stream;
});

class CloudSyncState {
  const CloudSyncState({
    this.isSyncing = false,
    this.pending = false,
    this.lastSynced,
    this.error,
    this.pushed = 0,
    this.pulled = 0,
    this.conflicts = 0,
  });

  final bool isSyncing;
  final bool pending;
  final DateTime? lastSynced;
  final String? error;
  final int pushed;
  final int pulled;
  final int conflicts;
}

class CloudSyncController extends Notifier<CloudSyncState> {
  Timer? _debounce;
  Timer? _retry;
  var _running = false;
  var _pending = false;
  var _retryAttempt = 0;

  @override
  CloudSyncState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _retry?.cancel();
    });
    return const CloudSyncState();
  }

  void requestSync() {
    if (!firestoreSyncEnabled) return;
    final identity = ref.read(identityProvider).asData?.value;
    if (identity == null || !identity.verified) return;
    _pending = true;
    if (_running) return;
    _retry?.cancel();
    _debounce?.cancel();
    state = CloudSyncState(
      pending: true,
      lastSynced: state.lastSynced,
      pushed: state.pushed,
      pulled: state.pulled,
      conflicts: state.conflicts,
    );
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => unawaited(_runPending()),
    );
  }

  Future<void> syncNow() {
    if (!firestoreSyncEnabled) return Future<void>.value();
    _pending = true;
    _debounce?.cancel();
    _retry?.cancel();
    return _runPending();
  }

  Future<void> _runPending() async {
    if (_running || !_pending) return;
    final identity = ref.read(identityProvider).asData?.value;
    if (identity == null || !identity.verified) {
      _pending = false;
      return;
    }
    _running = true;
    _pending = false;
    state = CloudSyncState(
      isSyncing: true,
      lastSynced: state.lastSynced,
      pushed: state.pushed,
      pulled: state.pulled,
      conflicts: state.conflicts,
    );
    try {
      final result = await JournalSync(
        ref.read(journalRepositoryProvider),
        identity.uid,
      ).sync();
      state = CloudSyncState(
        pending: result.pushed >= 40 || result.pulled >= 100,
        lastSynced: DateTime.now(),
        pushed: result.pushed,
        pulled: result.pulled,
        conflicts: result.conflicts,
      );
      _retryAttempt = 0;
      if (result.pushed >= 40 || result.pulled >= 100) _pending = true;
    } catch (_) {
      state = CloudSyncState(
        pending: true,
        lastSynced: state.lastSynced,
        error: 'Could not reach Firestore. Data is saved locally; retrying.',
        pushed: state.pushed,
        pulled: state.pulled,
        conflicts: state.conflicts,
      );
      _pending = true;
      final seconds = 1 << _retryAttempt.clamp(0, 8);
      _retryAttempt++;
      _retry = Timer(
        Duration(seconds: seconds),
        () => unawaited(_runPending()),
      );
    } finally {
      _running = false;
      if (_pending && state.error == null) {
        _debounce = Timer(
          const Duration(milliseconds: 100),
          () => unawaited(_runPending()),
        );
      }
    }
  }
}

final cloudSyncProvider =
    NotifierProvider<CloudSyncController, CloudSyncState>(
      CloudSyncController.new,
    );

final fastingAvailableProvider = Provider<bool>(
  (ref) =>
      ref
          .watch(profileProvider(ref.watch(activeOwnerProvider)))
          .asData
          ?.value
          ?.eligible ==
      true,
);

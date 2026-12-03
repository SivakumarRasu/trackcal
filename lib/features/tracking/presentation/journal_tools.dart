import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/data/accounts.dart';
import '../data/backup.dart';
import '../data/journal_sync.dart' show firestoreSyncEnabled;
import '../data/journal_reminders.dart';
import 'planner_page.dart';
import 'tracking_providers.dart';
import 'tracking_widgets.dart';

class JournalTools extends ConsumerWidget {
  const JournalTools({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(journalRepositoryProvider);
    final backup = JournalBackup(repo);
    final identity = ref.watch(identityProvider).asData?.value;
    final sync = ref.watch(cloudSyncProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Journal tools')),
      body: SafeArea(
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Recipes, meal planner and groceries'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const PlannerPage()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Daily journal reminder'),
              subtitle: kIsWeb
                  ? const Text(
                      'Reminders are unavailable in a browser preview.',
                    )
                  : null,
              onTap: () async {
                if (kIsWeb) {
                  notice(context, 'Journal reminders require a mobile device.');
                  return;
                }
                final time = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 19, minute: 0),
                );
                if (time == null || !context.mounted) return;
                await attempt(
                  context,
                  () => JournalReminders().set(time.hour, time.minute),
                  success: 'Daily reminder scheduled',
                );
              },
              trailing: IconButton(
                tooltip: 'Turn off reminder',
                icon: const Icon(Icons.notifications_off_outlined),
                onPressed: () {
                  if (kIsWeb) {
                    notice(
                      context,
                      'Journal reminders require a mobile device.',
                    );
                    return;
                  }
                  attempt(
                    context,
                    () => JournalReminders().set(null, 0),
                    success: 'Reminder turned off',
                  );
                },
              ),
            ),
            for (final csv in [false, true])
              ListTile(
                leading: const Icon(Icons.ios_share),
                title: Text(csv ? 'Export CSV' : 'Share JSON backup'),
                onTap: () => attempt(context, () async {
                  final box = context.findRenderObject() as RenderBox;
                  await backup.share(
                    csv,
                    box.localToGlobal(Offset.zero) & box.size,
                  );
                }),
              ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Restore from JSON'),
              onTap: () => attempt(context, () async {
                final rows = await backup.pick();
                if (rows == null || !context.mounted) return;
                if (!await confirm(
                  context,
                  'Restore ${rows.length} entries?',
                  'New records will be added to this journal. Existing records keep their current values.',
                )) {
                  return;
                }
                final inserted = await repo.restore(rows);
                if (context.mounted) {
                  notice(context, 'Restored $inserted entries');
                }
              }),
            ),
            if (firestoreSyncEnabled && identity?.verified == true)
              ListTile(
                leading: const Icon(Icons.sync),
                title: const Text('Firestore sync'),
                subtitle: Text(
                  sync.error ??
                      (sync.isSyncing
                          ? 'Syncing your profile and journal…'
                          : sync.lastSynced == null
                          ? 'Automatic sync is enabled when online. Offline copy retained.'
                          : 'Synced recently. Offline copy retained.'),
                ),
                onTap: () async {
                  await ref.read(cloudSyncProvider.notifier).syncNow();
                  if (!context.mounted) return;
                  final result = ref.read(cloudSyncProvider);
                  notice(
                    context,
                    result.error ??
                        'Uploaded ${result.pushed} · downloaded ${result.pulled} · conflicts ${result.conflicts}',
                  );
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Clear journal entries'),
              onTap: () async {
                if (!await confirm(
                      context,
                      'Clear this journal?',
                      'Remove food, tracking, planning records and photos from this journal. In a synced account, the next sync sends these deletions.',
                    ) ||
                    !context.mounted) {
                  return;
                }
                await attempt(context, () async {
                  final photos = await repo.watch(kinds: ['photo']).first;
                  await repo.clear();
                  for (final item in photos) {
                    await repo.deletePhotoFile(item.data['path'] as String);
                  }
                }, success: 'Journal cleared');
              },
            ),
          ],
        ),
      ),
    );
  }
}

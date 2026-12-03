import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../../../shared/journal_page.dart';
import '../../../shared/profile_avatar.dart';
import '../../authentication/data/accounts.dart';
import '../../authentication/presentation/account_page.dart';
import '../../nutrition/domain/nutrition.dart';
import '../../profile/presentation/profile_editor.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../tracking/domain/tracking.dart';
import '../../tracking/presentation/journal_tools.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../domain/appearance_repository.dart';
import 'appearance_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = ref.watch(activeOwnerProvider);
    final profile = ref.watch(profileProvider(owner)).asData?.value;
    final identity = ref.watch(identityProvider).asData?.value;
    final streakLabel = ref
        .watch(streakProvider)
        .when(
          data: (days) => '$days-Day Streak',
          loading: () => 'Streak loading',
          error: (_, _) => 'Streak unavailable',
        );
    final name = identity?.displayName?.trim().isNotEmpty == true
        ? identity!.displayName!.trim()
        : profile?.get('name').trim().isNotEmpty == true
        ? profile!.get('name')
        : identity?.email ?? 'Guest journal';
    final unit = profile?.imperial == true ? 'lb' : 'kg';
    final calories = profile?.calories;
    final activity = profile == null
        ? 'Not set'
        : Activity.values
                  .where(
                    (value) =>
                        value.name == profile.get('activity', 'sedentary'),
                  )
                  .firstOrNull
                  ?.label ??
              'Not set';
    void openTools() {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const JournalTools()),
      );
    }

    void editProfile() {
      if (profile == null) return;
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => Consumer(
            builder: (context, ref, _) {
              if (ref.watch(identityProvider).asData == null ||
                  ref.watch(activeOwnerProvider) != owner) {
                return Scaffold(
                  appBar: AppBar(),
                  body: const Center(
                    child: Text('Session changed. Return to your journal.'),
                  ),
                );
              }
              return ProfileEditor(owner, profile, editing: true);
            },
          ),
        ),
      );
    }

    return JournalPage(
      'Profile',
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                ProfileAvatar(
                  radius: 46,
                  photoUrl: identity?.photoUrl,
                  fallbackText: identity?.email ?? name,
                ),
                const SizedBox(height: 12),
                Text(name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 3),
                Text(
                  identity?.email ?? 'Local-first journal',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Badge(
                      icon: Icons.bolt,
                      label: identity == null
                          ? 'Free Tier / Local-First'
                          : 'Account journal',
                    ),
                    _Badge(
                      icon: Icons.local_fire_department,
                      label: streakLabel,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Icon(
                          Icons.auto_awesome,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI meal scans',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Photo-based nutrition analysis is unavailable in this build.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Unavailable',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.track_changes,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Fitness Goals & Targets',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: editProfile,
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Edit Goals'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _GoalValue(
                        label: 'Current Weight',
                        value: profile?.get('weight').isNotEmpty == true
                            ? '${profile!.get('weight')} $unit'
                            : '—',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _GoalValue(
                        label: 'Target Weight',
                        value: profile?.get('targetWeight').isNotEmpty == true
                            ? '${profile!.get('targetWeight')} $unit'
                            : '—',
                        accent: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _KeyValue(label: 'Activity Level', value: activity),
                _KeyValue(
                  label: 'Daily Calorie Goal',
                  value: calories == null ? 'Journal only' : '$calories kcal',
                  accent: true,
                ),
                const SizedBox(height: 10),
                Text(
                  'Macro Split Targets',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 30,
                        child: Container(
                          height: 10,
                          color: FitnessColors.protein,
                        ),
                      ),
                      Expanded(
                        flex: 45,
                        child: Container(
                          height: 10,
                          color: FitnessColors.carbs,
                        ),
                      ),
                      Expanded(
                        flex: 25,
                        child: Container(height: 10, color: FitnessColors.fat),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MacroTarget(
                      label: 'PROTEIN',
                      amount: profile?.number('Protein'),
                      color: FitnessColors.protein,
                    ),
                    const SizedBox(width: 6),
                    _MacroTarget(
                      label: 'CARBS',
                      amount: profile?.number('Carbohydrates'),
                      color: FitnessColors.carbs,
                    ),
                    const SizedBox(width: 6),
                    _MacroTarget(
                      label: 'FAT',
                      amount: profile?.number('Fat'),
                      color: FitnessColors.fat,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.psychology_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AI Features & Quota',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainer,
                    child: const Text('—'),
                  ),
                  title: const Text('Daily AI Scan Limit'),
                  subtitle: const Text(
                    'AI photo scans are not configured for this app.',
                  ),
                  trailing: const Icon(Icons.lock_outline),
                ),
                const Divider(),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Natural-Language Logging'),
                  subtitle: Text(
                    'Device speech and text search work locally; no paid AI provider is enabled.',
                  ),
                  leading: Icon(Icons.edit_note),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  child: Text(
                    'App Settings & Data',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.straighten),
                  title: const Text('Measurement Units'),
                  trailing: Text(profile?.get('units', 'Metric') ?? 'Metric'),
                  onTap: editProfile,
                ),
                ref
                    .watch(appearanceProvider)
                    .when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(16),
                        child: LinearProgressIndicator(),
                      ),
                      error: (_, _) => TextButton(
                        onPressed: () {
                          ref.invalidate(databaseProvider);
                          ref.invalidate(appearanceProvider);
                        },
                        child: const Text('Storage unavailable. Retry'),
                      ),
                      data: (current) => RadioGroup<Appearance>(
                        groupValue: current,
                        onChanged: (next) async {
                          if (next == null) return;
                          try {
                            await ref
                                .read(appearanceProvider.notifier)
                                .save(next);
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Could not save appearance. Try again.',
                                ),
                              ),
                            );
                          }
                        },
                        child: Column(
                          children: [
                            for (final mode in Appearance.values)
                              RadioListTile(
                                value: mode,
                                title: Text(switch (mode) {
                                  Appearance.system => 'Use device theme',
                                  Appearance.light => 'Light',
                                  Appearance.dark => 'Dark',
                                }),
                              ),
                          ],
                        ),
                      ),
                    ),
                ListTile(
                  leading: const Icon(Icons.storage_outlined),
                  title: const Text('Local Database & Backup'),
                  subtitle: const Text('Export CSV · Import Backup'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: openTools,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.favorite_outline),
                title: const Text('Import device health data'),
                subtitle: Text(
                  kIsWeb
                      ? 'Health imports are unavailable in a browser preview.'
                      : 'Manually import recent weight, steps and active energy.',
                ),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  if (kIsWeb) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Health imports are unavailable in a browser preview.',
                        ),
                      ),
                    );
                    return;
                  }
                  try {
                    final result = await ref
                        .read(healthImportProvider)
                        .importRecent();
                    if (!context.mounted) return;
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          result.permissionHandled
                              ? 'Imported ${result.imported} health records.'
                              : 'Health permission was not granted.',
                        ),
                      ),
                    );
                  } catch (_) {
                    if (context.mounted) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Health data is unavailable.'),
                        ),
                      );
                    }
                  }
                },
              ),
              if (ref.watch(accountsProvider).asData?.value != null) ...[
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.account_circle_outlined),
                  title: Text(
                    identity == null ? 'Sign in or register' : 'Manage account',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AccountPage(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: identity == null
              ? openTools
              : () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const AccountPage()),
                ),
          icon: Icon(identity == null ? Icons.grid_view : Icons.logout),
          label: Text(identity == null ? 'Journal tools' : 'Log Out'),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
}

class _GoalValue extends StatelessWidget {
  const _GoalValue({
    required this.label,
    required this.value,
    this.accent = false,
  });
  final String label, value;
  final bool accent;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 3),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: accent ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ],
    ),
  );
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({
    required this.label,
    required this.value,
    this.accent = false,
  });
  final String label, value;
  final bool accent;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: accent ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ],
    ),
  );
}

class _MacroTarget extends StatelessWidget {
  const _MacroTarget({
    required this.label,
    required this.amount,
    required this.color,
  });
  final String label;
  final double? amount;
  final Color color;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            amount == null ? '—' : '${formatAmount(amount!)}g',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

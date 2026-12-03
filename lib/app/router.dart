import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/dashboard/presentation/home_page.dart';
import '../features/settings/presentation/profile_page.dart';
import '../features/tracking/presentation/diary_page.dart';
import '../features/tracking/presentation/progress_page.dart';
import '../features/tracking/presentation/tracking_widgets.dart';
import '../features/tracking/presentation/food_picker.dart';
import '../features/tracking/presentation/tracking_providers.dart';
import '../features/profile/presentation/journal_gate.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => JournalGate(child: JournalShell(shell)),
        branches: [
          for (final (path, page) in <(String, Widget)>[
            ('/home', const HomePage()),
            ('/diary', const DiaryPage()),
            ('/progress', const ProgressPage()),
            ('/profile', const ProfilePage()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => page)],
            ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class JournalShell extends ConsumerWidget {
  const JournalShell(this.shell, {super.key});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: shell,
    bottomNavigationBar: SafeArea(
      top: false,
      child: SizedBox(
        height: 64,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surface.withValues(alpha: 0.9),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Row(
                      children: [
                        _NavigationItem(
                          icon: Icons.home,
                          label: 'Home',
                          selected: shell.currentIndex == 0,
                          onTap: () => shell.goBranch(0),
                        ),
                        _NavigationItem(
                          icon: Icons.menu_book,
                          label: 'Diary',
                          selected: shell.currentIndex == 1,
                          onTap: () => shell.goBranch(1),
                        ),
                        const SizedBox(width: 56),
                        _NavigationItem(
                          icon: Icons.trending_up,
                          label: 'Progress',
                          selected: shell.currentIndex == 2,
                          onTap: () => shell.goBranch(2),
                        ),
                        _NavigationItem(
                          icon: Icons.person,
                          label: 'Profile',
                          selected: shell.currentIndex == 3,
                          onTap: () => shell.goBranch(3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: -18,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: FloatingActionButton(
                    tooltip: 'Add to journal',
                    elevation: 8,
                    shape: const CircleBorder(),
                    onPressed: () => openAdd(context, ref),
                    child: const Icon(Icons.add, size: 28),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
            child: InkWell(
              onTap: onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 10,
                      height: 14 / 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> openAdd(BuildContext context, WidgetRef ref) async {
  final choice = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => const AddSheet(),
  );
  if (choice == null || !context.mounted) return;
  if (choice == 0) {
    await addFood(context, ref);
  } else if (choice == 1) {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeCamera()),
    );
    if (code != null && context.mounted) {
      await addFood(context, ref, query: code);
    }
  } else if (choice == 5) {
    final entry = await ask(context, 'Log from text', {
      'query': 'Example: 150 g white rice',
    });
    if (entry != null && context.mounted) {
      await addFood(context, ref, query: entry['query'] ?? '');
    }
  } else if (choice == 6) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Listening for a food or portion...')),
    );
    try {
      final words = await ref.read(deviceSpeechProvider).listenForFood();
      if (words != null && context.mounted) {
        await addFood(context, ref, query: words);
      }
      if (words == null && context.mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'No speech detected. You can use text search instead.',
            ),
          ),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Voice recognition is unavailable on this device.'),
        ),
      );
    }
  } else if (choice == 7) {
    notice(context, 'Meal photo recognition is not available in this build.');
  } else {
    await logMetric(context, ref, ['water', 'weight', 'exercise'][choice - 2]);
  }
}

class AddSheet extends StatelessWidget {
  const AddSheet({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'QUICK ACTION',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Log to TrackCal',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Choose what you would like to add to your journal.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.surface,
              child: Icon(
                Icons.auto_awesome,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    'Scan Meal with AI',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'UNAVAILABLE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            subtitle: Text(
              'Photo-based nutrition estimates are not available in this build.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.onSecondaryContainer,
            ),
            onTap: () => Navigator.pop(context, 7),
          ),
        ),
        for (final (i, icon, label) in [
          (0, Icons.search, 'Search food'),
          (1, Icons.qr_code_scanner, 'Scan barcode'),
          (2, Icons.water_drop_outlined, 'Log water'),
          (3, Icons.monitor_weight_outlined, 'Log weight'),
          (4, Icons.directions_run, 'Log exercise'),
          (5, Icons.edit_note, 'Log from text'),
          (6, Icons.mic_none, 'Log by voice'),
        ])
          Card(
            color: i == 0
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.surfaceContainerLow,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: CircleAvatar(
                backgroundColor: i == 0
                    ? Theme.of(
                        context,
                      ).colorScheme.onPrimary.withValues(alpha: 0.12)
                    : Theme.of(context).colorScheme.surfaceContainer,
                child: Icon(
                  icon,
                  color: i == 0
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
              title: Text(
                label,
                style: TextStyle(
                  color: i == 0
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: i == 0
                  ? Text(
                      'Browse verified items and brand foods',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary
                            .withValues(alpha: 0.72),
                      ),
                    )
                  : null,
              trailing: Icon(
                Icons.chevron_right,
                color: i == 0
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onTap: () => Navigator.pop(context, i),
            ),
          ),
      ],
    ),
  );
}

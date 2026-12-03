import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/data/accounts.dart';
import '../../authentication/presentation/account_page.dart';
import '../../tracking/data/journal_sync.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../domain/profile.dart';
import 'profile_editor.dart';
import 'profile_providers.dart';

class JournalGate extends ConsumerWidget {
  const JournalGate({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(identityProvider, (previous, next) {
      if (next.asData?.value?.verified == true && firestoreSyncEnabled) {
        ref.read(cloudSyncProvider.notifier).requestSync();
      }
    });
    final cloudSync = ref.watch(cloudSyncProvider);
    final session = ref.watch(identityProvider);
    if (session.value?.verified == true &&
        firestoreSyncEnabled &&
        cloudSync.lastSynced == null &&
        !cloudSync.pending &&
        !cloudSync.isSyncing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          ref.read(cloudSyncProvider.notifier).requestSync();
        }
      });
    }
    if (session.hasError) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not open account services.'),
              TextButton(
                onPressed: () => ref.invalidate(accountsProvider),
                child: const Text('Retry'),
              ),
              FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const AccountPage()),
                ),
                child: const Text('Sign in or create account'),
              ),
            ],
          ),
        ),
      );
    }
    if (!session.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (session.value == null && !ref.watch(offlineOverrideProvider)) {
      final guest = ref.watch(profileProvider('guest'));
      return guest.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => ref.invalidate(profileProvider('guest')),
              child: const Text('Local journal unavailable. Retry'),
            ),
          ),
        ),
        data: (profile) {
          if (profile == null) return const AccountPage();
          if (profile.complete) {
            return KeyedSubtree(key: const ValueKey('guest'), child: child);
          }
          return ProfileEditor('guest', profile, key: const ValueKey('guest'));
        },
      );
    }
    final owner = ref.watch(activeOwnerProvider);
    return ref
        .watch(profileProvider(owner))
        .when(
          error: (_, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => ref.invalidate(profileProvider(owner)),
                child: const Text('Profile storage unavailable. Retry'),
              ),
            ),
          ),
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          data: (profile) {
            if (profile == null &&
                session.value?.verified == true &&
                firestoreSyncEnabled &&
                cloudSync.error == null &&
                (cloudSync.isSyncing || cloudSync.pending)) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (profile?.complete == true) {
              return KeyedSubtree(key: ValueKey(owner), child: child);
            }
            if (profile != null) {
              return ProfileEditor(owner, profile, key: ValueKey(owner));
            }
            return Welcome(owner: owner);
          },
        );
  }
}

class Welcome extends ConsumerStatefulWidget {
  const Welcome({required this.owner, super.key});
  final String owner;
  @override
  ConsumerState<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends ConsumerState<Welcome> {
  String message = '';
  bool saving = false;
  Future<void> start(bool import) async {
    setState(() => saving = true);
    try {
      final repo = ref.read(profileRepositoryProvider);
      if (import) {
        final uid = widget.owner.substring('account/'.length);
        final imported = await repo.importGuest(uid);
        if (imported) {
          ref.read(cloudSyncProvider.notifier).requestSync();
        } else if (mounted) {
          setState(() => message = 'There is no guest data to copy.');
        }
      } else {
        await repo.save(widget.owner, Profile());
        ref.read(cloudSyncProvider.notifier).requestSync();
      }
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Could not open your journal. Try again.');
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.eco_outlined,
                  size: 60,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'Welcome to your journal',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose your preferences and set up a daily goal. Your profile is saved on this device.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: saving ? null : () => start(false),
                  child: Text('Set up account profile'),
                ),
                if (widget.owner.startsWith('account/'))
                  OutlinedButton(
                    onPressed: saving ? null : () => start(true),
                    child: const Text('Copy guest data from this device'),
                  ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AccountPage(),
                    ),
                  ),
                  child: const Text('Manage account'),
                ),
                if (message.isNotEmpty) Text(message),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

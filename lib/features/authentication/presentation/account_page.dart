import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../tracking/data/journal_repository.dart';
import '../../profile/presentation/profile_providers.dart';
import '../data/accounts.dart';

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});
  @override
  ConsumerState<AccountPage> createState() => _AccountState();
}

class _AccountState extends ConsumerState<AccountPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  String mode = 'Sign in', message = '';
  bool consent = false, busy = false, remember = false, showPassword = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() task, {String success = ''}) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = '';
    });
    try {
      await task();
      if (mounted) setState(() => message = success);
    } catch (e) {
      if (mounted) setState(() => message = accountError(e));
    } finally {
      if (mounted) {
        password.clear();
        confirmation.clear();
        setState(() => busy = false);
      }
    }
  }

  void changeMode(String value) {
    setState(() {
      mode = value;
      message = '';
      password.clear();
      confirmation.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final accountState = ref.watch(accountsProvider);
    final service = accountState.asData?.value;
    final identity = ref.watch(identityProvider).asData?.value;
    final isReset = mode == 'Reset password';
    final isRegister = mode == 'Register';

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Icon(
                Icons.eco,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'TrackCal',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                if (accountState.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (accountState.hasError)
                  _AccountError(
                    message:
                        'Could not connect to account services. Check your connection and try again.',
                    onRetry: () => ref.invalidate(accountsProvider),
                  )
                else if (identity != null)
                  _SignedInAccount(
                    identity: identity,
                    service: service,
                    busy: busy,
                    run: run,
                    ref: ref,
                    password: password,
                  )
                else ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withValues(alpha: .3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.eco,
                        size: 40,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    switch (mode) {
                      'Register' => 'Create Your Account',
                      'Reset password' => 'Reset Password',
                      _ => 'Welcome Back to TrackCal',
                    },
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    switch (mode) {
                      'Register' => 'Start building healthy habits today.',
                      'Reset password' =>
                        'Enter your email and we will send reset instructions.',
                      _ =>
                        'Log in to track your meals, macros, and fitness goals',
                    },
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isRegister)
                            _AccountField(
                              controller: name,
                              label: 'Full Name',
                              hint: 'Alex Morgan',
                              icon: Icons.person_outline,
                              enabled: !busy,
                            ),
                          _AccountField(
                            controller: email,
                            label: 'Email Address',
                            hint: 'name@example.com',
                            icon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            enabled: !busy,
                          ),
                          if (!isReset) ...[
                            _AccountField(
                              controller: password,
                              label: 'Password',
                              hint: isRegister
                                  ? 'At least 8 characters'
                                  : '••••••••',
                              icon: Icons.lock_outline,
                              obscureText: !showPassword,
                              enabled: !busy,
                              suffix: IconButton(
                                tooltip: showPassword
                                    ? 'Hide password'
                                    : 'Show password',
                                onPressed: () => setState(
                                  () => showPassword = !showPassword,
                                ),
                                icon: Icon(
                                  showPassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                              ),
                            ),
                            if (isRegister)
                              _AccountField(
                                controller: confirmation,
                                label: 'Confirm Password',
                                hint: 'Re-enter your password',
                                icon: Icons.lock_outline,
                                obscureText: !showPassword,
                                enabled: !busy,
                              ),
                          ],
                          if (!isReset && !isRegister) ...[
                            Row(
                              children: [
                                Checkbox(
                                  value: remember,
                                  onChanged: busy
                                      ? null
                                      : (value) => setState(
                                          () => remember = value ?? false,
                                        ),
                                ),
                                const Expanded(
                                  child: Text(
                                    'Remember this device for 30 days',
                                  ),
                                ),
                                TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => changeMode('Reset password'),
                                  child: const Text('Forgot Password?'),
                                ),
                              ],
                            ),
                          ],
                          if (isRegister) ...[
                            const Text(
                              'Your journal stays on this device. Account details are processed by Firebase Authentication.',
                            ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'I agree to the Terms of Service and Privacy Policy.',
                              ),
                              value: consent,
                              onChanged: busy
                                  ? null
                                  : (value) => setState(
                                      () => consent = value ?? false,
                                    ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed:
                                busy ||
                                    service == null ||
                                    (isRegister && !consent)
                                ? null
                                : () {
                                    final address = email.text.trim();
                                    if (!address.contains('@') ||
                                        (isRegister &&
                                            (name.text.trim().isEmpty ||
                                                password.text.length < 8 ||
                                                password.text !=
                                                    confirmation.text)) ||
                                        (!isReset && password.text.isEmpty)) {
                                      setState(
                                        () => message =
                                            isRegister &&
                                                password.text !=
                                                    confirmation.text
                                            ? 'Passwords do not match.'
                                            : 'Enter the requested details and check the password.',
                                      );
                                      return;
                                    }
                                    run(
                                      () => switch (mode) {
                                        'Sign in' => service.login(
                                          address,
                                          password.text,
                                        ),
                                        'Register' => service.register(
                                          address,
                                          password.text,
                                        ),
                                        _ => service.reset(address),
                                      },
                                      success: isReset
                                          ? 'If the account exists, check your email for reset instructions.'
                                          : '',
                                    );
                                  },
                            child: Text(switch (mode) {
                              'Register' => 'Create Account',
                              'Reset password' => 'Send Reset Instructions',
                              _ => 'Sign In',
                            }),
                          ),
                          if (!isReset) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Row(
                                children: [
                                  Expanded(child: Divider()),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text('Or continue with'),
                                  ),
                                  Expanded(child: Divider()),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: busy || service == null
                                  ? null
                                  : () => run(service.google),
                              icon: const Icon(Icons.g_mobiledata, size: 24),
                              label: const Text('Continue with Google'),
                            ),
                            if (!isRegister)
                              OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => ref
                                          .read(
                                            offlineOverrideProvider.notifier,
                                          )
                                          .useGuest(),
                                icon: const Icon(Icons.visibility_outlined),
                                label: const Text(
                                  'Continue as Guest (Offline Mode)',
                                ),
                              ),
                          ],
                          if (message.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (isReset)
                    Center(
                      child: TextButton(
                        onPressed: busy ? null : () => changeMode('Sign in'),
                        child: const Text('Back to Sign In'),
                      ),
                    )
                  else
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          Text(
                            isRegister
                                ? 'Already have an account? '
                                : "Don't have an account? ",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => changeMode(
                                    isRegister ? 'Sign in' : 'Register',
                                  ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 0),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(isRegister ? 'Sign In' : 'Sign Up'),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 14,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Encrypted & secure nutrition journal',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (busy) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountField extends StatelessWidget {
  const _AccountField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.enabled,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
  });

  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final bool enabled, obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      obscureText: obscureText,
      autocorrect: false,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
      ),
    ),
  );
}

class _AccountError extends StatelessWidget {
  const _AccountError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(message),
      TextButton(onPressed: onRetry, child: const Text('Retry')),
      OutlinedButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Continue as Guest (Offline Mode)'),
      ),
    ],
  );
}

class _SignedInAccount extends StatelessWidget {
  const _SignedInAccount({
    required this.identity,
    required this.service,
    required this.busy,
    required this.run,
    required this.ref,
    required this.password,
  });
  final Identity identity;
  final Accounts? service;
  final bool busy;
  final Future<void> Function(Future<void> Function(), {String success}) run;
  final WidgetRef ref;
  final TextEditingController password;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        identity.email ?? 'Signed in',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      if (!identity.verified) ...[
        TextButton(
          onPressed: busy || service == null
              ? null
              : () => run(service!.verify, success: 'Verification email sent.'),
          child: const Text('Send verification email'),
        ),
        TextButton(
          onPressed: busy || service == null
              ? null
              : () => run(service!.refresh),
          child: const Text('Check verification'),
        ),
      ],
      FilledButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Continue to journal'),
      ),
      OutlinedButton(
        onPressed: busy || service == null ? null : () => run(service!.logout),
        child: const Text('Sign out'),
      ),
      TextButton(
        onPressed: busy || service == null
            ? null
            : () async {
                var removeProfile = true;
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => StatefulBuilder(
                    builder: (ctx, update) => AlertDialog(
                      title: const Text('Delete this account?'),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'This permanently removes your sign-in. Guest data stays on this device.',
                            ),
                            if (identity.password)
                              TextField(
                                controller: password,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Confirm password',
                                ),
                              ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Also erase the account profile on this device',
                              ),
                              value: removeProfile,
                              onChanged: (value) =>
                                  update(() => removeProfile = value ?? true),
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete account'),
                        ),
                      ],
                    ),
                  ),
                );
                if (confirmed != true || !context.mounted) {
                  password.clear();
                  return;
                }
                final repo = ref.read(profileRepositoryProvider);
                await run(() async {
                  await service!.delete(password.text);
                  if (removeProfile) {
                    final journal = JournalRepository(
                      repo.db,
                      'account/${identity.uid}',
                    );
                    await journal.erase();
                    await repo.remove('account/${identity.uid}');
                  }
                }, success: 'Account deleted.');
              },
        child: const Text('Delete account'),
      ),
    ],
  );
}

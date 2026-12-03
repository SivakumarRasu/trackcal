import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../tracking/data/journal_sync.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

typedef Identity = ({
  String uid,
  String? email,
  String? displayName,
  String? photoUrl,
  bool verified,
  bool password,
});

abstract interface class Accounts {
  Stream<Identity?> get identities;
  Future<void> login(String email, String password);
  Future<void> register(String email, String password);
  Future<void> google();
  Future<void> reset(String email);
  Future<void> verify();
  Future<void> refresh();
  Future<void> logout();
  Future<void> delete(String password);
}

class FirebaseAccounts implements Accounts {
  FirebaseAccounts(this.auth);
  final FirebaseAuth auth;
  Future<void>? _googleInit;
  static Future<Accounts?> open() async {
    const emulator = String.fromEnvironment('AUTH_EMULATOR_HOST');
    if (emulator.isNotEmpty && !kDebugMode) {
      throw StateError('Debug emulator only');
    }
    final app = emulator.isEmpty
        ? Firebase.apps.isNotEmpty
              ? Firebase.app()
              : await Firebase.initializeApp()
        : await Firebase.initializeApp(demoProjectId: 'demo-nutritrack');
    if (emulator.isEmpty && const bool.fromEnvironment('ENABLE_APP_CHECK')) {
      await FirebaseAppCheck.instanceFor(app: app).activate(
        providerAndroid: const AndroidPlayIntegrityProvider(),
        providerApple: const AppleAppAttestProvider(),
      );
    }
    if (emulator.isNotEmpty) {
      FirebaseFirestore.instanceFor(
        app: app,
      ).useFirestoreEmulator(emulator, 8080, automaticHostMapping: false);
    }
    final auth = FirebaseAuth.instanceFor(app: app);
    if (emulator.isNotEmpty) {
      await auth.useAuthEmulator(emulator, 9099, automaticHostMapping: false);
    }
    return FirebaseAccounts(auth);
  }

  @override
  Stream<Identity?> get identities => auth.userChanges().map(
    (u) => u == null
        ? null
        : (
            uid: u.uid,
            email: u.email,
            displayName: u.displayName,
            photoUrl: u.photoURL,
            verified: u.emailVerified,
            password: u.providerData.any((p) => p.providerId == 'password'),
          ),
  );
  @override
  Future<void> login(String email, String password) =>
      auth.signInWithEmailAndPassword(email: email, password: password);
  @override
  Future<void> register(String email, String password) async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user!.sendEmailVerification();
  }

  Future<OAuthCredential> _googleCredential() async {
    const client = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
    await (_googleInit ??= GoogleSignIn.instance.initialize(
      serverClientId: client.isEmpty ? null : client,
    ));
    final account = await GoogleSignIn.instance.authenticate();
    return GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
  }

  @override
  Future<void> google() async {
    await auth.signInWithCredential(await _googleCredential());
  }

  @override
  Future<void> reset(String email) => auth.sendPasswordResetEmail(email: email);
  @override
  Future<void> verify() => auth.currentUser!.sendEmailVerification();
  @override
  Future<void> refresh() => auth.currentUser!.reload();
  @override
  Future<void> logout() => auth.signOut();
  @override
  Future<void> delete(String password) async {
    final user = auth.currentUser!;
    final credential = user.providerData.any((p) => p.providerId == 'password')
        ? EmailAuthProvider.credential(email: user.email!, password: password)
        : await _googleCredential();
    await user.reauthenticateWithCredential(credential);
    if (firestoreSyncEnabled) {
      await JournalSync.deleteCloud(user.uid, auth.app);
    }
    await user.delete();
  }
}

class OfflineOverride extends Notifier<bool> {
  @override
  bool build() => false;
  void useGuest() => state = true;
}

final offlineOverrideProvider = NotifierProvider<OfflineOverride, bool>(
  OfflineOverride.new,
);
final accountsProvider = FutureProvider<Accounts?>(
  (ref) => ref.watch(offlineOverrideProvider) ? null : FirebaseAccounts.open(),
);
final identityProvider = StreamProvider<Identity?>((ref) async* {
  final accounts = await ref.watch(accountsProvider.future);
  if (accounts == null) {
    yield null;
    return;
  }
  yield* accounts.identities;
});

String accountError(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-email' => 'Check the email address.',
      'weak-password' => 'Choose a stronger password.',
      'email-already-in-use' => 'Try signing in or resetting your password.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Check your email and password and try again.',
      'network-request-failed' => 'Check your connection and try again.',
      'too-many-requests' => 'Too many attempts. Try again later.',
      'requires-recent-login' => 'Sign in again before deleting the account.',
      _ => 'Account request could not be completed. Try again.',
    };
  }
  return 'Account request could not be completed. Try again.';
}

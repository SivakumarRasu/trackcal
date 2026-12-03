import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/authentication/data/accounts.dart';

class AuthenticationService {
  AuthenticationService(this.accounts);
  final Future<Accounts?> accounts;
  Stream<String?> watchUserId() async* {
    final service = await accounts;
    if (service == null) {
      yield null;
      return;
    }
    yield* service.identities.map((id) => id?.uid);
  }
}

abstract interface class SyncService {
  Future<SyncResult> synchronize();
}

enum SyncResult { unavailable, completed, retryLater }

class LocalOnlyServices implements SyncService {
  const LocalOnlyServices();
  @override
  Future<SyncResult> synchronize() async => SyncResult.unavailable;
}

final authenticationProvider = Provider<AuthenticationService>(
  (ref) => AuthenticationService(ref.watch(accountsProvider.future)),
);
final syncProvider = Provider<SyncService>((_) => const LocalOnlyServices());

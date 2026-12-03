import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/data/accounts.dart';
import '../../settings/presentation/appearance_controller.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';

final activeOwnerProvider = Provider<String>((ref) {
  final identity = ref.watch(identityProvider).requireValue;
  return identity == null ? 'guest' : 'account/${identity.uid}';
});

final profileRepositoryProvider = Provider(
  (ref) => ProfileRepository(ref.watch(databaseProvider)),
);
final profileProvider = StreamProvider.family<Profile?, String>(
  (ref, owner) => ref.watch(profileRepositoryProvider).watch(owner),
);

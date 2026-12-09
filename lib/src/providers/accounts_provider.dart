import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/providers/current_account_user_id_provider.dart';

final accountsProvider = StateProvider<List<ServerAccount>>((ref) => const []);

final profilesProvider = StateProvider<List<Profile>>((ref) => const []);

final activeProfileIdProvider = Provider<String?>((ref) {
  final active = ref.watch(activeAccountKeyProvider);
  if (active == null) return null;
  final account = ref
      .watch(accountsProvider)
      .firstWhereOrNull((account) => account.key == active);
  final profileId = account?.profileId;
  return profileId == null || profileId.isEmpty ? null : profileId;
});

final activeProfileAccountsProvider = Provider<List<ServerAccount>>((ref) {
  final profileId = ref.watch(activeProfileIdProvider);
  final accounts = ref.watch(accountsProvider);
  if (profileId == null) return accounts;
  return [
    for (final account in accounts)
      if (account.profileId == profileId) account,
  ];
});

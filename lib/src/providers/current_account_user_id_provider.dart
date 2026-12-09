import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

final currentAccountUserIdProvider = StateProvider<String?>((ref) => null);

final activeAccountKeyProvider = Provider<AccountKey?>((ref) {
  final serverId = ref.watch(currentServerIdProvider);
  final userId = ref.watch(currentAccountUserIdProvider);
  if (serverId == null || serverId.isEmpty) return null;
  if (userId == null || userId.isEmpty) return null;
  return (serverId: serverId, userId: userId);
});

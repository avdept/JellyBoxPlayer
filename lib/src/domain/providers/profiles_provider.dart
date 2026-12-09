import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/media_server_backends.dart';
import 'package:jplayer/src/data/backend/server_session.dart';
import 'package:jplayer/src/data/providers/dio_provider.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';

final ProviderFamily<String?, ServerAccount> profileImageUrlProvider =
    Provider.family<String?, ServerAccount>(
      (ref, account) =>
          authenticatorFor(
            account.serverType,
            dio: ref.watch(dioProvider),
          ).userImageUrl(
            serverUrl: account.url,
            userId: account.userId,
          ),
    );

final AutoDisposeFutureProviderFamily<List<PublicUser>, String>
publicUsersProvider = FutureProvider.autoDispose
    .family<List<PublicUser>, String>((ref, serverId) async {
      final accounts = ref.watch(accountsProvider);
      final server = accounts.firstWhereOrNull(
        (account) => account.serverId == serverId,
      );
      if (server == null) return const [];
      try {
        final users = await authenticatorFor(
          server.serverType,
          dio: ref.read(dioProvider),
        ).publicUsers(serverUrl: server.url);
        return [
          for (final user in users)
            if (!accounts.any(
              (account) =>
                  account.isFor(serverId, user.id) && !account.needsReauth,
            ))
              user,
        ];
      } on Object catch (error) {
        debugPrint('[Profiles] listing users on $serverId failed: $error');
        return const [];
      }
    });

List<ServerAccount> profileServers(List<ServerAccount> accounts) {
  final servers = <String, ServerAccount>{};
  for (final account in accounts) {
    servers.putIfAbsent(account.serverId, () => account);
  }
  return servers.values.toList();
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';

export 'package:jplayer/src/data/services/server_probe_service.dart'
    show ServerIdentity, ServerProbeService, ServerType;

final serverProbeServiceProvider = Provider<ServerProbeService>(
  (ref) => ServerProbeService(),
);

enum AddressCheck { sameServer, unreachable, differentServer }

class ServerAddressActions {
  const ServerAddressActions(this._ref);

  final Ref _ref;

  Future<AddressCheck> check(String url) async {
    final identity = await _ref.read(serverProbeServiceProvider).probe(url);
    if (identity == null) return AddressCheck.unreachable;
    return await _answersAsCurrentServer(url, identity)
        ? AddressCheck.sameServer
        : AddressCheck.differentServer;
  }

  Future<bool> _answersAsCurrentServer(
    String url,
    ServerIdentity identity,
  ) async {
    final serverType = _ref.read(currentServerTypeProvider);
    if (serverType != null && identity.serverType != serverType) return false;
    final id = identity.serverId;
    if (id != null && id.isNotEmpty) {
      final serverId = _ref.read(currentServerIdProvider);
      return serverId == null || id == serverId;
    }
    final status = await _ref.read(authProvider.notifier).sessionStatusAt(url);
    return status != SessionStatus.invalid;
  }
}

final serverAddressActionsProvider = Provider<ServerAddressActions>(
  ServerAddressActions.new,
);

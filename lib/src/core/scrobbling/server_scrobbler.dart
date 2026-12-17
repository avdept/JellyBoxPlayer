import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/scrobbling/listen.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/providers/current_account_user_id_provider.dart';

final serverScrobblerAvailabilityProvider = Provider<ScrobblerAvailability>((
  ref,
) {
  final signedIn = ref.watch(
    currentUserProvider.select((user) => user != null),
  );
  final submits = ref.watch(
    serverCapabilitiesProvider.select((c) => c.playSubmissions),
  );
  return signedIn && submits
      ? ScrobblerAvailability.enabled
      : ScrobblerAvailability.disabled;
});

class ServerScrobbler implements Scrobbler {
  ServerScrobbler(this._container);

  static const serviceId = 'media-server';

  final ProviderContainer _container;

  @override
  String get id => serviceId;

  @override
  int get maxBatchSize => 50;

  @override
  ProviderListenable<ScrobblerAvailability> get availability =>
      serverScrobblerAvailabilityProvider;

  @override
  Future<void> updateNowPlaying(Listen listen) async {}

  @override
  Future<void> scrobble(List<Listen> listens) async {
    final account = Listen.accountOf(_container.read(activeAccountKeyProvider));
    final plays = [
      for (final listen in listens)
        if (listen.account == null || listen.account == account)
          (itemId: listen.song.id, playedAt: listen.listenedAt),
    ];
    if (plays.isEmpty) return;
    try {
      await _container.read(mediaServerClientProvider).submitPlays(plays);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw ScrobbleException(
        'media server refused the plays: ${error.message}',
        failure: switch (status) {
          404 => ScrobbleFailure.rejected,
          _ => ScrobbleFailure.unavailable,
        },
        statusCode: status,
      );
    }
  }

  @override
  void onUnauthorized() {}
}

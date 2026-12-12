import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_payload.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_service.dart';
import 'package:jplayer/src/core/scrobbling/listen.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';

class ListenBrainzScrobbler implements Scrobbler {
  ListenBrainzScrobbler(
    this._container, {
    required String clientVersion,
    ListenBrainzClient? client,
    this.service = ListenBrainzService.listenBrainz,
  }) : _clientVersion = clientVersion,
       _client = client ?? ListenBrainzClient();

  final ListenBrainzService service;
  final ProviderContainer _container;
  final ListenBrainzClient _client;
  final String _clientVersion;

  @override
  String get id => service.id;

  @override
  int get maxBatchSize => service.maxBatchSize;

  @override
  ProviderListenable<ScrobblerAvailability> get availability =>
      _accountProvider.select(availabilityFor);

  StateNotifierProvider<ListenBrainzAccountNotifier, ListenBrainzAccount>
  get _accountProvider => listenBrainzAccountProviderFor(service);

  static ScrobblerAvailability availabilityFor(ListenBrainzAccount account) =>
      switch (account.status) {
        ListenBrainzStatus.connected => ScrobblerAvailability.enabled,
        ListenBrainzStatus.tokenRejected => ScrobblerAvailability.suspended,
        _ => ScrobblerAvailability.disabled,
      };

  @override
  Future<void> updateNowPlaying(Listen listen) =>
      _submit(ListenType.playingNow, [
        listenBrainzPayload(
          listen,
          clientVersion: _clientVersion,
          withTimestamp: false,
        ),
      ]);

  @override
  Future<void> scrobble(List<Listen> listens) => _submit(
    listens.length == 1 ? ListenType.single : ListenType.import,
    [
      for (final listen in listens)
        listenBrainzPayload(listen, clientVersion: _clientVersion),
    ],
  );

  @override
  void onUnauthorized() =>
      _container.read(_accountProvider.notifier).markTokenRejected();

  Future<void> _submit(
    String listenType,
    List<Map<String, Object?>> payload,
  ) async {
    final account = _container.read(_accountProvider);
    final token = account.token;
    if (!account.isConnected || token == null) {
      throw ScrobbleException('${service.name} is not connected');
    }
    try {
      await _client.submitListens(
        token: token,
        listenType: listenType,
        payload: payload,
        apiUrl: account.apiUrl,
      );
    } on ScrobbleException catch (error) {
      if (error.isUnauthorized && !service.rejectsKey(error.message)) {
        throw ScrobbleException(error.message, statusCode: error.statusCode);
      }
      rethrow;
    }
  }
}

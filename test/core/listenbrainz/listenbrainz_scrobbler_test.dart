import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_scrobbler.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_service.dart';
import 'package:jplayer/src/core/scrobbling/listen.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';

import '../../provider_container.dart';

class _StubAccount extends ListenBrainzAccountNotifier {
  _StubAccount(super.ref, ListenBrainzAccount initial) : super(restore: false) {
    state = initial;
  }
}

class _Submission {
  const _Submission(this.token, this.listenType, this.payload, this.apiUrl);

  final String token;
  final String listenType;
  final List<Map<String, Object?>> payload;
  final String apiUrl;
}

class _FakeClient extends ListenBrainzClient {
  final submissions = <_Submission>[];
  ScrobbleException? failure;

  @override
  Future<void> submitListens({
    required String token,
    required String listenType,
    required List<Map<String, Object?>> payload,
    String apiUrl = ListenBrainzClient.defaultApiUrl,
  }) async {
    submissions.add(_Submission(token, listenType, payload, apiUrl));
    if (failure case final error?) throw error;
  }
}

void main() {
  const connected = ListenBrainzAccount(
    status: ListenBrainzStatus.connected,
    userName: 'alex',
    token: 'secret',
  );
  final listen = Listen(
    song: const LibraryItem(
      id: 'song',
      name: 'Sour Times',
      kind: ItemKind.song,
      albumArtist: 'Portishead',
    ),
    listenedAt: DateTime.utc(2026, 9, 20, 12),
  );

  late ProviderContainer container;
  late _FakeClient client;
  late ListenBrainzScrobbler scrobbler;

  void build(ListenBrainzAccount initial) {
    container = createProviderContainer(
      overrides: [
        listenBrainzAccountProvider.overrideWith(
          (ref) => _StubAccount(ref, initial),
        ),
      ],
    );
    client = _FakeClient();
    scrobbler = ListenBrainzScrobbler(
      container,
      clientVersion: '2.0',
      client: client,
    );
  }

  test('maps account status onto availability', () {
    build(connected);
    expect(
      container.read(scrobbler.availability),
      ScrobblerAvailability.enabled,
    );
    container.read(listenBrainzAccountProvider.notifier).markTokenRejected();
    expect(
      container.read(scrobbler.availability),
      ScrobblerAvailability.suspended,
    );
    expect(
      ListenBrainzScrobbler.availabilityFor(
        const ListenBrainzAccount(status: ListenBrainzStatus.loading),
      ),
      ScrobblerAvailability.disabled,
    );
  });

  test('sends now playing without a timestamp using the account', () async {
    build(connected);
    await scrobbler.updateNowPlaying(listen);

    final sent = client.submissions.single;
    expect(sent.token, 'secret');
    expect(sent.listenType, ListenType.playingNow);
    expect(sent.payload.single.containsKey('listened_at'), isFalse);
    final info =
        (sent.payload.single['track_metadata']! as Map)['additional_info']
            as Map;
    expect(info['submission_client_version'], '2.0');
  });

  test('scrobbles one listen as single and several as import', () async {
    build(connected);
    await scrobbler.scrobble([listen]);
    await scrobbler.scrobble([listen, listen]);

    expect(client.submissions[0].listenType, ListenType.single);
    expect(client.submissions[0].payload.single['listened_at'], 1789905600);
    expect(client.submissions[1].listenType, ListenType.import);
    expect(client.submissions[1].payload, hasLength(2));
  });

  test('submits to the account API URL', () async {
    build(
      const ListenBrainzAccount(
        status: ListenBrainzStatus.connected,
        userName: 'alex',
        token: 'secret',
        apiUrl: 'https://lb.example.com',
      ),
    );
    await scrobbler.scrobble([listen]);

    expect(client.submissions.single.apiUrl, 'https://lb.example.com');
  });

  test('refuses to submit without a connected account', () async {
    build(const ListenBrainzAccount(status: ListenBrainzStatus.disconnected));
    await expectLater(
      scrobbler.updateNowPlaying(listen),
      throwsA(
        isA<ScrobbleException>().having(
          (e) => e.failure,
          'failure',
          ScrobbleFailure.unavailable,
        ),
      ),
    );
    expect(client.submissions, isEmpty);
  });

  test('onUnauthorized marks the token rejected', () {
    build(connected);
    scrobbler.onUnauthorized();
    expect(
      container.read(listenBrainzAccountProvider).status,
      ListenBrainzStatus.tokenRejected,
    );
  });

  test('Koito uses its own account and queue', () async {
    final koito = createProviderContainer(
      overrides: [
        listenBrainzAccountProvider.overrideWith(
          (ref) => _StubAccount(ref, connected),
        ),
        koitoAccountProvider.overrideWith(
          (ref) => _StubAccount(
            ref,
            const ListenBrainzAccount(
              status: ListenBrainzStatus.connected,
              userName: 'alex',
              token: 'koito-key',
              apiUrl: 'https://koito.home/apis/listenbrainz',
            ),
          ),
        ),
      ],
    );
    final koitoClient = _FakeClient();
    final koitoScrobbler = ListenBrainzScrobbler(
      koito,
      clientVersion: '2.0',
      client: koitoClient,
      service: ListenBrainzService.koito,
    );

    expect(koitoScrobbler.id, 'koito');
    await koitoScrobbler.scrobble([listen]);
    final sent = koitoClient.submissions.single;
    expect(sent.token, 'koito-key');
    expect(sent.apiUrl, 'https://koito.home/apis/listenbrainz');

    koitoScrobbler.onUnauthorized();
    expect(
      koito.read(koitoAccountProvider).status,
      ListenBrainzStatus.tokenRejected,
    );
    expect(
      koito.read(listenBrainzAccountProvider).status,
      ListenBrainzStatus.connected,
    );
  });

  ListenBrainzScrobbler rockskyScrobbler(_FakeClient client) =>
      ListenBrainzScrobbler(
        createProviderContainer(
          overrides: [
            rockskyAccountProvider.overrideWith(
              (ref) => _StubAccount(
                ref,
                const ListenBrainzAccount(
                  status: ListenBrainzStatus.connected,
                  userName: 'alex.bsky.social',
                  token: 'rocksky-key',
                  apiUrl: 'https://audioscrobbler.rocksky.app',
                ),
              ),
            ),
          ],
        ),
        clientVersion: '2.0',
        client: client,
        service: ListenBrainzService.rocksky,
      );

  test('Rocksky submits one single listen at a time', () async {
    final rocksky = rockskyScrobbler(client = _FakeClient());

    expect(rocksky.maxBatchSize, 1);
    await rocksky.scrobble([listen]);
    final sent = client.submissions.single;
    expect(sent.listenType, ListenType.single);
    expect(sent.token, 'rocksky-key');
    expect(sent.apiUrl, 'https://audioscrobbler.rocksky.app');
  });

  group('Rocksky 401', () {
    Future<ScrobbleException> failureFor(String message) async {
      final rocksky = rockskyScrobbler(
        client = _FakeClient()
          ..failure = ScrobbleException.fromStatus(401, message),
      );
      try {
        await rocksky.scrobble([listen]);
      } on ScrobbleException catch (error) {
        return error;
      }
      fail('expected a ScrobbleException');
    }

    test('an unknown key is unauthorized', () async {
      final error = await failureFor('Invalid token: Invalid token');
      expect(error.isUnauthorized, isTrue);
    });

    test('an expired Bluesky session is unauthorized', () async {
      final error = await failureFor(
        'Invalid token: ATProto session expired, please logout and login '
        'in https://rocksky.app and try again',
      );
      expect(error.isUnauthorized, isTrue);
    });

    test('a failed profile check is retried', () async {
      final error = await failureFor(
        'Invalid token: HTTP status server error (502 Bad Gateway) for url '
        '(https://api.rocksky.app/xrpc/app.rocksky.actor.getProfile)',
      );
      expect(error.isUnauthorized, isFalse);
      expect(error.failure, ScrobbleFailure.unavailable);
      expect(error.statusCode, 401);
    });

    test('a 401 without a body is unauthorized', () async {
      final error = await failureFor('Request failed');
      expect(error.isUnauthorized, isTrue);
    });
  });

  test('other services treat every 401 as unauthorized', () async {
    build(connected);
    client.failure = ScrobbleException.fromStatus(
      401,
      'Invalid token: HTTP status server error',
    );
    await expectLater(
      scrobbler.scrobble([listen]),
      throwsA(
        isA<ScrobbleException>().having(
          (e) => e.isUnauthorized,
          'isUnauthorized',
          isTrue,
        ),
      ),
    );
  });
}

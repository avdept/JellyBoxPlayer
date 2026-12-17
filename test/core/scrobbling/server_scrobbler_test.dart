import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/scrobbling/listen.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:jplayer/src/core/scrobbling/server_scrobbler.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playback_report.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/account/server_account.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/providers/current_account_user_id_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';

class _MockMediaServerClient extends Mock implements MediaServerClient {}

void main() {
  setUpAll(() => registerFallbackValue(<SubmittedPlay>[]));

  const song = LibraryItem(id: 'song-1', name: 'Song', kind: ItemKind.song);
  const other = LibraryItem(id: 'song-2', name: 'Other', kind: ItemKind.song);
  final listenedAt = DateTime.utc(2026, 12, 17, 10);
  const account = (serverId: 'server-1', userId: 'user-1');
  final accountTag = Listen.accountOf(account);

  late _MockMediaServerClient client;

  setUp(() {
    client = _MockMediaServerClient();
    when(() => client.submitPlays(any())).thenAnswer((_) async {});
  });

  ScrobblerAvailability availabilityWith({
    required bool signedIn,
    required bool submits,
  }) {
    final container = createProviderContainer(
      overrides: [
        currentUserProvider.overrideWith(
          (_) => signedIn ? const User(userId: 'user-1', token: 't') : null,
        ),
        serverCapabilitiesProvider.overrideWithValue(
          MediaServerCapabilities(playSubmissions: submits),
        ),
      ],
    );
    return container.read(ServerScrobbler(container).availability);
  }

  test('- is enabled only for a signed-in server that takes plays', () {
    expect(
      availabilityWith(signedIn: true, submits: true),
      ScrobblerAvailability.enabled,
    );
    expect(
      availabilityWith(signedIn: true, submits: false),
      ScrobblerAvailability.disabled,
    );
    expect(
      availabilityWith(signedIn: false, submits: true),
      ScrobblerAvailability.disabled,
    );
  });

  ServerScrobbler scrobblerFor(AccountKey? activeAccount) {
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWithValue(client),
        activeAccountKeyProvider.overrideWithValue(activeAccount),
      ],
    );
    return ServerScrobbler(container);
  }

  test(
    '- submits the listens of the active account with their times',
    () async {
      await scrobblerFor(account).scrobble([
        Listen(song: song, listenedAt: listenedAt, account: accountTag),
        Listen(
          song: other,
          listenedAt: listenedAt.add(const Duration(minutes: 4)),
          account: 'server-2/user-1',
        ),
      ]);

      final plays =
          verify(() => client.submitPlays(captureAny())).captured.single
              as List<SubmittedPlay>;
      expect(plays, [(itemId: 'song-1', playedAt: listenedAt)]);
    },
  );

  test(
    '- sends nothing when every listen belongs to another account',
    () async {
      await scrobblerFor(account).scrobble([
        Listen(song: song, listenedAt: listenedAt, account: 'server-2/user-1'),
      ]);

      verifyNever(() => client.submitPlays(any()));
    },
  );

  test('- an unknown song is dropped, a failed request is retried', () async {
    DioException failure(int? status) => DioException(
      requestOptions: RequestOptions(),
      response: status == null
          ? null
          : Response<void>(
              requestOptions: RequestOptions(),
              statusCode: status,
            ),
    );
    final listens = [
      Listen(song: song, listenedAt: listenedAt, account: accountTag),
    ];

    when(() => client.submitPlays(any())).thenThrow(failure(404));
    await expectLater(
      scrobblerFor(account).scrobble(listens),
      throwsA(
        isA<ScrobbleException>().having((e) => e.isRejected, 'rejected', true),
      ),
    );

    when(() => client.submitPlays(any())).thenThrow(failure(null));
    await expectLater(
      scrobblerFor(account).scrobble(listens),
      throwsA(
        isA<ScrobbleException>().having(
          (e) => e.failure,
          'failure',
          ScrobbleFailure.unavailable,
        ),
      ),
    );
  });
}

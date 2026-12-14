import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/car/car_content.dart';
import 'package:jplayer/src/core/siri/siri_handler.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:mocktail/mocktail.dart';

import '../car/car_test_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  (CarTestEnv, SiriHandler) build({
    bool signedIn = true,
    PlaybackState? playback,
  }) {
    final env = CarTestEnv(signedIn: signedIn, playback: playback);
    return (env, SiriHandler(env.container, CarContent(env.container)));
  }

  test('- plays the item Siri resolved, shuffled when asked', () async {
    final (env, siri) = build();
    env.stubSearch(
      songs: [
        song('s1'),
        song('s2').copyWith(albumArtist: 'Radiohead'),
      ],
    );

    final resolved = await siri.handle(
      const MethodCall('resolve', {
        'name': 'Creep',
        'artist': 'Radiohead',
        'focus': 'song',
      }),
    );
    expect(resolved, containsPair('status', 'done'));
    expect(resolved, containsPair('id', 's2'));

    final played = await siri.handle(
      MethodCall('play', {
        'type': resolved['type'],
        'id': resolved['id'],
        'context': resolved['context'],
        'shuffle': true,
      }),
    );

    expect(played, {'status': 'done'});
    final call = verify(
      () => env.playbackNotifier.play(
        captureAny(),
        captureAny(),
        any(),
        sourceId: any(named: 'sourceId'),
      ),
    ).captured;
    expect((call[0] as LibraryItem).id, 's2');
    expect((call[1] as List<LibraryItem>).map((s) => s.id), ['s1', 's2']);
    verify(() => env.playbackNotifier.setShuffle(enabled: true)).called(1);
  });

  test('- a bare "play" resumes the current queue', () async {
    final (env, siri) = build(playback: playbackState([song('s1')], 0));

    final resolved = await siri.handle(const MethodCall('resolve', <String, Object?>{}));
    expect(resolved, containsPair('type', 'resume'));

    await siri.handle(const MethodCall('play', {'type': 'resume'}));

    verify(() => env.playbackNotifier.resume()).called(1);
    verifyNever(() => env.client.searchSongs(any()));
  });

  test('- asks to sign in when there is no user', () async {
    final (_, siri) = build(signedIn: false);

    expect(
      await siri.handle(const MethodCall('resolve', {'name': 'Creep'})),
      {'status': 'signedOut'},
    );
  });
}

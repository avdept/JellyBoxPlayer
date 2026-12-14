import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/car/car_content.dart';
import 'package:jplayer/src/core/car/voice_requests.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';
import 'package:mocktail/mocktail.dart';

import 'car_test_fixtures.dart';

class MockDownloadSync extends Mock implements DownloadSync {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockDownloadSync downloadSync;

  (CarTestEnv, VoiceRequests) build({
    bool offline = false,
    List<GeneratedPlaylist> mixes = const [],
    List<DownloadedAlbum> downloads = const [],
    PlaybackState? playback,
  }) {
    downloadSync = MockDownloadSync();
    final env = CarTestEnv(
      offline: offline,
      mixes: mixes,
      downloads: downloads,
      playback: playback,
      overrides: [downloadSyncProvider.overrideWithValue(downloadSync)],
    );
    return (env, VoiceRequests(env.container, CarContent(env.container)));
  }

  group('play', () {
    test('- a mix or liked list is found by name without a search', () async {
      const mix = GeneratedPlaylist(
        item: LibraryItem(
          id: 'mix-1',
          name: 'Rock Mix',
          kind: ItemKind.playlist,
        ),
        coverSongs: [],
      );
      final (env, voice) = build(mixes: [mix]);
      await env.container.read(todaysPlaylistsProvider.future);

      final result = await voice.play(
        const VoiceQuery(name: 'rock mix', focus: VoiceFocus.playlist),
      );

      expect(result, VoiceResult.done);
      verify(() => env.setPlayback.playGeneratedPlaylist(mix.item)).called(1);
      verifyNever(() => env.client.searchSongs(any()));
    });

    test('- a song request prefers the named artist', () async {
      final (env, voice) = build();
      env.stubSearch(
        songs: [
          song('s1'),
          song('s2').copyWith(albumArtist: 'Radiohead'),
        ],
      );

      await voice.play(
        const VoiceQuery(
          name: 'Creep',
          artist: 'radiohead',
          focus: VoiceFocus.song,
        ),
      );

      final played = verify(
        () => env.playbackNotifier.play(
          captureAny(),
          any(),
          any(),
          sourceId: any(named: 'sourceId'),
        ),
      ).captured;
      expect((played.single as LibraryItem).id, 's2');
    });

    test('- an album request picks the album by that artist', () async {
      final (env, voice) = build();
      env.stubSearch(
        albums: [
          album('a1', artist: 'Other'),
          album('a2', artist: 'Radiohead'),
        ],
      );

      await voice.play(
        const VoiceQuery(
          name: 'OK Computer',
          artist: 'Radiohead',
          focus: VoiceFocus.album,
        ),
      );

      verify(
        () => env.setPlayback.playAlbum(album('a2', artist: 'Radiohead')),
      ).called(1);
    });

    test('- falls back to downloads when the server finds nothing', () async {
      final (env, voice) = build(
        offline: true,
        downloads: [
          DownloadedAlbum(
            item: album('d1'),
            sizeInBytes: 1,
            downloadDate: DateTime(2026),
          ),
        ],
      );
      env.stubSearch();

      final result = await voice.play(const VoiceQuery(name: 'album D1'));

      expect(result, VoiceResult.done);
      verify(() => env.setPlayback.playAlbum(album('d1'))).called(1);
    });

    test('- reports nothing found instead of playing something', () async {
      final (env, voice) = build();
      env.stubSearch();

      expect(
        await voice.play(const VoiceQuery(name: 'nothing like this')),
        VoiceResult.notFound,
      );
      verifyNever(
        () => env.playbackNotifier.play(
          any(),
          any(),
          any(),
          sourceId: any(named: 'sourceId'),
        ),
      );
    });

    test('- shuffle is turned on after the new queue starts', () async {
      final (env, voice) = build();
      env.stubSearch(albums: [album('a1')]);

      await voice.play(const VoiceQuery(name: 'Album a1'), shuffle: true);

      verifyInOrder([
        () => env.setPlayback.playAlbum(album('a1')),
        () => env.playbackNotifier.setShuffle(enabled: true),
      ]);
    });
  });

  group('like', () {
    test('- liking a liked song keeps it liked', () async {
      final liked = song(
        's1',
      ).copyWith(userData: const PlaybackUserData(isFavorite: true));
      final (env, voice) = build(playback: playbackState([liked], 0));

      expect(await voice.setLiked(liked: true), VoiceResult.done);
      verify(() => env.client.setFavorite('s1', favorite: true)).called(1);
    });

    test('- needs a current song', () async {
      final (env, voice) = build();

      expect(await voice.setLiked(liked: true), VoiceResult.nothingPlaying);
      verifyNever(
        () => env.client.setFavorite(any(), favorite: any(named: 'favorite')),
      );
    });
  });

  group('add to playlist', () {
    test('- adds the current song to the playlist named', () async {
      final (env, voice) = build(playback: playbackState([song('s1')], 0));
      env.stubPlaylists([
        playlist('p0'),
        const LibraryItem(
          id: 'p1',
          name: "Gym 'n' Run",
          kind: ItemKind.playlist,
        ),
      ]);
      when(
        () => env.client.addPlaylistItems(
          playlistId: any(named: 'playlistId'),
          itemIds: any(named: 'itemIds'),
        ),
      ).thenAnswer((_) async {});

      expect(await voice.addCurrentSong('gym n run'), VoiceResult.done);
      verify(
        () => env.client.addPlaylistItems(playlistId: 'p1', itemIds: ['s1']),
      ).called(1);
      verify(() => downloadSync.syncPlaylist('p1')).called(1);
    });

    test('- an unknown playlist adds nothing', () async {
      final (env, voice) = build(playback: playbackState([song('s1')], 0));
      env.stubPlaylists([playlist('p0')]);

      expect(await voice.addCurrentSong('road trip'), VoiceResult.notFound);
      verifyNever(
        () => env.client.addPlaylistItems(
          playlistId: any(named: 'playlistId'),
          itemIds: any(named: 'itemIds'),
        ),
      );
    });
  });
}

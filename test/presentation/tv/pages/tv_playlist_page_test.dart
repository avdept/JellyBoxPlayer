import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/tv/pages/tv_playlist_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../app_wrapper.dart';
import '../../../provider_container.dart';

class _FakePlayback extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  _FakePlayback(super.state);
}

class _FakeSongs extends Fake implements PlaylistSongsSource {
  _FakeSongs(this.songs);

  final List<LibraryItem> songs;

  @override
  Future<List<LibraryItem>> songsOf(String playlistId) async => songs;
}

const _playlist = LibraryItem(
  id: 'liked',
  name: 'Liked songs',
  kind: ItemKind.playlist,
);

void main() {
  final songs = [
    for (var i = 1; i <= 8; i++)
      LibraryItem(id: '$i', name: 'Track $i', kind: ItemKind.song),
  ];

  setUpAll(() {
    registerFallbackValue(_playlist);
    registerFallbackValue(<LibraryItem>[]);
  });

  testWidgets('TvPlaylistPage - Shuffle plays the songs in a new order', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final playback = _FakePlayback(
      const PlaybackState(
        album: null,
        songs: [],
        status: PlaybackStatus.stopped,
        position: Duration.zero,
        cacheProgress: Duration.zero,
        shuffleEnabled: true,
      ),
    );
    when(
      () =>
          playback.play(any(), any(), any(), sourceId: any(named: 'sourceId')),
    ).thenAnswer((_) async {});
    when(
      () => playback.setShuffle(enabled: any(named: 'enabled')),
    ).thenAnswer((_) async {});
    final container = createProviderContainer(
      overrides: [
        playbackProvider.overrideWith((_) => playback),
        setPlaybackProvider.overrideWith(
          (ref) => SetPlaybackNotifier(ref, random: Random(7)),
        ),
        playlistSongsSourceProvider.overrideWithValue(_FakeSongs(songs)),
      ],
    );

    await tester.pumpWidget(
      createTestApp(
        providerContainer: container,
        home: const Scaffold(
          body: TvPlaylistPage(
            playlist: _playlist,
            source: TvPlaylistSource.likedSongs,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shuffle'));
    await tester.pumpAndSettle();

    final call = verify(
      () => playback.play(
        captureAny(),
        captureAny(),
        _playlist,
        sourceId: _playlist.id,
      ),
    )..called(1);
    final first = call.captured[0] as LibraryItem;
    final queue = call.captured[1] as List<LibraryItem>;
    expect(first, queue.first);
    expect(first, isNot(songs.first));
    expect(queue.map((s) => s.id).toSet(), songs.map((s) => s.id).toSet());
    expect(queue, hasLength(songs.length));
    verify(() => playback.adoptShuffle(enabled: false)).called(1);
    verifyNever(() => playback.setShuffle(enabled: any(named: 'enabled')));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/classic_skin.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/tv/tv_skin.dart';

void main() {
  const album = LibraryItem(id: 'a', name: 'A', kind: ItemKind.album);
  const artist = LibraryItem(id: 'r', name: 'R', kind: ItemKind.artist);
  const playlist = LibraryItem(id: 'p', name: 'P', kind: ItemKind.playlist);
  const genre = LibraryItem(id: 'g', name: 'G', kind: ItemKind.genre);

  group('Destination.forItem', () {
    test('maps library kinds to their pages', () {
      expect(Destination.forItem(album), isA<AlbumDestination>());
      expect(Destination.forItem(artist), isA<ArtistDestination>());
      expect(Destination.forItem(playlist), isA<PlaylistDestination>());
      expect(Destination.forItem(genre), isA<GenreDestination>());
      expect(
        Destination.forItem(
          const LibraryItem(id: 's', name: 'S', kind: ItemKind.song),
        ),
        isA<AlbumDestination>(),
      );
    });

    test('sends app-made playlists to their own pages', () {
      LibraryItem made(String id) =>
          LibraryItem(id: id, name: 'x', kind: ItemKind.playlist);
      expect(
        Destination.forItem(made(EphemeralPlaylistId.likedSongs('u'))),
        isA<FavouriteSongsDestination>(),
      );
      expect(
        Destination.forItem(made('${EphemeralPlaylistId.onRepeatPrefix}u')),
        isA<OnRepeatDestination>(),
      );
      expect(
        Destination.forItem(made('${EphemeralPlaylistId.instantMixPrefix}1')),
        isA<InstantMixDestination>(),
      );
    });
  });

  group('what a skin can open', () {
    const setup = <Destination>[
      ProfilesDestination(),
      LibraryPickerDestination(),
      LoginDestination(),
      AddServerDestination(),
    ];

    test('setup pages open in every skin', () {
      for (final skin in const [ClassicSkin(), TvSkin()]) {
        for (final destination in setup) {
          expect(skin.navigator.canOpen(destination), isTrue);
        }
      }
    });

    test('tv has settings but not its sections, and no downloads', () {
      const navigator = TvNavigator();
      expect(navigator.canOpen(const SettingsDestination()), isTrue);
      expect(
        navigator.canOpen(const SettingsDestination(section: 'playback')),
        isFalse,
      );
      expect(navigator.canOpen(const DownloadsDestination()), isFalse);
      expect(navigator.canOpen(const FavouritesDestination()), isFalse);
      expect(navigator.canOpen(const PlaylistDestination(playlist)), isTrue);
    });

    test('classic opens everything', () {
      const navigator = ClassicNavigator();
      expect(navigator.canOpen(const DownloadsDestination()), isTrue);
      expect(navigator.canOpen(const FavouritesDestination()), isTrue);
      expect(
        navigator.canOpen(const SettingsDestination(section: 'playback')),
        isTrue,
      );
    });
  });
}

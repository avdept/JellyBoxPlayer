import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/home_sections.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';

void main() {
  const album = LibraryItem(id: 'a1', name: 'Album', kind: ItemKind.album);
  const artist = LibraryItem(id: 'r1', name: 'Artist', kind: ItemKind.artist);
  const playlist = LibraryItem(
    id: 'p1',
    name: 'Playlist',
    kind: ItemKind.playlist,
  );
  final liked = UserPlaylist.likedSongs.itemFor('u1');
  final onRepeat = UserPlaylist.onRepeat.itemFor('u1');

  test('album shelves open the album', () {
    for (final section in [
      HomeSectionId.recentlyAdded,
      HomeSectionId.recentReleases,
      HomeSectionId.frequentlyPlayed,
    ]) {
      expect(homeDestination(section, album), isA<AlbumDestination>());
    }
  });

  test('a made for you card opens the generated playlist', () {
    expect(
      homeDestination(HomeSectionId.madeForYou, playlist),
      isA<GeneratedPlaylistDestination>(),
    );
  });

  test('liked songs and on repeat open their own pages', () {
    expect(
      homeDestination(HomeSectionId.playlists, liked),
      isA<FavouriteSongsDestination>(),
    );
    expect(
      homeDestination(HomeSectionId.playlists, onRepeat),
      isA<OnRepeatDestination>(),
    );
    expect(
      homeDestination(HomeSectionId.playlists, playlist),
      isA<PlaylistDestination>(),
    );
  });

  test('a favourite opens by its kind', () {
    expect(
      homeDestination(HomeSectionId.favourites, playlist),
      isA<PlaylistDestination>(),
    );
    expect(
      homeDestination(HomeSectionId.favourites, album),
      isA<AlbumDestination>(),
    );
  });

  test('jump back in opens artists, playlists and albums', () {
    expect(
      homeDestination(HomeSectionId.jumpBackIn, artist),
      isA<ArtistDestination>(),
    );
    expect(
      homeDestination(HomeSectionId.jumpBackIn, liked),
      isA<FavouriteSongsDestination>(),
    );
    expect(
      homeDestination(HomeSectionId.jumpBackIn, album),
      isA<AlbumDestination>(),
    );
  });
}

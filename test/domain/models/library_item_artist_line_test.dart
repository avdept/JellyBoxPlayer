import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  const album = LibraryItem(
    id: 'album',
    name: 'Album',
    kind: ItemKind.album,
    albumArtist: 'Various Artists',
    albumArtists: [ArtistRef(id: 'va', name: 'Various Artists')],
    artists: [
      ArtistRef(id: 'a', name: 'Artist A'),
      ArtistRef(id: 'b', name: 'Artist B'),
    ],
  );

  test('artist display shows the track artists', () {
    expect(album.artistLine(ArtistDisplay.artist), 'Artist A, Artist B');
    expect(album.artistRefs(ArtistDisplay.artist).map((a) => a.id), [
      'a',
      'b',
    ]);
  });

  test('album artist display shows the album artist tag', () {
    expect(album.artistLine(ArtistDisplay.albumArtist), 'Various Artists');
    expect(album.artistRefs(ArtistDisplay.albumArtist).map((a) => a.id), [
      'va',
    ]);
  });

  test('each display falls back to the other when its field is empty', () {
    const onlyAlbumArtist = LibraryItem(
      id: 'x',
      name: 'X',
      kind: ItemKind.album,
      albumArtist: 'Solo',
      albumArtists: [ArtistRef(id: 's', name: 'Solo')],
    );
    const onlyArtists = LibraryItem(
      id: 'y',
      name: 'Y',
      kind: ItemKind.song,
      artists: [ArtistRef(id: 'a', name: 'Artist A')],
    );
    expect(onlyAlbumArtist.artistLine(ArtistDisplay.artist), 'Solo');
    expect(onlyArtists.artistLine(ArtistDisplay.albumArtist), 'Artist A');
    expect(onlyArtists.artistRefs(ArtistDisplay.albumArtist).single.id, 'a');
  });
}

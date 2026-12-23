import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/playlist_adding.dart';

LibraryItem _song(String id) =>
    LibraryItem(id: id, name: id, kind: ItemKind.song);

void main() {
  test('only songs the playlist does not hold yet are added, once each', () {
    final missing = songsMissingFrom(
      {'a', 'c'},
      [
        [_song('a'), _song('b')],
        [_song('b'), _song('c'), _song('d')],
      ],
    );

    expect([for (final song in missing) song.id], ['b', 'd']);
  });

  test('nothing is missing when the playlist holds every song', () {
    expect(
      songsMissingFrom(
        {'a', 'b'},
        [
          [_song('a'), _song('b')],
        ],
      ),
      isEmpty,
    );
  });

  test('read-only playlists and the playlist itself are not offered', () {
    const own = LibraryItem(id: 'p1', name: 'Own', kind: ItemKind.playlist);
    const other = LibraryItem(id: 'p2', name: 'Other', kind: ItemKind.playlist);
    const locked = LibraryItem(
      id: 'p3',
      name: 'Locked',
      kind: ItemKind.playlist,
      readOnly: true,
    );

    expect(
      [
        for (final list in playlistsToAddTo([own, other, locked], own)) list.id,
      ],
      ['p2'],
    );
  });
}

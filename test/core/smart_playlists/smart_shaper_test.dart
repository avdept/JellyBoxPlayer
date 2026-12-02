import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_matcher.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/smart_shaper.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  final context = MatchContext(now: DateTime.utc(2026, 12, 2));

  LibraryItem song(
    String id, {
    String artist = 'a1',
    String album = 'al1',
    int plays = 0,
    int? year,
    int minutes = 4,
  }) => LibraryItem(
    id: id,
    name: id,
    kind: ItemKind.song,
    albumId: album,
    artists: [ArtistRef(id: artist, name: artist)],
    productionYear: year,
    duration: Duration(minutes: minutes),
    userData: PlaybackUserData(playCount: plays),
  );

  final songs = [for (var i = 0; i < 40; i++) song('s$i', artist: 'a${i % 8}')];

  List<String> ids(List<LibraryItem> items) => [for (final s in items) s.id];

  test('random order is fixed by the seed, whatever the input order', () {
    final first = shapeSongs(
      songs,
      const SmartRules(),
      seed: 7,
      context: context,
    );
    final again = shapeSongs(
      songs.reversed,
      const SmartRules(),
      seed: 7,
      context: context,
    );
    final other = shapeSongs(
      songs,
      const SmartRules(),
      seed: 8,
      context: context,
    );

    expect(ids(again), ids(first));
    expect(ids(other), isNot(ids(first)));
    expect(ids(first).toSet(), ids(songs).toSet());
  });

  test('a field sort puts songs without the value last either way', () {
    final pool = [
      song('old', year: 1970),
      song('none'),
      song('new', year: 2020),
    ];

    expect(
      ids(
        shapeSongs(
          pool,
          const SmartRules(
            sort: SmartSort(SmartSortField.year, descending: true),
          ),
          seed: 0,
          context: context,
        ),
      ),
      ['new', 'old', 'none'],
    );
    expect(
      ids(
        shapeSongs(
          pool,
          const SmartRules(sort: SmartSort(SmartSortField.year)),
          seed: 0,
          context: context,
        ),
      ),
      ['old', 'new', 'none'],
    );
  });

  test('per-artist cap skips extra songs and keeps filling the limit', () {
    final pool = [
      song('a', plays: 9),
      song('b', plays: 8),
      song('c', plays: 7),
      song('d', artist: 'a2', plays: 6),
      song('e', artist: 'a3', plays: 5),
    ];

    expect(
      ids(
        shapeSongs(
          pool,
          const SmartRules(
            sort: SmartSort(SmartSortField.playCount, descending: true),
            maxPerArtist: 2,
            maxSongs: 3,
          ),
          seed: 0,
          context: context,
        ),
      ),
      ['a', 'b', 'd'],
    );
  });

  test('a minute limit stops before the song that would go over', () {
    final pool = [
      song('a', plays: 3, minutes: 30),
      song('b', plays: 2, minutes: 25),
      song('c', plays: 1, minutes: 5),
    ];

    expect(
      ids(
        shapeSongs(
          pool,
          const SmartRules(
            sort: SmartSort(SmartSortField.playCount, descending: true),
            maxMinutes: 50,
          ),
          seed: 0,
          context: context,
        ),
      ),
      ['a'],
    );
  });
}

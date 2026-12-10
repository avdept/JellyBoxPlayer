import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_matcher.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  final now = DateTime.utc(2026, 12, 2, 12);
  final context = MatchContext(now: now);
  const month = RulePeriod(1, PeriodUnit.months);

  LibraryItem song(
    String id, {
    List<ArtistRef> artists = const [],
    List<String> genres = const [],
    String? codec,
    int? year,
    PlaybackUserData userData = const PlaybackUserData(),
    DateTime? dateAdded,
  }) => LibraryItem(
    id: id,
    name: 'Song $id',
    kind: ItemKind.song,
    artists: artists,
    genres: genres,
    productionYear: year,
    dateAdded: dateAdded,
    audioSources: [if (codec != null) AudioSourceInfo(codec: codec)],
    userData: userData,
  );

  SmartRule rule(
    SmartField field,
    RuleOperator operator, {
    String? text,
    List<RuleRef> refs = const [],
    num? number,
    num? upper,
    RulePeriod? period,
  }) => SmartRule(
    field: field,
    operator: operator,
    text: text,
    refs: refs,
    number: number,
    upper: upper,
    period: period,
  );

  test('picked artists match by id, typed text matches by name', () {
    final track = song(
      's1',
      artists: const [ArtistRef(id: 'a1', name: 'Massive Attack')],
    );

    expect(
      matchesRule(
        track,
        rule(
          SmartField.artist,
          RuleOperator.isAnyOf,
          refs: const [RuleRef(id: 'a1', name: 'Renamed')],
        ),
        context,
      ),
      isTrue,
    );
    expect(
      matchesRule(
        track,
        rule(SmartField.artist, RuleOperator.contains, text: 'massive'),
        context,
      ),
      isTrue,
    );
    expect(
      matchesRule(
        track,
        rule(
          SmartField.artist,
          RuleOperator.isNoneOf,
          refs: const [RuleRef(id: 'a1', name: 'Massive Attack')],
        ),
        context,
      ),
      isFalse,
    );
  });

  test('genres match by name whatever the case or genre id', () {
    final track = song('s1', genres: const ['Trip-Hop']);

    expect(
      matchesRule(
        track,
        rule(
          SmartField.genre,
          RuleOperator.isAnyOf,
          refs: const [RuleRef(id: 'jf-genre-9', name: 'trip-hop')],
        ),
        context,
      ),
      isTrue,
    );
    expect(
      matchesRule(
        song('s2'),
        rule(SmartField.genre, RuleOperator.isEmpty),
        context,
      ),
      isTrue,
    );
  });

  test('codec compares the first audio source, lower case', () {
    expect(
      matchesRule(
        song('s1', codec: 'FLAC'),
        rule(
          SmartField.codec,
          RuleOperator.isAnyOf,
          refs: const [RuleRef(id: 'flac', name: 'FLAC')],
        ),
        context,
      ),
      isTrue,
    );
  });

  test('numbers compare, and a missing year only matches "is empty"', () {
    final between = rule(
      SmartField.year,
      RuleOperator.between,
      number: 1990,
      upper: 1999,
    );
    expect(matchesRule(song('s1', year: 1994), between, context), isTrue);
    expect(matchesRule(song('s2', year: 2001), between, context), isFalse);
    expect(matchesRule(song('s3'), between, context), isFalse);
    expect(
      matchesRule(
        song('s3'),
        rule(SmartField.year, RuleOperator.isEmpty),
        context,
      ),
      isTrue,
    );
  });

  test('last played uses the newer of the server date and local history', () {
    final track = song(
      's1',
      userData: PlaybackUserData(
        played: true,
        playCount: 4,
        lastPlayed: now.subtract(const Duration(days: 90)),
      ),
    );
    final playedThisWeek = rule(
      SmartField.lastPlayed,
      RuleOperator.inLast,
      period: const RulePeriod(1, PeriodUnit.weeks),
    );

    expect(matchesRule(track, playedThisWeek, context), isFalse);
    expect(
      matchesRule(
        track,
        playedThisWeek,
        MatchContext(
          now: now,
          signals: {
            's1': SongSignal(
              lastPlayed: now.subtract(const Duration(days: 2)),
            ),
          },
        ),
      ),
      isTrue,
    );
  });

  test(
    '"not played in" includes songs never played; "never" excludes played',
    () {
      final notThisMonth = rule(
        SmartField.lastPlayed,
        RuleOperator.notInLast,
        period: month,
      );
      final never = rule(SmartField.lastPlayed, RuleOperator.isEmpty);
      final fresh = song('s1');
      final playedNoDate = song(
        's2',
        userData: const PlaybackUserData(played: true, playCount: 1),
      );

      expect(matchesRule(fresh, notThisMonth, context), isTrue);
      expect(matchesRule(fresh, never, context), isTrue);
      expect(matchesRule(playedNoDate, notThisMonth, context), isTrue);
      expect(matchesRule(playedNoDate, never, context), isFalse);
    },
  );

  test('plays in a window come from local signals', () {
    final heavy = rule(
      SmartField.recentPlays,
      RuleOperator.greaterThan,
      number: 2,
      period: month,
    );
    final signals = MatchContext(
      now: now,
      signals: {
        's1': SongSignal(plays: {month: 5}),
        's2': SongSignal(plays: {month: 1}),
      },
    );

    expect(matchesRule(song('s1'), heavy, signals), isTrue);
    expect(matchesRule(song('s2'), heavy, signals), isFalse);
    expect(matchesRule(song('s3'), heavy, signals), isFalse);
  });

  test('playlist rules read the membership sets', () {
    final inMix = rule(
      SmartField.playlist,
      RuleOperator.isNoneOf,
      refs: const [RuleRef(id: 'p1', name: 'Mix')],
    );
    final members = MatchContext(
      now: now,
      playlists: {
        'p1': {'s1'},
      },
    );

    expect(matchesRule(song('s1'), inMix, members), isFalse);
    expect(matchesRule(song('s2'), inMix, members), isTrue);
  });

  test('all / any groups combine one level deep', () {
    final tree = RuleGroup(
      children: [
        rule(
          SmartField.genre,
          RuleOperator.isAnyOf,
          refs: const [RuleRef(id: 'rock', name: 'Rock')],
        ),
        RuleGroup(
          match: RuleMatch.any,
          children: [
            rule(SmartField.favourite, RuleOperator.isTrue),
            rule(
              SmartField.dateAdded,
              RuleOperator.inLast,
              period: const RulePeriod(7, PeriodUnit.days),
            ),
          ],
        ),
      ],
    );

    expect(
      matchesNode(
        song(
          's1',
          genres: const ['Rock'],
          userData: const PlaybackUserData(isFavorite: true),
        ),
        tree,
        context,
      ),
      isTrue,
    );
    expect(
      matchesNode(
        song(
          's2',
          genres: const ['Rock'],
          dateAdded: now.subtract(const Duration(days: 2)),
        ),
        tree,
        context,
      ),
      isTrue,
    );
    expect(
      matchesNode(song('s3', genres: const ['Rock']), tree, context),
      isFalse,
    );
    expect(
      matchesNode(
        song('s4', userData: const PlaybackUserData(isFavorite: true)),
        tree,
        context,
      ),
      isFalse,
    );
  });

  test('album rating reads the rating of the song album', () {
    final rated = MatchContext(now: now, albumRatings: const {'al1': 4});
    const inRated = LibraryItem(
      id: 'in',
      name: 'In',
      kind: ItemKind.song,
      albumId: 'al1',
    );
    const elsewhere = LibraryItem(
      id: 'out',
      name: 'Out',
      kind: ItemKind.song,
      albumId: 'al2',
    );
    final atLeastFour = rule(
      SmartField.albumRating,
      RuleOperator.greaterThan,
      number: 3,
    );
    final empty = rule(SmartField.albumRating, RuleOperator.isEmpty);

    expect(matchesRule(inRated, atLeastFour, rated), isTrue);
    expect(matchesRule(elsewhere, atLeastFour, rated), isFalse);
    expect(matchesRule(elsewhere, empty, rated), isTrue);
    expect(matchesRule(inRated, empty, rated), isFalse);
  });

  test('artist rating uses the best rated artist of the song', () {
    final rated = MatchContext(
      now: now,
      artistRatings: const {'a1': 2, 'a2': 5},
    );
    const duet = LibraryItem(
      id: 'duet',
      name: 'Duet',
      kind: ItemKind.song,
      artists: [ArtistRef(id: 'a1', name: 'One')],
      albumArtists: [ArtistRef(id: 'a2', name: 'Two')],
    );
    final solo = song(
      'solo',
      artists: const [ArtistRef(id: 'a1', name: 'One')],
    );
    final unrated = song(
      'unrated',
      artists: const [ArtistRef(id: 'a3', name: 'Three')],
    );
    final atLeastFour = rule(
      SmartField.artistRating,
      RuleOperator.greaterThan,
      number: 3,
    );
    final empty = rule(SmartField.artistRating, RuleOperator.isEmpty);

    expect(matchesRule(duet, atLeastFour, rated), isTrue);
    expect(matchesRule(solo, atLeastFour, rated), isFalse);
    expect(matchesRule(unrated, atLeastFour, rated), isFalse);
    expect(matchesRule(unrated, empty, rated), isTrue);
    expect(matchesRule(solo, empty, rated), isFalse);
  });
}

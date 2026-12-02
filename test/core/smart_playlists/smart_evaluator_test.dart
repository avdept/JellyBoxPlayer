import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/domain/models/models.dart';

class _FakeCatalog implements SongCatalog {
  _FakeCatalog(this.pages, {this.truncateLast = false});

  final List<List<LibraryItem>> pages;
  final bool truncateLast;
  final requested = <SmartRules>[];

  @override
  Stream<CatalogPage> candidates(
    SmartRules rules, {
    required CatalogBudget budget,
  }) async* {
    requested.add(rules);
    var scanned = 0;
    for (final (i, page) in pages.indexed) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      scanned += page.length;
      yield CatalogPage(
        songs: page,
        scanned: scanned,
        truncated: truncateLast && i == pages.length - 1,
      );
    }
  }
}

class _FakeSignals implements SongSignals {
  _FakeSignals(this.signals);

  final Map<String, SongSignal> signals;
  Set<RulePeriod>? askedWindows;

  @override
  Future<Map<String, SongSignal>> of(
    Iterable<String> songIds, {
    required Set<RulePeriod> windows,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    askedWindows = windows;
    final ids = songIds.toSet();
    return {
      for (final entry in signals.entries)
        if (ids.contains(entry.key)) entry.key: entry.value,
    };
  }

  @override
  Future<List<String>> playedIn(
    RulePeriod window, {
    required int minPlays,
    required int limit,
  }) async => const [];
}

class _FakePlaylists implements PlaylistMembership {
  _FakePlaylists(this.playlists);

  final Map<String, List<LibraryItem>> playlists;

  @override
  Future<List<LibraryItem>> songsOf(String playlistId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return playlists[playlistId] ?? const [];
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 2, 9);
  const month = RulePeriod(1, PeriodUnit.months);

  LibraryItem song(String id, {List<String> genres = const ['Rock']}) =>
      LibraryItem(
        id: id,
        name: id,
        kind: ItemKind.song,
        genres: genres,
        duration: const Duration(minutes: 3),
      );

  SmartEvaluator evaluator(
    SongCatalog catalog, {
    Map<String, SongSignal> signals = const {},
    Map<String, List<LibraryItem>> playlists = const {},
  }) => SmartEvaluator(
    catalog: catalog,
    signals: _FakeSignals(signals),
    playlists: _FakePlaylists(playlists),
    now: () => now,
  );

  const rock = SmartRule(
    field: SmartField.genre,
    operator: RuleOperator.isAnyOf,
    refs: [RuleRef(id: 'g1', name: 'Rock')],
  );

  test(
    'filters an over-fetched pool, drops duplicates and non-songs',
    () async {
      final catalog = _FakeCatalog([
        [
          song('s1'),
          song('s2', genres: const ['Jazz']),
        ],
        [
          song('s1'),
          song('s3'),
          const LibraryItem(id: 'al1', name: 'Album', kind: ItemKind.album),
        ],
      ]);
      final progress = <int>[];

      final result = await evaluator(catalog).evaluate(
        const SmartRules(
          root: RuleGroup(children: [rock]),
          sort: SmartSort(SmartSortField.title),
        ),
        seed: 1,
        onProgress: (p) => progress.add(p.candidates),
      );

      expect(result.songs.map((s) => s.id), ['s1', 's3']);
      expect(result.matched, 2);
      expect(result.scanned, 5);
      expect(result.truncated, isFalse);
      expect(result.evaluatedAt, now);
      expect(progress, [2, 3]);
    },
  );

  test('local plays and playlist membership feed the rules', () async {
    final signals = _FakeSignals({
      's1': SongSignal(plays: {month: 4}),
      's2': SongSignal(plays: {month: 1}),
    });
    final result =
        await SmartEvaluator(
          catalog: _FakeCatalog([
            [song('s1'), song('s2'), song('s3')],
          ]),
          signals: signals,
          playlists: _FakePlaylists({
            'p1': [song('s1')],
          }),
          now: () => now,
        ).evaluate(
          const SmartRules(
            root: RuleGroup(
              match: RuleMatch.any,
              children: [
                SmartRule(
                  field: SmartField.recentPlays,
                  operator: RuleOperator.greaterThan,
                  number: 3,
                  period: month,
                ),
                SmartRule(
                  field: SmartField.playlist,
                  operator: RuleOperator.isAnyOf,
                  refs: [RuleRef(id: 'p1', name: 'Mix')],
                ),
              ],
            ),
            sort: SmartSort(
              SmartSortField.recentPlays,
              descending: true,
              window: month,
            ),
          ),
          seed: 1,
        );

    expect(result.songs.map((s) => s.id), ['s1']);
    expect(signals.askedWindows, {month});
  });

  test(
    'a budget cut is reported so the page can say the rule is too broad',
    () async {
      final result = await evaluator(
        _FakeCatalog([
          [song('s1')],
        ], truncateLast: true),
      ).evaluate(const SmartRules(), seed: 1);

      expect(result.truncated, isTrue);
    },
  );

  test('incomplete rules are refused before any server call', () async {
    final catalog = _FakeCatalog([]);

    await expectLater(
      evaluator(catalog).evaluate(
        const SmartRules(
          root: RuleGroup(
            children: [
              SmartRule(
                field: SmartField.genre,
                operator: RuleOperator.isAnyOf,
              ),
            ],
          ),
        ),
        seed: 1,
      ),
      throwsA(isA<InvalidSmartRules>()),
    );
    expect(catalog.requested, isEmpty);
  });
}

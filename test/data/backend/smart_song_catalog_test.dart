import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/smart_song_catalog.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:mocktail/mocktail.dart';

class _MockClient extends Mock implements MediaServerClient {}

class _NoSignals implements SongSignals {
  List<String> played = const [];

  @override
  Future<Map<String, SongSignal>> of(
    Iterable<String> songIds, {
    required Set<RulePeriod> windows,
  }) async => const {};

  @override
  Future<List<String>> playedIn(
    RulePeriod window, {
    required int minPlays,
    required int limit,
  }) async => played;
}

void main() {
  final now = DateTime.utc(2026, 12, 2);
  late _MockClient client;
  late _NoSignals signals;

  setUpAll(() => registerFallbackValue(const LibraryQuery()));

  setUp(() {
    client = _MockClient();
    signals = _NoSignals();
    when(() => client.capabilities).thenReturn(
      const MediaServerCapabilities(
        songScanSorts: {ItemSort.dateCreated, ItemSort.datePlayed},
        songArtistFilter: true,
        songPlayedFilter: true,
      ),
    );
  });

  ServerSongCatalog catalog({int pageSize = 3}) => ServerSongCatalog(
    client,
    signals: signals,
    playlists: ServerPlaylistMembership(client),
    libraryId: 'lib-1',
    pageSize: pageSize,
    now: () => now,
  );

  LibraryItem song(String id, {DateTime? added}) => LibraryItem(
    id: id,
    name: id,
    kind: ItemKind.song,
    dateAdded: added,
  );

  LibraryPage page(List<LibraryItem> items) => LibraryPage(items: items);

  Future<List<String>> ids(Stream<CatalogPage> pages) async => [
    for (final p in await pages.toList()) ...p.songs.map((s) => s.id),
  ];

  test('a picked genre pages that genre until a short page', () async {
    final starts = <int>[];
    when(() => client.getSongsOfSet(any())).thenAnswer((call) async {
      final query = call.positionalArguments.single as LibraryQuery;
      starts.add(query.startIndex);
      expect(query.genreIds, ['g1']);
      expect(query.libraryId, 'lib-1');
      expect(query.fields, contains(ItemField.dateAdded));
      expect(query.fields, contains(ItemField.genres));
      return query.startIndex == 0
          ? page([song('s1'), song('s2'), song('s3')])
          : page([song('s4')]);
    });

    final result = await ids(
      catalog().candidates(
        const SmartRules(
          root: RuleGroup(
            children: [
              SmartRule(
                field: SmartField.genre,
                operator: RuleOperator.isAnyOf,
                refs: [RuleRef(id: 'g1', name: 'Rock')],
              ),
            ],
          ),
        ),
        budget: const CatalogBudget(),
      ),
    );

    expect(result, ['s1', 's2', 's3', 's4']);
    expect(starts, [0, 3]);
  });

  test(
    '"added in the last" scans newest first and stops past the date',
    () async {
      final queries = <LibraryQuery>[];
      when(() => client.getAllSongs(any())).thenAnswer((call) async {
        final query = call.positionalArguments.single as LibraryQuery;
        queries.add(query);
        return switch (query.startIndex) {
          0 => page([
            song('s1', added: DateTime.utc(2026, 11, 30)),
            song('s2', added: DateTime.utc(2026, 11, 20)),
            song('s3', added: DateTime.utc(2026, 11, 10)),
          ]),
          _ => page([
            song('s4', added: DateTime.utc(2026, 11, 5)),
            song('s5', added: DateTime.utc(2026, 10, 1)),
            song('s6', added: DateTime.utc(2026, 9, 1)),
          ]),
        };
      });

      final result = await ids(
        catalog().candidates(
          const SmartRules(
            root: RuleGroup(
              children: [
                SmartRule(
                  field: SmartField.dateAdded,
                  operator: RuleOperator.inLast,
                  period: RulePeriod(1, PeriodUnit.months),
                ),
              ],
            ),
          ),
          budget: const CatalogBudget(),
        ),
      );

      expect(result, ['s1', 's2', 's3', 's4', 's5', 's6']);
      expect(queries.map((q) => q.startIndex), [0, 3]);
      expect(queries.first.sort, ItemSort.dateCreated);
      expect(queries.first.direction, SortDirection.descending);
    },
  );

  test(
    'a rule the server cannot narrow scans the library up to the budget',
    () async {
      when(() => client.getAllSongs(any())).thenAnswer((call) async {
        final query = call.positionalArguments.single as LibraryQuery;
        return page([
          for (var i = 0; i < query.limit; i++)
            song('s${query.startIndex + i}'),
        ]);
      });

      final pages = await catalog()
          .candidates(
            const SmartRules(
              root: RuleGroup(
                children: [
                  SmartRule(
                    field: SmartField.title,
                    operator: RuleOperator.contains,
                    text: 'love',
                  ),
                ],
              ),
            ),
            budget: const CatalogBudget(maxScanned: 7),
          )
          .toList();

      expect(pages.map((p) => p.scanned), [3, 6, 9]);
      expect(pages.last.truncated, isTrue);
      expect(pages.first.truncated, isFalse);
    },
  );

  test(
    'locally played songs are fetched fresh from the server by id',
    () async {
      signals.played = ['s9', 's7'];
      when(() => client.getItemsByIds(any())).thenAnswer(
        (_) async => [song('s9'), song('s7')],
      );

      final result = await ids(
        catalog().candidates(
          const SmartRules(
            root: RuleGroup(
              children: [
                SmartRule(
                  field: SmartField.recentPlays,
                  operator: RuleOperator.greaterThan,
                  number: 2,
                  period: RulePeriod(30, PeriodUnit.days),
                ),
              ],
            ),
          ),
          budget: const CatalogBudget(),
        ),
      );

      expect(result, ['s9', 's7']);
      verify(() => client.getItemsByIds(['s9', 's7'])).called(1);
    },
  );

  test(
    'playlist songs are read once for the pool and the membership check',
    () async {
      when(() => client.getPlaylistSongs('p1')).thenAnswer(
        (_) async => page([song('s1')]),
      );
      final membership = ServerPlaylistMembership(client);

      await membership.songsOf('p1');
      await membership.songsOf('p1');

      verify(() => client.getPlaylistSongs('p1')).called(1);
    },
  );
}

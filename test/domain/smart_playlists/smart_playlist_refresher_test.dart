import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/smart_playlist_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlist_refresher.dart';
import 'package:path/path.dart' hide equals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _Server implements SongCatalog {
  _Server(this.songs);

  List<LibraryItem> songs;
  var calls = 0;
  Exception? failWith;

  @override
  Stream<CatalogPage> candidates(
    SmartRules rules, {
    required int maxScanned,
  }) async* {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (failWith case final error?) throw error;
    yield CatalogPage(songs: songs, scanned: songs.length);
  }
}

class _NoSignals implements SongSignals {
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
  }) async => const [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('smart_refresher');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  Future<void> deleteDb() async {
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));
  }

  setUp(deleteDb);
  tearDown(deleteDb);

  final defined = DateTime.utc(2026, 12, 1, 8);
  var now = DateTime.utc(2026, 12, 2, 9);

  LibraryItem song(String id, {bool favourite = true}) => LibraryItem(
    id: id,
    name: id,
    kind: ItemKind.song,
    userData: PlaybackUserData(isFavorite: favourite),
  );

  const favourites = SmartRules(
    root: RuleGroup(
      children: [
        SmartRule(field: SmartField.favourite, operator: RuleOperator.isTrue),
      ],
    ),
    sort: SmartSort(SmartSortField.title),
  );

  SmartRules inPlaylist(String id) => SmartRules(
    root: RuleGroup(
      children: [
        SmartRule(
          field: SmartField.playlist,
          operator: RuleOperator.isAnyOf,
          refs: [RuleRef(id: id, name: id)],
        ),
      ],
    ),
    sort: const SmartSort(SmartSortField.title),
  );

  SmartPlaylist playlist(
    String id, {
    SmartRules rules = favourites,
    SmartRefresh refresh = SmartRefresh.daily,
    DateTime? updatedAt,
  }) => SmartPlaylist(
    id: id,
    name: id,
    rules: rules,
    refresh: refresh,
    createdAt: defined,
    updatedAt: updatedAt ?? defined,
  );

  late SmartPlaylistDatabase database;
  late _Server server;
  late Map<String, SmartPlaylist> definitions;
  late Map<String, List<LibraryItem>> serverPlaylists;
  late bool offline;
  late String? library;

  setUp(() {
    now = DateTime.utc(2026, 12, 2, 9);
    database = SmartPlaylistDatabase(
      DownloadDatabase(serverId: 'server-1'),
      userId: 'user-1',
    );
    server = _Server([song('b'), song('a'), song('c', favourite: false)]);
    definitions = {};
    serverPlaylists = {};
    offline = false;
    library = null;
  });

  SmartPlaylistRefresher refresher() => SmartPlaylistRefresher(
    definition: (id) async => definitions[id],
    database: database,
    evaluator: (playlists, libraryId) => SmartEvaluator(
      catalog: server,
      signals: _NoSignals(),
      playlists: playlists,
      now: () => now,
    ),
    otherPlaylistSongs: (id) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return serverPlaylists[id] ?? const [];
    },
    libraryId: () => library,
    isOffline: () => offline,
    now: () => now,
    random: Random(3),
  );

  List<String> ids(SmartSnapshot? snapshot) => [
    for (final song in snapshot!.songs) song.id,
  ];

  test('first open evaluates and stores; the next open reuses it', () async {
    definitions['p'] = playlist('p');
    final subject = refresher();

    final first = await subject.contents('p');
    server.songs = [song('z')];
    final second = await refresher().contents('p');

    expect(ids(first), ['a', 'b']);
    expect(ids(second), ['a', 'b']);
    expect(server.calls, 1);
    expect(first!.refreshedAt, now);
    expect(first.definedAt, defined);
  });

  test('a playlist edited at sub-millisecond time reuses its snapshot later '
      'in the day', () async {
    definitions['p'] = playlist(
      'p',
      updatedAt: defined.add(const Duration(microseconds: 1234)),
    );
    final subject = refresher();

    await subject.contents('p');
    now = now.add(const Duration(minutes: 10));
    await subject.contents('p');

    expect(server.calls, 1);
  });

  test('the next day, an edit, or a library switch refreshes', () async {
    definitions['p'] = playlist('p');
    await refresher().contents('p');

    now = now.add(const Duration(days: 1));
    await refresher().contents('p');
    expect(server.calls, 2);

    definitions['p'] = playlist('p', updatedAt: now);
    await refresher().contents('p');
    expect(server.calls, 3);

    library = 'music';
    final snapshot = await refresher().contents('p');
    expect(server.calls, 4);
    expect(snapshot!.libraryId, 'music');
  });

  test('offline keeps the stored songs, even when stale', () async {
    definitions['p'] = playlist('p', refresh: SmartRefresh.live);
    await refresher().contents('p');
    now = now.add(const Duration(hours: 1));
    offline = true;

    final snapshot = await refresher().contents('p');

    expect(ids(snapshot), ['a', 'b']);
    expect(server.calls, 1);
  });

  test(
    'a failed automatic refresh keeps the old songs; a forced one throws',
    () async {
      definitions['p'] = playlist('p', refresh: SmartRefresh.live);
      await refresher().contents('p');
      now = now.add(const Duration(hours: 1));
      server.failWith = const SocketException('down');

      expect(ids(await refresher().contents('p')), ['a', 'b']);
      await expectLater(
        refresher().contents('p', force: true),
        throwsA(isA<SocketException>()),
      );
    },
  );

  test('opening twice at once evaluates once', () async {
    definitions['p'] = playlist('p');
    final subject = refresher();

    final both = await Future.wait([
      subject.contents('p'),
      subject.contents('p'),
    ]);

    expect(server.calls, 1);
    expect(ids(both.first), ids(both.last));
  });

  test(
    'a smart playlist can use a server playlist and another smart one',
    () async {
      serverPlaylists['server-list'] = [song('a')];
      definitions['outer'] = playlist(
        'outer',
        rules: const SmartRules(
          root: RuleGroup(
            match: RuleMatch.any,
            children: [
              SmartRule(
                field: SmartField.playlist,
                operator: RuleOperator.isAnyOf,
                refs: [RuleRef(id: 'server-list', name: 'Server')],
              ),
              SmartRule(
                field: SmartField.playlist,
                operator: RuleOperator.isAnyOf,
                refs: [RuleRef(id: 'jellybox:smart:inner', name: 'Inner')],
              ),
            ],
          ),
          sort: SmartSort(SmartSortField.title),
        ),
      );
      definitions['jellybox:smart:inner'] = playlist('jellybox:smart:inner');

      final outer = await refresher().contents('outer');

      expect(ids(outer), ['a', 'b']);
      expect(await database.snapshot('jellybox:smart:inner'), isNotNull);
    },
  );

  test(
    'a cycle that slipped in through sync yields no songs, not a loop',
    () async {
      definitions['jellybox:smart:a'] = playlist(
        'jellybox:smart:a',
        rules: inPlaylist('jellybox:smart:b'),
      );
      definitions['jellybox:smart:b'] = playlist(
        'jellybox:smart:b',
        rules: inPlaylist('jellybox:smart:a'),
      );

      final snapshot = await refresher().contents('jellybox:smart:a');

      expect(snapshot!.songs, isEmpty);
    },
  );

  test('an unknown id has no contents', () async {
    expect(await refresher().contents('jellybox:smart:gone'), isNull);
  });

  test('a preview evaluates draft rules without storing anything', () async {
    definitions['jellybox:smart:p'] = playlist('jellybox:smart:p');

    final result = await refresher().preview(
      favourites,
      playlistId: 'jellybox:smart:p',
    );

    expect(result.songs.map((s) => s.id), ['a', 'b']);
    expect(await database.snapshot('jellybox:smart:p'), isNull);
  });

  test(
    'a preview that uses the playlist being edited sees it as empty',
    () async {
      definitions['jellybox:smart:p'] = playlist('jellybox:smart:p');

      final result = await refresher().preview(
        inPlaylist('jellybox:smart:p'),
        playlistId: 'jellybox:smart:p',
      );

      expect(result.songs, isEmpty);
      expect(server.calls, 1);
    },
  );
}

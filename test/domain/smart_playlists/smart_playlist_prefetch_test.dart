import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/smart_playlist_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlist_prefetch.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlist_refresher.dart';
import 'package:path/path.dart' hide equals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _Server implements SongCatalog {
  final built = <String>[];
  String? building;

  @override
  Stream<CatalogPage> candidates(
    SmartRules rules, {
    required int maxScanned,
  }) async* {
    built.add(building ?? '?');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    yield const CatalogPage(
      songs: [
        LibraryItem(
          id: 'a',
          name: 'a',
          kind: ItemKind.song,
          userData: PlaybackUserData(isFavorite: true),
        ),
      ],
      scanned: 1,
    );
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
    final dbDir = await Directory.systemTemp.createTemp('smart_prefetch');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  Future<void> deleteDb() async {
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));
  }

  setUp(deleteDb);
  tearDown(deleteDb);

  const rules = SmartRules(
    root: RuleGroup(
      children: [
        SmartRule(field: SmartField.favourite, operator: RuleOperator.isTrue),
      ],
    ),
  );
  final defined = DateTime.utc(2026, 11, 20, 8);

  SmartPlaylist playlist(String id, SmartRefresh refresh) => SmartPlaylist(
    id: id,
    name: id,
    rules: rules,
    refresh: refresh,
    createdAt: defined,
    updatedAt: defined,
  );

  late DateTime now;
  late _Server server;
  late Map<String, SmartPlaylist> definitions;
  late bool offline;
  late SmartPlaylistRefresher refresher;
  late SmartPlaylistPrefetch prefetch;

  setUp(() {
    now = DateTime(2026, 12, 2, 9);
    server = _Server();
    definitions = {};
    offline = false;
    refresher = SmartPlaylistRefresher(
      definition: (id) async => definitions[id],
      database: SmartPlaylistDatabase(
        DownloadDatabase(serverId: 'server-1'),
        userId: 'user-1',
      ),
      evaluator: (playlists, libraryId) => SmartEvaluator(
        catalog: server,
        signals: _NoSignals(),
        playlists: playlists,
        now: () => now,
      ),
      otherPlaylistSongs: (id) async => const [],
      libraryId: () => null,
      isOffline: () => offline,
      now: () => now,
      random: Random(3),
    );
    prefetch = SmartPlaylistPrefetch(
      playlists: () async => definitions.values.toList(),
      refresh: (id) {
        server.building = id;
        return refresher.contents(id);
      },
      canRun: () => !offline,
    );
  });

  Future<void> buildAll() async {
    for (final id in definitions.keys) {
      server.building = id;
      await refresher.contents(id);
    }
    server.built.clear();
  }

  test(
    'rebuilds only daily and weekly playlists that are out of date',
    () async {
      definitions
        ..['daily'] = playlist('daily', SmartRefresh.daily)
        ..['weekly'] = playlist('weekly', SmartRefresh.weekly)
        ..['live'] = playlist('live', SmartRefresh.live)
        ..['manual'] = playlist('manual', SmartRefresh.manual);
      await buildAll();

      now = DateTime(2026, 12, 2, 23);
      await prefetch.run();
      expect(server.built, isEmpty);

      now = DateTime(2026, 12, 3, 7);
      await prefetch.run();
      expect(server.built, ['daily']);

      server.built.clear();
      now = DateTime(2026, 12, 9, 10);
      await prefetch.run();
      expect(server.built, ['daily', 'weekly']);
    },
  );

  test('builds a daily playlist that was never opened', () async {
    definitions['new'] = playlist('new', SmartRefresh.daily);

    await prefetch.run();

    expect(server.built, ['new']);
  });

  test(
    'opening a playlist while it prefetches waits for the same build',
    () async {
      definitions['daily'] = playlist('daily', SmartRefresh.daily);
      await buildAll();
      now = DateTime(2026, 12, 3, 7);

      final running = prefetch.run();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final opened = await refresher.contents('daily');
      await running;

      expect(server.built, ['daily']);
      expect(opened!.refreshedAt.isAtSameMomentAs(now), isTrue);
    },
  );

  test('does nothing while offline', () async {
    definitions['daily'] = playlist('daily', SmartRefresh.daily);
    offline = true;

    await prefetch.run();

    expect(server.built, isEmpty);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/smart_playlist_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:path/path.dart' hide equals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('smart_playlist_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  Future<void> deleteDb() async {
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));
  }

  setUp(deleteDb);
  tearDown(deleteDb);

  SmartPlaylistDatabase databaseFor({
    String serverId = 'server-1',
    String? userId = 'user-1',
  }) => SmartPlaylistDatabase(
    DownloadDatabase(serverId: serverId),
    userId: userId,
  );

  final created = DateTime.utc(2026, 12, 1, 8);

  SmartPlaylist playlist(String key, {DateTime? at}) => SmartPlaylist(
    id: 'jellybox:smart:$key',
    name: 'Playlist $key',
    rules: const SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(field: SmartField.favourite, operator: RuleOperator.isTrue),
        ],
      ),
      maxSongs: 25,
    ),
    refresh: SmartRefresh.weekly,
    createdAt: at ?? created,
    updatedAt: at ?? created,
  );

  test(
    'playlists round trip, oldest first, scoped to server and user',
    () async {
      final database = databaseFor();
      await database.save(
        playlist('b', at: created.add(const Duration(hours: 1))),
      );
      await database.save(playlist('a'));
      await databaseFor(userId: 'user-2').save(playlist('other'));
      await databaseFor(serverId: 'server-2').save(playlist('elsewhere'));

      final stored = await database.all();

      expect(stored.map((p) => p.id), ['jellybox:smart:a', 'jellybox:smart:b']);
      expect(stored.first.refresh, SmartRefresh.weekly);
      expect(stored.first.rules.toJson(), playlist('a').rules.toJson());
      expect(stored.first.updatedAt, created);
    },
  );

  test('a row this version cannot read is skipped, not lost', () async {
    final database = databaseFor();
    await database.save(playlist('a'));
    final db = await DownloadDatabase(serverId: 'server-1').database;
    await db.update(
      'SmartPlaylists',
      {'Rules': '{"v": 9, "root": {"match": "all", "rules": []}}'},
    );

    expect(await database.all(), isEmpty);
    expect(await db.query('SmartPlaylists'), hasLength(1));
  });

  test('snapshots round trip and deleting a playlist removes both', () async {
    final database = databaseFor();
    await database.save(playlist('a'));
    await database.saveSnapshot(
      SmartSnapshot(
        playlistId: 'jellybox:smart:a',
        songs: const [
          LibraryItem(id: 's1', name: 'One', kind: ItemKind.song),
        ],
        seed: 42,
        refreshedAt: DateTime.utc(2026, 12, 2, 9),
        definedAt: created,
        libraryId: 'music',
        matched: 7,
        truncated: true,
      ),
    );

    final snapshot = (await database.snapshot('jellybox:smart:a'))!;
    expect(snapshot.songs.single.name, 'One');
    expect(snapshot.seed, 42);
    expect(snapshot.libraryId, 'music');
    expect(snapshot.matched, 7);
    expect(snapshot.truncated, isTrue);
    expect(snapshot.definedAt, created);

    await database.delete('jellybox:smart:a');
    expect(await database.all(), isEmpty);
    expect(await database.snapshot('jellybox:smart:a'), isNull);
  });

  test(
    'deleteAll clears the server, without a user nothing is stored',
    () async {
      final database = databaseFor();
      await database.save(playlist('a'));
      await databaseFor(serverId: 'server-2').save(playlist('b'));
      await databaseFor(userId: null).save(playlist('ignored'));

      await database.deleteAll();

      expect(await database.all(), isEmpty);
      expect(await databaseFor(serverId: 'server-2').all(), hasLength(1));
    },
  );

  test('opening a version 19 database adds both tables', () async {
    final path = join(await getDatabasesPath(), 'downloads.db');
    final v19 = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(version: 19, onCreate: (db, version) {}),
    );
    await v19.close();

    final db = await DownloadDatabase(serverId: 'server-1').database;
    final tables = await db.query(
      'sqlite_master',
      columns: ['name'],
      where: "type = 'table' AND name LIKE 'Smart%'",
    );

    expect(await db.getVersion(), greaterThanOrEqualTo(20));
    expect(
      tables.map((row) => row['name']),
      unorderedEquals([
        'SmartPlaylists',
        'SmartPlaylistSongs',
      ]),
    );
  });
}

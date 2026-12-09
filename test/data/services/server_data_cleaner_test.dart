import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/data/services/server_data_cleaner.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/pins_database.dart';
import 'package:jplayer/src/data/storages/play_history_database.dart';
import 'package:jplayer/src/data/storages/playback_storage.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:path/path.dart' hide equals;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('cleaner_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  setUp(() async {
    await databaseFactory.deleteDatabase(
      join(await getDatabasesPath(), 'downloads.db'),
    );
    tempDir = await Directory.systemTemp.createTemp('cleaner_test');
    DownloadPaths.root = tempDir.path;
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    DownloadPaths.root = null;
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  const song = LibraryItem(id: 's1', name: 'song', kind: ItemKind.song);

  Future<void> seed(String userId) async {
    final db = DownloadDatabase(serverId: 'srv', userId: userId);
    await PinsDatabase(db, userId: userId).pin((
      itemId: 'album-$userId',
      kind: ItemKind.album,
      name: 'album',
      imageUrl: null,
      pinnedAt: DateTime.utc(2026, 12),
    ));
    await PlayHistoryDatabase(db, userId: userId).addPlays([
      (song: song, playedAt: DateTime.utc(2026, 12)),
    ]);
    await PlaybackStorage().save(
      serverId: 'srv',
      userId: userId,
      songs: const [song],
      album: const LibraryItem(id: 'a', name: 'a', kind: ItemKind.album),
      songId: song.id,
      positionMs: 0,
    );
  }

  Future<int> pinsOf(String userId) async => (await PinsDatabase(
    DownloadDatabase(serverId: 'srv', userId: userId),
    userId: userId,
  ).getPins()).length;

  Future<int> playsOf(String userId) async => (await PlayHistoryDatabase(
    DownloadDatabase(serverId: 'srv', userId: userId),
    userId: userId,
  ).lastPlays()).length;

  test("removing one person keeps the other person's data", () async {
    await seed('anna');
    await seed('ben');

    await ServerDataCleaner('srv', userId: 'anna').deleteUser();

    expect(await pinsOf('anna'), 0);
    expect(await playsOf('anna'), 0);
    expect(await PlaybackStorage().load('srv', 'anna'), isNull);
    expect(await pinsOf('ben'), 1);
    expect(await playsOf('ben'), 1);
    expect(await PlaybackStorage().load('srv', 'ben'), isNotNull);
  });

  test('removing the server clears everyone on it', () async {
    await seed('anna');
    await seed('ben');

    final cleaner = ServerDataCleaner('srv', userId: 'anna');
    await cleaner.deleteUser();
    await cleaner.deleteServer();

    expect(await pinsOf('ben'), 0);
    expect(await playsOf('ben'), 0);
  });
}

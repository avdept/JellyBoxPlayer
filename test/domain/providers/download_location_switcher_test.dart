import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_location_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory temp;
  late String internalRoot;
  late String sdCard;
  late List<String> saved;
  late bool downloading;

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('location_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  setUp(() async {
    await databaseFactory.deleteDatabase(
      p.join(await getDatabasesPath(), 'downloads.db'),
    );
    temp = await Directory.systemTemp.createTemp('location_test');
    internalRoot = p.join(temp.path, 'app_flutter', 'music');
    sdCard = p.join(temp.path, 'sd', 'Android', 'data', 'app', 'files');
    await Directory(internalRoot).create(recursive: true);
    DownloadPaths.root = internalRoot;
    saved = [];
    downloading = false;
  });

  tearDown(() async {
    DownloadPaths.root = null;
    if (temp.existsSync()) await temp.delete(recursive: true);
  });

  DownloadLocationSwitcher switcher() => DownloadLocationSwitcher(
    database: DownloadDatabase(serverId: 'srv', userId: 'anna'),
    downloading: () => downloading,
    save: saved.add,
    defaultRoot: () async => internalRoot,
  );

  Future<void> download({required String serverId}) async {
    final file = File(p.join(internalRoot, 'album1', 's1.flac'));
    await file.parent.create(recursive: true);
    await file.writeAsBytes([1, 2, 3]);
    await DownloadDatabase(
      serverId: serverId,
      userId: 'anna',
    ).insertDownloadedSong(
      const LibraryItem(id: 's1', name: 's1', kind: ItemKind.song),
      file: file,
    );
  }

  test('switches to the card when nothing is downloaded', () async {
    expect(await switcher().switchTo(sdCard), LocationChange.switched);

    expect(DownloadPaths.root, p.join(sdCard, 'music'));
    expect(DownloadPaths.customRoot, isTrue);
    expect(Directory(p.join(sdCard, 'music')).existsSync(), isTrue);
    expect(saved, [sdCard]);
  });

  test('switching back to internal storage restores the default', () async {
    await switcher().switchTo(sdCard);

    expect(await switcher().switchTo(''), LocationChange.switched);

    expect(DownloadPaths.root, internalRoot);
    expect(DownloadPaths.customRoot, isFalse);
    expect(saved.last, '');
  });

  test('refuses while downloads exist, even on another server', () async {
    await download(serverId: 'other');

    expect(await switcher().switchTo(sdCard), LocationChange.hasDownloads);

    expect(DownloadPaths.root, internalRoot);
    expect(saved, isEmpty);
    expect(
      File(p.join(internalRoot, 'album1', 's1.flac')).existsSync(),
      isTrue,
    );
  });

  test('refuses while a download is running', () async {
    downloading = true;

    expect(await switcher().switchTo(sdCard), LocationChange.downloading);

    expect(DownloadPaths.root, internalRoot);
    expect(saved, isEmpty);
  });
}

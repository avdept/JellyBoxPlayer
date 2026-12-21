import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/playlist_cover_database.dart';
import 'package:jplayer/src/data/storages/playlist_cover_files.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:path/path.dart' hide equals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory coverDir;
  late PlaylistCoverFiles files;
  var clock = DateTime.utc(2026, 11, 30, 10);
  final rendered = <PlaylistCoverDesign>[];

  Future<Uint8List> render(PlaylistCoverDesign design) async {
    rendered.add(design);
    return Uint8List.fromList(design.title.codeUnits);
  }

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('playlist_covers_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  Future<void> deleteDb() async {
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));
  }

  setUp(() async {
    await deleteDb();
    coverDir = await Directory.systemTemp.createTemp('playlist_covers');
    files = PlaylistCoverFiles(directory: () async => coverDir);
    rendered.clear();
    clock = DateTime.utc(2026, 11, 30, 10);
  });

  tearDown(() async {
    await deleteDb();
    if (coverDir.existsSync()) await coverDir.delete(recursive: true);
  });

  PlaylistCoverDatabase databaseFor({
    String serverId = 'server-1',
    String? userId = 'user-1',
  }) => PlaylistCoverDatabase(
    DownloadDatabase(serverId: serverId),
    userId: userId,
  );

  PlaylistCoversNotifier notifierFor(PlaylistCoverDatabase database) =>
      PlaylistCoversNotifier(
        database,
        files,
        render: render,
        now: () => clock,
      );

  PlaylistCoverDesign design(String title) =>
      PlaylistCoverDesign.initial(title, seed: 7);

  List<String> coverFiles() =>
      coverDir.listSync().map((entity) => basename(entity.path)).toList();

  test('saving renders a file, stores the design and restores it', () async {
    final notifier = notifierFor(databaseFor());
    await notifier.restored;

    await notifier.save('playlist-1', design('Road trip'));

    final file = notifier.state['playlist-1']!.file;
    expect(file.readAsStringSync(), 'Road trip');
    expect(notifier.designOf('playlist-1'), design('Road trip'));

    final restored = notifierFor(databaseFor());
    await restored.restored;
    expect(restored.designOf('playlist-1'), design('Road trip'));
    expect(restored.state['playlist-1']!.file.path, file.path);
  });

  test('a mood cover follows the mood to a regenerated playlist', () async {
    final notifier = notifierFor(databaseFor());
    await notifier.restored;
    const original = LibraryItem(
      id: 'old-id',
      name: 'Joyful_Rock_automatic',
      kind: ItemKind.playlist,
    );
    await notifier.save(original.withMoodName().coverKey, design('Joyful'));

    final restored = notifierFor(databaseFor());
    await restored.restored;
    final settings = AppSettingsNotifier(null)
      ..setEnabled(AppSetting.moodCoversAuto, value: false);
    final container = ProviderContainer(
      overrides: [
        playlistCoversProvider.overrideWith((_) => restored),
        appSettingsProvider.overrideWith((_) => settings),
      ],
    );
    addTearDown(container.dispose);
    const regenerated = LibraryItem(
      id: 'new-id',
      name: 'Joyful_Rock_automatic',
      kind: ItemKind.playlist,
    );

    expect(
      container.read(imageServiceProvider).itemUri(regenerated.withMoodName()),
      restored.state['mood:joyful rock']!.file.uri,
    );
  });

  test('saving again replaces the old file with a new path', () async {
    final notifier = notifierFor(databaseFor());
    await notifier.save('playlist-1', design('First'));
    final first = notifier.state['playlist-1']!.file;

    clock = clock.add(const Duration(minutes: 1));
    await notifier.save('playlist-1', design('Second'));
    final second = notifier.state['playlist-1']!.file;

    expect(second.path, isNot(first.path));
    expect(first.existsSync(), isFalse);
    expect(coverFiles(), [basename(second.path)]);
  });

  test('a missing file is rendered again on restore', () async {
    final notifier = notifierFor(databaseFor());
    await notifier.save('playlist-1', design('Gym'));
    await notifier.state['playlist-1']!.file.delete();
    rendered.clear();

    final restored = notifierFor(databaseFor());
    await restored.restored;

    expect(rendered, [design('Gym')]);
    expect(restored.state['playlist-1']!.file.readAsStringSync(), 'Gym');
  });

  test('removing drops the design and its file', () async {
    final notifier = notifierFor(databaseFor());
    await notifier.save('playlist-1', design('Focus'));

    await notifier.remove('playlist-1');

    expect(notifier.state, isEmpty);
    expect(coverFiles(), isEmpty);
    final restored = notifierFor(databaseFor());
    await restored.restored;
    expect(restored.state, isEmpty);
  });

  test('covers are kept per user and per server', () async {
    final alice = notifierFor(databaseFor());
    await alice.save('playlist-1', design('Alice'));

    final bob = notifierFor(databaseFor(userId: 'user-2'));
    await bob.restored;
    final otherServer = notifierFor(databaseFor(serverId: 'server-2'));
    await otherServer.restored;

    expect(bob.state, isEmpty);
    expect(otherServer.state, isEmpty);
  });

  test('reload picks up rows another device wrote and dropped', () async {
    final notifier = notifierFor(databaseFor());
    await notifier.save('playlist-1', design('Mine'));
    await notifier.save('playlist-2', design('Gone soon'));
    final oldFile = notifier.state['playlist-1']!.file;

    await databaseFor().save((
      playlistId: 'playlist-1',
      design: design('From the Mac'),
      updatedAt: clock.add(const Duration(hours: 1)),
    ));
    await databaseFor().delete('playlist-2');
    await notifier.reload();

    expect(notifier.designOf('playlist-1'), design('From the Mac'));
    expect(
      notifier.state['playlist-1']!.file.readAsStringSync(),
      'From the Mac',
    );
    expect(oldFile.existsSync(), isFalse);
    expect(notifier.state.containsKey('playlist-2'), isFalse);
    expect(coverFiles(), [basename(notifier.state['playlist-1']!.file.path)]);
  });

  test('liked songs and on repeat refuse a custom cover', () async {
    final notifier = notifierFor(databaseFor());
    for (final playlist in UserPlaylist.all) {
      await expectLater(
        notifier.save(playlist.idFor('user-1'), design('Nope')),
        throwsStateError,
      );
    }

    expect(notifier.state, isEmpty);
    expect(coverFiles(), isEmpty);
  });

  test('saving without a user fails loudly and stores nothing', () async {
    final notifier = notifierFor(databaseFor(userId: null));
    await expectLater(
      notifier.save('playlist-1', design('Nobody')),
      throwsStateError,
    );

    expect(notifier.state, isEmpty);
    expect(coverFiles(), isEmpty);
  });

  test('server cleanup deletes only that server', () async {
    final first = notifierFor(databaseFor());
    await first.save('playlist-1', design('Keep?'));
    final second = notifierFor(databaseFor(serverId: 'server-2'));
    await second.save('playlist-1', design('Keep'));

    await databaseFor().deleteAll();
    await files.deleteServer('server-1');

    expect(coverFiles(), [basename(second.state['playlist-1']!.file.path)]);
    expect(await databaseFor().all(), isEmpty);
    expect(await databaseFor(serverId: 'server-2').all(), hasLength(1));
  });

  test('a database already past v19 without the table still saves', () async {
    final owner = DownloadDatabase(serverId: 'server-1');
    final db = await owner.database;
    await db.execute('DROP TABLE PlaylistCovers');
    final notifier = notifierFor(
      PlaylistCoverDatabase(owner, userId: 'user-1'),
    );

    await notifier.save('playlist-1', design('Rebuilt'));

    expect(notifier.designOf('playlist-1'), design('Rebuilt'));
  });
}

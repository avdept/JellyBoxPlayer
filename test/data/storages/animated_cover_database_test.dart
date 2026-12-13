import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/storages/animated_cover_database.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/providers/animated_cover_provider.dart';
import 'package:path/path.dart' hide equals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('animated_cover_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  Future<AnimatedCoverDatabase> freshDb() async {
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));
    return AnimatedCoverDatabase(DownloadDatabase(serverId: 'server-1'));
  }

  group('AnimatedCoverDatabase', () {
    test('- key ignores case and surrounding whitespace', () {
      expect(
        AnimatedCoverDatabase.keyFor(
          artist: ' Gorillaz ',
          album: 'PLASTIC Beach',
        ),
        AnimatedCoverDatabase.keyFor(
          artist: 'gorillaz',
          album: 'plastic beach',
        ),
      );
      expect(
        AnimatedCoverDatabase.keyFor(artist: 'a', album: 'b'),
        isNot(AnimatedCoverDatabase.keyFor(artist: 'b', album: 'a')),
      );
    });

    test('- stores a found url and reads it back', () async {
      final database = await freshDb();
      final url = Uri.parse('https://example.com/cover.m3u8');
      final key = AnimatedCoverDatabase.keyFor(artist: 'x', album: 'y');

      await database.put(key, url);
      final entry = await database.get(key);

      expect(entry?.url, url);
      expect(
        DateTime.now().difference(entry!.checkedAt),
        lessThan(const Duration(seconds: 5)),
      );
    });

    test('- remembers a negative result as an entry without a url', () async {
      final database = await freshDb();
      final key = AnimatedCoverDatabase.keyFor(artist: 'x', album: 'y');

      await database.put(key, null);
      final entry = await database.get(key);

      expect(entry, isNotNull);
      expect(entry!.url, isNull);
      expect(await database.get('other'), isNull);
    });

    test('- a later lookup replaces the earlier one', () async {
      final database = await freshDb();
      final key = AnimatedCoverDatabase.keyFor(artist: 'x', album: 'y');
      final url = Uri.parse('https://example.com/cover.m3u8');

      await database.put(key, null);
      await database.put(key, url);

      expect((await database.get(key))?.url, url);
    });
  });

  group('hidden animated covers', () {
    final url = Uri.parse('https://mvod.example.com/a/cover.m3u8');
    final other = Uri.parse('https://mvod.example.com/b/cover.m3u8');

    test('- the id follows the video, not its query', () {
      expect(
        AnimatedCoverDatabase.hiddenIdOf(url),
        AnimatedCoverDatabase.hiddenIdOf(url.replace(query: 'token=1')),
      );
      expect(
        AnimatedCoverDatabase.hiddenIdOf(url),
        isNot(AnimatedCoverDatabase.hiddenIdOf(other)),
      );
    });

    test('- a hidden cover stays hidden after a restart', () async {
      final database = await freshDb();
      final notifier = HiddenAnimatedCoversNotifier(database);
      await notifier.restored;

      await notifier.hide(url);
      expect(notifier.isHidden(url), isTrue);
      expect(notifier.isHidden(other), isFalse);

      final restarted = HiddenAnimatedCoversNotifier(database);
      await restarted.restored;
      expect(restarted.isHidden(url), isTrue);
      expect(restarted.isHidden(other), isFalse);
    });

    test('- toggling shows it again, and show all clears the list', () async {
      final database = await freshDb();
      final notifier = HiddenAnimatedCoversNotifier(database);
      await notifier.restored;

      await notifier.toggle(url);
      await notifier.toggle(other);
      await notifier.toggle(url);
      expect(notifier.isHidden(url), isFalse);
      expect(await database.hiddenIds(), {
        AnimatedCoverDatabase.hiddenIdOf(other),
      });

      await notifier.showAll();
      expect(notifier.state, isEmpty);
      expect(await database.hiddenIds(), isEmpty);
    });

    test('- reload picks up rows written by sync', () async {
      final database = await freshDb();
      final notifier = HiddenAnimatedCoversNotifier(database);
      await notifier.restored;

      await database.hide(
        AnimatedCoverDatabase.hiddenIdOf(url),
        DateTime.utc(2026, 12, 12),
      );
      expect(notifier.isHidden(url), isFalse);
      await notifier.reload();
      expect(notifier.isHidden(url), isTrue);
    });
  });
}

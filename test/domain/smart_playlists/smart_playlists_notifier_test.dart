import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/smart_playlist_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlists_notifier.dart';
import 'package:path/path.dart' hide equals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('smart_notifier');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  Future<void> deleteDb() async {
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));
  }

  setUp(deleteDb);
  tearDown(deleteDb);

  var now = DateTime.utc(2026, 12, 2, 9);
  late List<String> changed;

  SmartPlaylistDatabase database() => SmartPlaylistDatabase(
    DownloadDatabase(serverId: 'server-1'),
    userId: 'user-1',
  );

  SmartPlaylistsNotifier notifier() => SmartPlaylistsNotifier(
    database(),
    now: () => now,
    onChanged: changed.add,
  );

  setUp(() {
    now = DateTime.utc(2026, 12, 2, 9);
    changed = [];
  });

  const favourites = SmartRules(
    root: RuleGroup(
      children: [
        SmartRule(field: SmartField.favourite, operator: RuleOperator.isTrue),
      ],
    ),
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
  );

  test('create, edit and delete are stored and survive a restart', () async {
    final subject = notifier();
    final created = await subject.create(name: 'Faves', rules: favourites);
    now = now.add(const Duration(minutes: 5));
    final edited = await subject.edit(
      created.id,
      name: 'Favourites',
      refresh: SmartRefresh.live,
    );

    final restarted = notifier();
    await restarted.restored;

    expect(restarted.state.single.name, 'Favourites');
    expect(restarted.state.single.refresh, SmartRefresh.live);
    expect(edited.createdAt, created.createdAt);
    expect(edited.updatedAt, now);
    expect(changed, [created.id, created.id]);

    await restarted.delete(created.id);
    final afterDelete = notifier();
    await afterDelete.restored;
    expect(afterDelete.state, isEmpty);
  });

  test('a playlist that would include itself is refused', () async {
    final subject = notifier();
    final first = await subject.create(name: 'First', rules: favourites);
    final second = await subject.create(
      name: 'Second',
      rules: inPlaylist(first.id),
    );

    await expectLater(
      subject.edit(first.id, rules: inPlaylist(second.id)),
      throwsA(isA<SmartPlaylistCycle>()),
    );
    expect(subject.byId(first.id)!.rules.toJson(), favourites.toJson());
  });

  test('incomplete rules or an empty name are refused', () async {
    final subject = notifier();

    await expectLater(
      subject.create(
        name: 'Broken',
        rules: const SmartRules(
          root: RuleGroup(
            children: [
              SmartRule(
                field: SmartField.genre,
                operator: RuleOperator.isAnyOf,
              ),
            ],
          ),
        ),
      ),
      throwsA(isA<InvalidSmartRules>()),
    );
    await expectLater(
      subject.create(name: '  ', rules: favourites),
      throwsArgumentError,
    );
    expect(subject.state, isEmpty);
    expect(changed, isEmpty);
  });

  test('rows written by sync are picked up, changed ones re-synced and '
      'removed ones reported', () async {
    final removed = <String>[];
    final subject = SmartPlaylistsNotifier(
      database(),
      now: () => now,
      onChanged: changed.add,
      onRemoved: (id) async => removed.add(id),
    );
    final kept = await subject.create(name: 'Kept', rules: favourites);
    now = now.add(const Duration(seconds: 1));
    final edited = await subject.create(name: 'Edited', rules: favourites);
    now = now.add(const Duration(seconds: 1));
    final gone = await subject.create(name: 'Gone', rules: favourites);
    now = now.add(const Duration(seconds: 1));
    changed.clear();

    final other = database();
    final added = SmartPlaylist(
      id: SmartPlaylist.newId(),
      name: 'From the phone',
      rules: favourites,
      refresh: SmartRefresh.weekly,
      createdAt: now,
      updatedAt: now,
    );
    await other.save(added);
    await other.save(
      edited.copyWith(
        name: 'Edited elsewhere',
        updatedAt: now.add(const Duration(minutes: 1)),
      ),
    );
    await other.delete(gone.id);

    await subject.applyRemote();

    expect(subject.state.map((p) => p.name), [
      'Kept',
      'Edited elsewhere',
      'From the phone',
    ]);
    expect(changed, unorderedEquals([edited.id, added.id]));
    expect(changed, isNot(contains(kept.id)));
    expect(removed, [gone.id]);
  });
}

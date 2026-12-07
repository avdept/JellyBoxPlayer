import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/storages/playback_storage.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const songs = [
    LibraryItem(id: 'a', name: 'a', kind: ItemKind.song),
    LibraryItem(id: 'b', name: 'b', kind: ItemKind.song),
  ];
  const album = LibraryItem(id: 'album', name: 'album', kind: ItemKind.album);

  Map<String, Object> snapshot(String suffix, {String songId = 'b'}) => {
    'pb_songs$suffix': jsonEncode([for (final song in songs) song.toJson()]),
    'pb_album$suffix': jsonEncode(album.toJson()),
    'pb_song_id$suffix': songId,
    'pb_position_ms$suffix': 90000,
  };

  test('takes over the queue saved for the server', () async {
    SharedPreferences.setMockInitialValues({
      ...snapshot('.srv'),
      'pb_shuffle.srv': true,
      'pb_unshuffled_order.srv': ['b', 'a'],
    });

    final loaded = await PlaybackStorage().load('srv', 'anna');

    expect(loaded?.songId, 'b');
    expect(loaded?.positionMs, 90000);
    expect(loaded?.shuffle, isTrue);
    expect(loaded?.unshuffledOrder, ['b', 'a']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('pb_song_id.srv'), isNull);
    expect(prefs.getString('pb_song_id.srv.anna'), 'b');
  });

  test('takes over a queue saved before servers were told apart', () async {
    SharedPreferences.setMockInitialValues(snapshot(''));

    final loaded = await PlaybackStorage().load('srv', 'anna');

    expect(loaded?.songId, 'b');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('pb_songs'), isNull);
  });

  test('prefers the server queue over the older unscoped one', () async {
    SharedPreferences.setMockInitialValues({
      ...snapshot(''),
      ...snapshot('.srv', songId: 'a'),
    });

    final loaded = await PlaybackStorage().load('srv', 'anna');

    expect(loaded?.songId, 'a');
  });

  test('leaves the server queue alone when told not to adopt it', () async {
    SharedPreferences.setMockInitialValues(snapshot('.srv'));

    final loaded = await PlaybackStorage().load(
      'srv',
      'ben',
      adoptLegacy: false,
    );

    expect(loaded, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('pb_song_id.srv'), 'b');
  });

  test('finishes a takeover that was cut short', () async {
    SharedPreferences.setMockInitialValues({
      ...snapshot('.srv'),
      'pb_songs.srv.anna': jsonEncode([songs.first.toJson()]),
    });

    final loaded = await PlaybackStorage().load('srv', 'anna');

    expect(loaded?.songs, hasLength(2));
    expect(loaded?.songId, 'b');
  });

  test('two people on one server keep their own queues', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = PlaybackStorage();

    await storage.save(
      serverId: 'srv',
      userId: 'anna',
      songs: songs,
      album: album,
      songId: 'a',
      positionMs: 1,
    );
    await storage.save(
      serverId: 'srv',
      userId: 'ben',
      songs: songs,
      album: album,
      songId: 'b',
      positionMs: 2,
    );
    await storage.clear('srv', 'ben');

    expect((await storage.load('srv', 'anna'))?.songId, 'a');
    expect(await storage.load('srv', 'ben'), isNull);
  });
}

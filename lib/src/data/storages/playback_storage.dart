import 'dart:convert';

import 'package:jplayer/src/domain/models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlaybackSnapshot {
  const PlaybackSnapshot({
    required this.songs,
    required this.album,
    required this.songId,
    required this.positionMs,
    this.sourceId,
    this.shuffle = false,
    this.unshuffledOrder,
    this.setSongIds,
  });

  final List<LibraryItem> songs;
  final LibraryItem album;
  final String songId;
  final int positionMs;
  final String? sourceId;
  final bool shuffle;
  final List<String>? unshuffledOrder;
  final List<String>? setSongIds;
}

class PlaybackStorage {
  static const _songsKey = 'pb_songs';
  static const _albumKey = 'pb_album';
  static const _songIdKey = 'pb_song_id';
  static const _positionMsKey = 'pb_position_ms';
  static const _sourceIdKey = 'pb_source_id';
  static const _shuffleKey = 'pb_shuffle';
  static const _unshuffledOrderKey = 'pb_unshuffled_order';
  static const _setSongIdsKey = 'pb_set_song_ids';

  static const List<String> _keys = [
    _songsKey,
    _albumKey,
    _songIdKey,
    _positionMsKey,
    _sourceIdKey,
    _shuffleKey,
    _unshuffledOrderKey,
    _setSongIdsKey,
  ];

  static const List<String> _unscopedKeys = [
    _songsKey,
    _albumKey,
    _songIdKey,
    _positionMsKey,
    _sourceIdKey,
  ];

  String _scoped(String key, String serverId, String userId) =>
      '$key.$serverId.$userId';

  Future<void> save({
    required String serverId,
    required String userId,
    required List<LibraryItem> songs,
    required LibraryItem album,
    required String songId,
    required int positionMs,
    String? sourceId,
    bool shuffle = false,
    List<String>? unshuffledOrder,
    List<String>? setSongIds,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final songsEncoded = jsonEncode(songs.map((s) => s.toJson()).toList());
      final albumEncoded = jsonEncode(album.toJson());
      String key(String name) => _scoped(name, serverId, userId);
      await Future.wait([
        prefs.setString(key(_songsKey), songsEncoded),
        prefs.setString(key(_albumKey), albumEncoded),
        prefs.setInt(key(_positionMsKey), positionMs),
        if (sourceId != null)
          prefs.setString(key(_sourceIdKey), sourceId)
        else
          prefs.remove(key(_sourceIdKey)),
        prefs.setBool(key(_shuffleKey), shuffle),
        if (shuffle && unshuffledOrder != null)
          prefs.setStringList(key(_unshuffledOrderKey), unshuffledOrder)
        else
          prefs.remove(key(_unshuffledOrderKey)),
        if (setSongIds != null)
          prefs.setStringList(key(_setSongIdsKey), setSongIds)
        else
          prefs.remove(key(_setSongIdsKey)),
        ..._removeUnscoped(prefs),
      ]);
      await prefs.setString(key(_songIdKey), songId);
    } on Object {
      // ignore
    }
  }

  Future<void> savePosition({
    required String serverId,
    required String userId,
    required String songId,
    required int positionMs,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setString(_scoped(_songIdKey, serverId, userId), songId),
        prefs.setInt(_scoped(_positionMsKey, serverId, userId), positionMs),
      ]);
    } on Object {
      // ignore
    }
  }

  Future<PlaybackSnapshot?> load(
    String serverId,
    String userId, {
    bool adoptLegacy = true,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (adoptLegacy) await _adoptLegacy(prefs, serverId, userId);
      String key(String name) => _scoped(name, serverId, userId);
      final songsJson = prefs.getString(key(_songsKey));
      final albumJson = prefs.getString(key(_albumKey));
      final songId = prefs.getString(key(_songIdKey));
      final positionMs = prefs.getInt(key(_positionMsKey)) ?? 0;

      if (songsJson == null || albumJson == null || songId == null) return null;

      final songs = (jsonDecode(songsJson) as List)
          .map((e) => LibraryItem.fromJson(e as Map<String, dynamic>))
          .toList();
      final album = LibraryItem.fromJson(
        jsonDecode(albumJson) as Map<String, dynamic>,
      );
      return PlaybackSnapshot(
        songs: songs,
        album: album,
        songId: songId,
        positionMs: positionMs,
        sourceId: prefs.getString(key(_sourceIdKey)),
        shuffle: prefs.getBool(key(_shuffleKey)) ?? false,
        unshuffledOrder: prefs.getStringList(key(_unshuffledOrderKey)),
        setSongIds: prefs.getStringList(key(_setSongIdsKey)),
      );
    } on Object {
      return null;
    }
  }

  Future<void> clear(String serverId, String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        for (final key in _keys) prefs.remove(_scoped(key, serverId, userId)),
      ]);
    } on Object {
      return;
    }
  }

  Future<void> clearLegacy(String serverId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        for (final key in _keys) prefs.remove('$key.$serverId'),
      ]);
    } on Object {
      return;
    }
  }

  Future<void> _adoptLegacy(
    SharedPreferences prefs,
    String serverId,
    String userId,
  ) async {
    if (prefs.containsKey(_scoped(_songIdKey, serverId, userId))) return;
    final String Function(String key) legacy;
    if (prefs.containsKey('$_songIdKey.$serverId')) {
      legacy = (key) => '$key.$serverId';
    } else if (prefs.containsKey(_songIdKey)) {
      legacy = (key) => key;
    } else {
      return;
    }
    for (final key in _keys) {
      if (key == _songIdKey) continue;
      final target = _scoped(key, serverId, userId);
      final value = prefs.get(legacy(key));
      if (value is String) {
        await prefs.setString(target, value);
      } else if (value is int) {
        await prefs.setInt(target, value);
      } else if (value is bool) {
        await prefs.setBool(target, value);
      } else if (value is List) {
        await prefs.setStringList(target, value.cast<String>());
      } else {
        await prefs.remove(target);
      }
    }
    final songId = prefs.getString(legacy(_songIdKey));
    if (songId != null) {
      await prefs.setString(_scoped(_songIdKey, serverId, userId), songId);
    }
    await Future.wait([
      for (final key in _keys) prefs.remove(legacy(key)),
      ..._removeUnscoped(prefs),
    ]);
  }

  List<Future<bool>> _removeUnscoped(SharedPreferences prefs) => [
    if (prefs.containsKey(_songsKey))
      for (final key in _unscopedKeys) prefs.remove(key),
  ];
}

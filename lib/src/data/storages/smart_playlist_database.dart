import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:sqflite/sqflite.dart';

class SmartPlaylistDatabase {
  SmartPlaylistDatabase(this._owner, {this.userId});

  static const _playlists = 'SmartPlaylists';
  static const _songs = 'SmartPlaylistSongs';
  static const _allLibraries = '';

  final DownloadDatabase _owner;
  final String? userId;

  static final _ready = Expando<Future<void>>();

  Future<Database> get _database async {
    final db = await _owner.database;
    await (_ready[db] ??= _ensureTables(db));
    return db;
  }

  static Future<void> _ensureTables(Database db) async {
    for (final file in const [
      DbMigrations.smartPlaylistsV20,
      DbMigrations.smartPlaylistSongsV20,
    ]) {
      await db.execute(await rootBundle.loadString(file));
    }
  }

  String get serverId => _owner.serverId;

  Future<List<SmartPlaylist>> all() async {
    final userId = this.userId;
    if (userId == null) return const [];
    final db = await _database;
    final rows = await db.query(
      _playlists,
      where: 'ServerId = ? AND UserId = ?',
      whereArgs: [serverId, userId],
      orderBy: 'CreatedAt ASC, Id ASC',
    );
    return [for (final row in rows) ?_playlistFromRow(row)];
  }

  Future<void> save(SmartPlaylist playlist) async {
    final userId = this.userId;
    if (userId == null) return;
    final db = await _database;
    await db.insert(_playlists, {
      'ServerId': serverId,
      'UserId': userId,
      'Id': playlist.id,
      'Name': playlist.name,
      'Rules': jsonEncode(playlist.rules.toJson()),
      'Refresh': playlist.refresh.name,
      'CreatedAt': playlist.createdAt.toUtc().millisecondsSinceEpoch,
      'UpdatedAt': playlist.updatedAt.toUtc().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String playlistId) async {
    final userId = this.userId;
    if (userId == null) return;
    final db = await _database;
    await db.transaction((txn) async {
      for (final table in const [_playlists, _songs]) {
        await txn.delete(
          table,
          where: 'ServerId = ? AND UserId = ? AND Id = ?',
          whereArgs: [serverId, userId, playlistId],
        );
      }
    });
  }

  Future<SmartSnapshot?> snapshot(String playlistId) async {
    final userId = this.userId;
    if (userId == null) return null;
    final db = await _database;
    final rows = await db.query(
      _songs,
      where: 'ServerId = ? AND UserId = ? AND Id = ?',
      whereArgs: [serverId, userId, playlistId],
    );
    return rows.isEmpty ? null : _snapshotFromRow(rows.single);
  }

  Future<void> saveSnapshot(SmartSnapshot snapshot) async {
    final userId = this.userId;
    if (userId == null) return;
    final db = await _database;
    await db.insert(_songs, {
      'ServerId': serverId,
      'UserId': userId,
      'Id': snapshot.playlistId,
      'LibraryId': snapshot.libraryId ?? _allLibraries,
      'Songs': jsonEncode([for (final song in snapshot.songs) song.toJson()]),
      'Seed': snapshot.seed,
      'RefreshedAt': snapshot.refreshedAt.toUtc().millisecondsSinceEpoch,
      'DefinedAt': snapshot.definedAt.toUtc().millisecondsSinceEpoch,
      'Matched': snapshot.matched,
      'Truncated': snapshot.truncated ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteAll() async {
    final db = await _database;
    for (final table in const [_playlists, _songs]) {
      await db.delete(table, where: 'ServerId = ?', whereArgs: [serverId]);
    }
  }

  Future<void> deleteForUser() async {
    final userId = this.userId;
    if (userId == null) return;
    final db = await _database;
    for (final table in const [_playlists, _songs]) {
      await db.delete(
        table,
        where: 'ServerId = ? AND UserId = ?',
        whereArgs: [serverId, userId],
      );
    }
  }

  static DateTime _time(Object? millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis! as int, isUtc: true);

  static SmartPlaylist? _playlistFromRow(Map<String, Object?> row) {
    try {
      return SmartPlaylist(
        id: row['Id']! as String,
        name: row['Name']! as String,
        rules: SmartRules.fromJson(
          jsonDecode(row['Rules']! as String) as Map<String, dynamic>,
        ),
        refresh: SmartRefresh.values.byName(row['Refresh']! as String),
        createdAt: _time(row['CreatedAt']),
        updatedAt: _time(row['UpdatedAt']),
      );
    } on Object {
      return null;
    }
  }

  static SmartSnapshot? _snapshotFromRow(Map<String, Object?> row) {
    try {
      final libraryId = row['LibraryId']! as String;
      return SmartSnapshot(
        playlistId: row['Id']! as String,
        songs: [
          for (final song in jsonDecode(row['Songs']! as String) as List)
            LibraryItem.fromJson(song as Map<String, dynamic>),
        ],
        seed: row['Seed']! as int,
        refreshedAt: _time(row['RefreshedAt']),
        definedAt: _time(row['DefinedAt']),
        libraryId: libraryId == _allLibraries ? null : libraryId,
        matched: row['Matched']! as int,
        truncated: row['Truncated'] == 1,
      );
    } on Object {
      return null;
    }
  }
}

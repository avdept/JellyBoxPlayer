import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:sqflite/sqflite.dart';

typedef StoredPlaylistCover = ({
  String playlistId,
  PlaylistCoverDesign design,
  DateTime updatedAt,
});

class PlaylistCoverDatabase {
  PlaylistCoverDatabase(this._owner, {this.userId});

  static const _table = 'PlaylistCovers';

  final DownloadDatabase _owner;
  final String? userId;

  static final _ready = Expando<Future<void>>();

  Future<Database> get _database async {
    final db = await _owner.database;
    await (_ready[db] ??= _ensureTable(db));
    return db;
  }

  static Future<void> _ensureTable(Database db) async {
    await db.execute(
      await rootBundle.loadString(DbMigrations.playlistCoversV19),
    );
  }

  String get serverId => _owner.serverId;

  Future<void> save(StoredPlaylistCover cover) async {
    if (userId == null) return;
    final db = await _database;
    await db.insert(_table, {
      'ServerId': serverId,
      'UserId': userId,
      'PlaylistId': cover.playlistId,
      'Design': jsonEncode(cover.design.toJson()),
      'UpdatedAt': cover.updatedAt.toUtc().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<StoredPlaylistCover>> all() async {
    if (userId == null) return const [];
    final db = await _database;
    final rows = await db.query(
      _table,
      where: 'ServerId = ? AND UserId = ?',
      whereArgs: [serverId, userId],
    );
    return [for (final row in rows) ?_fromRow(row)];
  }

  Future<void> delete(String playlistId) async {
    if (userId == null) return;
    final db = await _database;
    await db.delete(
      _table,
      where: 'ServerId = ? AND UserId = ? AND PlaylistId = ?',
      whereArgs: [serverId, userId, playlistId],
    );
  }

  Future<void> deleteAll() async {
    final db = await _database;
    await db.delete(_table, where: 'ServerId = ?', whereArgs: [serverId]);
  }

  Future<void> deleteForUser() async {
    final userId = this.userId;
    if (userId == null) return;
    final db = await _database;
    await db.delete(
      _table,
      where: 'ServerId = ? AND UserId = ?',
      whereArgs: [serverId, userId],
    );
  }

  static StoredPlaylistCover? _fromRow(Map<String, Object?> row) {
    try {
      return (
        playlistId: row['PlaylistId']! as String,
        design: PlaylistCoverDesign.fromJson(
          jsonDecode(row['Design']! as String) as Map<String, dynamic>,
        ),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
          row['UpdatedAt']! as int,
          isUtc: true,
        ),
      );
    } on Object {
      return null;
    }
  }
}

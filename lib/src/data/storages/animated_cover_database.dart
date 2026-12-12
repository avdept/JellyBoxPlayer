import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:sqflite/sqflite.dart';

typedef AnimatedCoverEntry = ({Uri? url, DateTime checkedAt});

class AnimatedCoverDatabase {
  AnimatedCoverDatabase(this._owner);

  static const _table = 'AnimatedCovers';
  static const _hidden = 'HiddenAnimatedCovers';

  final DownloadDatabase _owner;

  static String hiddenIdOf(Uri url) =>
      sha256.convert(utf8.encode('${url.host}${url.path}')).toString();

  static String keyFor({required String artist, required String album}) =>
      '${artist.trim().toLowerCase()}\n${album.trim().toLowerCase()}';

  Future<AnimatedCoverEntry?> get(String key) async {
    final db = await _owner.database;
    final rows = await db.query(
      _table,
      where: 'Key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    final url = row['Url'] as String?;
    return (
      url: url == null ? null : Uri.tryParse(url),
      checkedAt: DateTime.fromMicrosecondsSinceEpoch(row['CheckedAt']! as int),
    );
  }

  Future<void> put(String key, Uri? url) async {
    final db = await _owner.database;
    await db.insert(_table, {
      'Key': key,
      'Url': url?.toString(),
      'CheckedAt': DateTime.now().microsecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Set<String>> hiddenIds() async {
    final db = await _owner.database;
    final rows = await db.query(_hidden, columns: ['Id']);
    return {for (final row in rows) row['Id']! as String};
  }

  Future<void> hide(String id, DateTime at) async {
    final db = await _owner.database;
    await db.insert(_hidden, {
      'Id': id,
      'HiddenAt': at.toUtc().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> unhide(String id) async {
    final db = await _owner.database;
    await db.delete(_hidden, where: 'Id = ?', whereArgs: [id]);
  }

  Future<void> unhideAll() async {
    final db = await _owner.database;
    await db.delete(_hidden);
  }
}

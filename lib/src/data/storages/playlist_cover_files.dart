import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PlaylistCoverFiles {
  PlaylistCoverFiles({Future<Directory> Function()? directory})
    : _directory = directory ?? _defaultDirectory;

  final Future<Directory> Function() _directory;

  static Future<Directory> _defaultDirectory() async => Directory(
    p.join((await getApplicationSupportDirectory()).path, 'playlist_covers'),
  );

  Future<File> fileFor({
    required String serverId,
    required String userId,
    required String playlistId,
    required DateTime updatedAt,
  }) async {
    final directory = await _directory();
    final name =
        '${_hash(serverId)}_${_hash('$userId|$playlistId')}'
        '_${updatedAt.toUtc().millisecondsSinceEpoch}.png';
    return File(p.join(directory.path, name));
  }

  Future<File> generatedFileFor(String coverKey, {required int version}) async {
    final directory = await _directory();
    return File(
      p.join(directory.path, 'generated', 'v${version}_${_hash(coverKey)}.png'),
    );
  }

  Future<void> write(File file, List<int> bytes) async {
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(file.path);
  }

  Future<void> deleteOthers({
    required String serverId,
    required String userId,
    required String playlistId,
    File? keep,
  }) => _deleteWhere(
    '${_hash(serverId)}_${_hash('$userId|$playlistId')}_',
    keep: keep,
  );

  Future<void> deleteServer(String serverId) =>
      _deleteWhere('${_hash(serverId)}_');

  Future<void> _deleteWhere(String prefix, {File? keep}) async {
    final directory = await _directory();
    if (!directory.existsSync()) return;
    await for (final entity in directory.list()) {
      if (entity is! File) continue;
      if (!p.basename(entity.path).startsWith(prefix)) continue;
      if (keep != null && entity.path == keep.path) continue;
      try {
        await entity.delete();
      } on FileSystemException {
        continue;
      }
    }
  }

  static String _hash(String value) =>
      sha1.convert(utf8.encode(value)).toString().substring(0, 16);
}

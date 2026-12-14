import 'dart:io';

import 'package:jplayer/src/core/companion/companion_client.dart';
import 'package:path/path.dart' as p;

final _junk = RegExp(
  r'(^|/)(\.DS_Store|Thumbs\.db|desktop\.ini|\._[^/]*)$',
  caseSensitive: false,
);

bool isJunkPath(String relativePath) =>
    _junk.hasMatch(relativePath) || relativePath.startsWith('__MACOSX/');

UploadItem uploadItemForFile(File file, String relativePath, int length) =>
    UploadItem(
      relativePath: relativePath,
      length: length,
      read: (start, end) => file.openRead(start, end),
    );

Future<List<UploadItem>> collectPaths(Iterable<String> paths) async {
  final out = <UploadItem>[];
  for (final path in paths) {
    final type = FileSystemEntity.typeSync(path);
    if (type == FileSystemEntityType.directory) {
      final root = Directory(path);
      final parent = p.dirname(root.absolute.path);
      final entries = await root
          .list(recursive: true, followLinks: false)
          .where((e) => e is File)
          .cast<File>()
          .toList();
      entries.sort((a, b) => a.path.compareTo(b.path));
      for (final f in entries) {
        final rel = p.posix.joinAll(p.split(p.relative(f.path, from: parent)));
        if (isJunkPath(rel)) continue;
        out.add(uploadItemForFile(f, rel, await f.length()));
      }
    } else if (type == FileSystemEntityType.file) {
      final f = File(path);
      final rel = p.basename(path);
      if (isJunkPath(rel)) continue;
      out.add(uploadItemForFile(f, rel, await f.length()));
    }
  }
  return out;
}

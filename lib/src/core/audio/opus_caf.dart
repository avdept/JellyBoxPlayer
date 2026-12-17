import 'dart:io';
import 'dart:isolate';

import 'package:ogg_caf_converter/ogg_caf_converter.dart';
import 'package:path/path.dart' as p;

const _oggOpusContainers = {'ogg', 'oga', 'opus'};

bool isOggOpus({required String? container, required String? codec}) =>
    codec?.toLowerCase() == 'opus' &&
    _oggOpusContainers.contains(container?.toLowerCase());

Future<File> rewrapOpusToCaf(File source) async {
  final sourcePath = source.path;
  final targetPath = p.setExtension(sourcePath, '.caf');
  await Isolate.run(() async {
    final partial = File('$targetPath.part');
    try {
      final bytes = await File(sourcePath).readAsBytes();
      final caf = await OggCafConverter().convertOggBytesToCaf(bytes);
      await partial.writeAsBytes(caf, flush: true);
      await partial.rename(targetPath);
    } finally {
      if (partial.existsSync()) await partial.delete();
    }
    if (sourcePath != targetPath) await File(sourcePath).delete();
  });
  return File(targetPath);
}

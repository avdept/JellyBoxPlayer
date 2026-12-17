import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/opus_caf.dart';
import 'package:path/path.dart' as p;

Map<String, ByteData> _cafChunks(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final chunks = <String, ByteData>{};
  var offset = 8;
  while (offset + 12 <= bytes.length) {
    final type = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final size = data.getInt64(offset + 4);
    final start = offset + 12;
    final end = size < 0 ? bytes.length : start + size;
    chunks[type] = ByteData.sublistView(bytes, start, end);
    offset = end;
  }
  return chunks;
}

void main() {
  group('isOggOpus', () {
    test('- matches Opus in Ogg and .opus files only', () {
      expect(isOggOpus(container: 'ogg', codec: 'opus'), isTrue);
      expect(isOggOpus(container: 'opus', codec: 'opus'), isTrue);
      expect(isOggOpus(container: 'OGA', codec: 'Opus'), isTrue);
      expect(isOggOpus(container: 'ogg', codec: 'vorbis'), isFalse);
      expect(isOggOpus(container: 'm4a', codec: 'opus'), isFalse);
      expect(isOggOpus(container: 'ogg', codec: null), isFalse);
    });
  });

  group('rewrapOpusToCaf', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('opus_caf'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('- replaces the Ogg file with a CAF carrying the same Opus '
        'stream and its pre-skip', () async {
      final ogg = File(
        'test/fixtures/audio/tone.opus',
      ).copySync(p.join(dir.path, 'song-1.ogg'));

      final caf = await rewrapOpusToCaf(ogg);

      expect(caf.path, p.join(dir.path, 'song-1.caf'));
      expect(ogg.existsSync(), isFalse);
      expect(dir.listSync().map((e) => p.basename(e.path)), ['song-1.caf']);

      final bytes = caf.readAsBytesSync();
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'caff');
      final chunks = _cafChunks(bytes);
      final desc = chunks['desc']!;
      expect(desc.getFloat64(0), 48000);
      expect(
        String.fromCharCodes(Uint8List.sublistView(desc, 8, 12)),
        'opus',
      );
      expect(desc.getUint32(20), 960);
      expect(desc.getUint32(24), 2);
      final pakt = chunks['pakt']!;
      expect(pakt.getInt64(0), greaterThan(0));
      expect(pakt.getInt32(16), 312);
      expect(chunks['data']!.lengthInBytes, greaterThan(0));
    });

    test('- leaves the source alone when it is not Ogg', () async {
      final bogus = File(p.join(dir.path, 'song-2.ogg'))
        ..writeAsStringSync('not an ogg file');

      await expectLater(rewrapOpusToCaf(bogus), throwsA(anything));

      expect(bogus.existsSync(), isTrue);
      expect(File(p.join(dir.path, 'song-2.caf')).existsSync(), isFalse);
      expect(File(p.join(dir.path, 'song-2.caf.part')).existsSync(), isFalse);
    });
  });
}

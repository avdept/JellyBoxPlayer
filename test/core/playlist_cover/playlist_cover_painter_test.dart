import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';

void main() {
  test('painting a titled cover at zero size finishes', () {
    final design = PlaylistCoverDesign.initial('Road trip');
    for (final size in const [Size.zero, Size(0, 120), Size(120, 0)]) {
      final recorder = PictureRecorder();
      PlaylistCoverPainter(design).paint(Canvas(recorder), size);
      recorder.endRecording().dispose();
    }
  });
}

import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/domain/providers/studio_mode_provider.dart';
import 'package:screen_retriever/screen_retriever.dart';

Size fitWithin(Size size, Iterable<Size> areas) {
  var width = size.width;
  var height = size.height;
  for (final area in areas) {
    if (area.width <= 0 || area.height <= 0) continue;
    width = min(width, area.width);
    height = min(height, area.height);
  }
  return Size(width, height);
}

Future<List<Size>> visibleDisplayAreas() async {
  try {
    final displays = await screenRetriever.getAllDisplays();
    return [
      for (final display in displays) display.visibleSize ?? display.size,
    ];
  } on Object catch (error) {
    debugPrint('[Window] reading display sizes failed: $error');
    return const [];
  }
}

Future<Size> fittedMinWindowSize() async =>
    fitWithin(minWindowSize, await visibleDisplayAreas());

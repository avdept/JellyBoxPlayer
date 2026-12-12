import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/services/fallback_image.dart';

final _onePixel = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/iZk9HQAAAABJRU5ErkJggg==',
  ),
);

final _twoPixels = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAEUlEQVR4nGP4z8DwH4QZYAwAR8oH+WdZbrcAAAAASUVORK5CYII=',
  ),
);

final _broken = MemoryImage(Uint8List.fromList([1, 2, 3, 4]));

Future<int> _loadedWidth(ImageProvider provider) {
  final done = Completer<int>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (image, _) {
      if (!done.isCompleted) done.complete(image.image.width);
      image.dispose();
      stream.removeListener(listener);
    },
    onError: (error, _) {
      if (!done.isCompleted) done.completeError(error);
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  return done.future;
}

void main() {
  setUp(() => imageCache.clear());

  testWidgets('- shows the first image when it loads', (tester) async {
    final width = await tester.runAsync(
      () => _loadedWidth(FallbackImage(_onePixel, _twoPixels)),
    );

    expect(width, 1);
  });

  testWidgets('- shows the second image when the first fails', (tester) async {
    final width = await tester.runAsync(
      () => _loadedWidth(FallbackImage(_broken, _twoPixels)),
    );

    expect(width, 2);
  });

  testWidgets('- reports an error when both fail', (tester) async {
    final result = await tester.runAsync(
      () => _loadedWidth(
        FallbackImage(_broken, MemoryImage(Uint8List.fromList([5, 6]))),
      ).then<Object?>((width) => width, onError: (Object error) => error),
    );

    expect(result, isNot(isA<int>()));
  });
}

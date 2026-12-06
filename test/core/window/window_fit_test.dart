import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/window/window_fit.dart';

void main() {
  const preferred = Size(1280, 800);

  test('keeps the preferred size when every display is larger', () {
    expect(
      fitWithin(preferred, const [Size(2560, 1400), Size(1920, 1040)]),
      preferred,
    );
  });

  test('shrinks to a portrait display narrower than the preferred size', () {
    expect(
      fitWithin(preferred, const [Size(822.9, 1069.7)]),
      const Size(822.9, 800),
    );
  });

  test('fits the smallest display on each axis', () {
    expect(
      fitWithin(preferred, const [Size(2560, 1400), Size(1366, 728)]),
      const Size(1280, 728),
    );
  });

  test('ignores displays that report no size', () {
    expect(fitWithin(preferred, const [Size.zero]), preferred);
    expect(fitWithin(preferred, const []), preferred);
  });
}

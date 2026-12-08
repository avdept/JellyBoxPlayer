import 'dart:math';

import 'package:jplayer/src/core/enums/enums.dart';

const normalizationTargetOffsetDb = 4.0;

double normalizationFactor(
  VolumeNormalization mode, {
  double? trackGain,
  double? albumGain,
}) {
  final db = switch (mode) {
    VolumeNormalization.off => null,
    VolumeNormalization.track => trackGain,
    VolumeNormalization.album => albumGain ?? trackGain,
  };
  if (db == null) return 1;
  final shifted = db + normalizationTargetOffsetDb;
  if (shifted >= 0) return 1;
  return pow(10, shifted / 20).toDouble();
}

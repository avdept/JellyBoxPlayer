import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/normalization_gain.dart';
import 'package:jplayer/src/core/enums/enums.dart';

void main() {
  test('off ignores the gain', () {
    expect(
      normalizationFactor(VolumeNormalization.off, trackGain: -6),
      1,
    );
  });

  test('track mode aims 4 dB above the server target', () {
    expect(
      normalizationFactor(
        VolumeNormalization.track,
        trackGain: -10,
        albumGain: -6,
      ),
      closeTo(0.501, 0.001),
    );
  });

  test('album mode prefers the album gain', () {
    expect(
      normalizationFactor(
        VolumeNormalization.album,
        trackGain: -10,
        albumGain: -6,
      ),
      closeTo(0.794, 0.001),
    );
  });

  test('album mode falls back to the track gain', () {
    expect(
      normalizationFactor(VolumeNormalization.album, trackGain: -6),
      closeTo(0.794, 0.001),
    );
  });

  test('quiet songs are never boosted', () {
    expect(normalizationFactor(VolumeNormalization.track, trackGain: 4), 1);
  });

  test('songs within 4 dB of the server target play unchanged', () {
    expect(normalizationFactor(VolumeNormalization.track, trackGain: -3), 1);
  });

  test('songs without a gain play unchanged', () {
    expect(normalizationFactor(VolumeNormalization.album), 1);
  });
}

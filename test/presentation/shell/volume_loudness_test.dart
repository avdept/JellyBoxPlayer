import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/shell/device_volume.dart';

void main() {
  test('the level is grouped into silent, low, medium and high', () {
    expect(volumeLoudness(0), VolumeLoudness.silent);
    expect(volumeLoudness(0.2), VolumeLoudness.low);
    expect(volumeLoudness(0.34), VolumeLoudness.medium);
    expect(volumeLoudness(0.67), VolumeLoudness.high);
    expect(volumeLoudness(1), VolumeLoudness.high);
  });
}

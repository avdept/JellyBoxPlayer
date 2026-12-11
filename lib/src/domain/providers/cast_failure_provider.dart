import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class CastFailure {
  const CastFailure({
    required this.deviceName,
    required this.reported,
    this.takenOver = false,
    this.trackByTrack = false,
  });

  final String deviceName;
  final bool reported;
  final bool takenOver;
  final bool trackByTrack;

  String get message {
    if (trackByTrack) {
      return '$deviceName did not take the whole queue, so this device sends '
          'it one song at a time. Playback may stop when the phone locks.';
    }
    if (takenOver) {
      return '$deviceName is now playing something else — switched back to '
          'this device.';
    }
    return 'Unable to cast to $deviceName — switched back to this device.'
        '${reported ? ' An error report was submitted and Alex will look into '
                  'whether this device can be supported.' : ''}';
  }
}

class CastFailureNotifier extends Notifier<CastFailure?> {
  @override
  CastFailure? build() => null;

  void report(String deviceName, {bool takenOver = false}) =>
      state = CastFailure(
        deviceName: deviceName,
        reported: !takenOver && Sentry.isEnabled,
        takenOver: takenOver,
      );

  void reportTrackByTrack(String deviceName) => state = CastFailure(
    deviceName: deviceName,
    reported: false,
    trackByTrack: true,
  );

  void clear() => state = null;
}

final castFailureProvider = NotifierProvider<CastFailureNotifier, CastFailure?>(
  CastFailureNotifier.new,
);

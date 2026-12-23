import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/domain/providers/speaker_groups_provider.dart';

typedef VolumeSliderData = ({
  double level,
  VolumeLoudness loudness,
  bool silent,
  VoidCallback? onMute,
  ValueChanged<double>? onChanged,
  ValueChanged<double>? onChangeEnd,
});

enum VolumeLoudness { silent, low, medium, high }

VolumeLoudness volumeLoudness(double level) {
  if (level <= 0) return VolumeLoudness.silent;
  if (level < 0.34) return VolumeLoudness.low;
  if (level < 0.67) return VolumeLoudness.medium;
  return VolumeLoudness.high;
}

class DeviceVolume extends ConsumerWidget {
  const DeviceVolume({required this.builder, super.key});

  final Widget Function(BuildContext context, VolumeSliderData volume) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volume = ref.watch(deviceVolumeProvider);
    final notifier = ref.read(deviceVolumeProvider.notifier);
    return builder(context, (
      level: volume.effectiveLevel,
      loudness: volumeLoudness(volume.effectiveLevel),
      silent: volume.isSilent,
      onMute: () => unawaited(notifier.toggleMute()),
      onChanged: (value) => unawaited(notifier.setLevel(value, settle: false)),
      onChangeEnd: (value) => unawaited(notifier.setLevel(value)),
    ));
  }
}

class SpeakerVolume extends ConsumerWidget {
  const SpeakerVolume({
    required this.speakerId,
    required this.builder,
    super.key,
  });

  final String speakerId;
  final Widget Function(BuildContext context, VolumeSliderData volume) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volume = ref.watch(
      speakerGroupsProvider.select((state) => state.volumes[speakerId]),
    );
    final notifier = ref.read(speakerGroupsProvider.notifier);
    return builder(context, (
      level: (volume ?? 0) / 100,
      loudness: volumeLoudness((volume ?? 0) / 100),
      silent: false,
      onMute: null,
      onChanged: volume == null
          ? null
          : (value) => unawaited(
              notifier.setMemberVolume(speakerId, value, settle: false),
            ),
      onChangeEnd: volume == null
          ? null
          : (value) => unawaited(notifier.setMemberVolume(speakerId, value)),
    ));
  }
}

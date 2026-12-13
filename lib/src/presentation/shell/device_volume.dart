import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/domain/providers/speaker_groups_provider.dart';
import 'package:jplayer/src/domain/providers/volume_provider.dart';

typedef VolumeSliderData = ({
  double level,
  IconData icon,
  bool silent,
  VoidCallback? onMute,
  ValueChanged<double>? onChanged,
  ValueChanged<double>? onChangeEnd,
});

IconData volumeIcon(VolumeState volume) {
  if (volume.isSilent) return Icons.volume_off_rounded;
  if (volume.effectiveLevel < 0.34) return Icons.volume_mute_rounded;
  if (volume.effectiveLevel < 0.67) return Icons.volume_down_rounded;
  return Icons.volume_up_rounded;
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
      icon: volumeIcon(volume),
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
      icon: Icons.volume_down_rounded,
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

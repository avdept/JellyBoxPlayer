import 'package:flutter_chrome_cast/flutter_chrome_cast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/domain/playback/cast_playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/playback/upnp_playback_target.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/output_route_provider.dart';
import 'package:jplayer/src/domain/providers/speaker_groups_provider.dart';
import 'package:native_route_picker/native_route_picker.dart';

sealed class ActiveOutput {
  const ActiveOutput(this.name);

  final String name;
}

final class RemoteDeviceOutput extends ActiveOutput {
  const RemoteDeviceOutput(super.name, this.platform);

  final String platform;
}

final class SystemRouteOutput extends ActiveOutput {
  const SystemRouteOutput(super.name, this.kind);

  final OutputRouteKind kind;
}

final class UpnpOutput extends ActiveOutput {
  const UpnpOutput(super.name, this.renderer);

  final UpnpRenderer renderer;
}

final class CastOutput extends ActiveOutput {
  const CastOutput(super.name, this.device);

  final GoogleCastDevice device;
}

final class OtherOutput extends ActiveOutput {
  const OtherOutput(super.name);
}

final activeOutputProvider = Provider<ActiveOutput?>((ref) {
  final elsewhere = ref.watch(remoteRendererProvider);
  if (elsewhere != null) {
    return RemoteDeviceOutput(elsewhere.name, elsewhere.platform);
  }
  final target = ref.watch(playbackTargetProvider);
  if (target.kind == PlaybackTargetKind.local) {
    final route = ref.watch(externalOutputRouteProvider);
    return route == null ? null : SystemRouteOutput(route.name, route.kind);
  }
  return switch (target) {
    UpnpPlaybackTarget() => UpnpOutput(
      _speakerGroupName(ref, target),
      target.renderer,
    ),
    CastPlaybackTarget() => CastOutput(target.name, target.device),
    _ => OtherOutput(target.name),
  };
});

String _speakerGroupName(Ref ref, UpnpPlaybackTarget target) {
  final group = ref.watch(
    speakerGroupsProvider.select(
      (state) => state.topology.groupOf(target.id),
    ),
  );
  final others = (group?.visibleMembers.length ?? 1) - 1;
  return others > 0 ? '${target.name} + $others' : target.name;
}

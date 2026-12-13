import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_chrome_cast/flutter_chrome_cast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/cast/cast_runtime.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/domain/playback/cast_playback_target.dart';
import 'package:jplayer/src/domain/playback/control_point_host_provider.dart';
import 'package:jplayer/src/domain/playback/output_controller.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/playback/speaker_clusters.dart';
import 'package:jplayer/src/domain/playback/upnp_playback_target.dart';
import 'package:jplayer/src/domain/providers/active_output_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cast_devices_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/output_route_provider.dart';
import 'package:jplayer/src/domain/providers/saved_renderers_provider.dart';
import 'package:jplayer/src/domain/providers/speaker_groups_provider.dart';
import 'package:jplayer/src/domain/providers/upnp_renderers_provider.dart';
import 'package:jplayer/src/providers/diagnostics_provider.dart';
import 'package:native_route_picker/native_route_picker.dart';
import 'package:optional_features/jellybox_cloud.dart';
import 'package:optional_features/upnp_quirks.dart';

typedef PlayOnTap = void Function(BuildContext row);

sealed class PlayOnEntry {
  const PlayOnEntry();
}

final class PlayOnTarget extends PlayOnEntry {
  const PlayOnTarget({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.badge,
    this.image,
    this.subtitle,
    this.busy = false,
    this.action,
  });

  final IconData icon;
  final IconData? badge;
  final Uri? image;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool busy;
  final PlayOnAction? action;
  final PlayOnTap? onTap;
}

enum PlayOnActionKind { join, leave, forget }

final class PlayOnAction {
  const PlayOnAction({required this.kind, required this.onPressed});

  final PlayOnActionKind kind;
  final VoidCallback onPressed;
}

final class PlayOnVolume extends PlayOnEntry {
  const PlayOnVolume();
}

final class PlayOnSpeakerVolume extends PlayOnEntry {
  const PlayOnSpeakerVolume(this.speakerId);

  final String speakerId;
}

final class PlayOnCaption extends PlayOnEntry {
  const PlayOnCaption(this.text);

  final String text;
}

final class PlayOnGroup extends PlayOnEntry {
  const PlayOnGroup({required this.highlighted, required this.entries});

  final bool highlighted;
  final List<PlayOnEntry> entries;
}

final class PlayOnEmpty extends PlayOnEntry {
  const PlayOnEmpty(this.text);

  final String text;
}

typedef PlayOnModel = ({
  bool scanning,
  VoidCallback onRescan,
  VoidCallback? onShare,
  List<PlayOnEntry> entries,
});

const IconData _castBadge = Icons.cast;
const IconData _dlnaBadge = Icons.settings_input_antenna;

class PlayOnHost extends ConsumerStatefulWidget {
  const PlayOnHost({
    required this.onDone,
    required this.confirmShare,
    required this.builder,
    this.connectCloud,
    this.addRenderer,
    super.key,
  });

  final VoidCallback onDone;
  final Future<void> Function(BuildContext context)? connectCloud;
  final Future<void> Function(BuildContext context)? addRenderer;
  final Future<bool?> Function(BuildContext context, int count) confirmShare;
  final Widget Function(BuildContext context, PlayOnModel model) builder;

  @override
  ConsumerState<PlayOnHost> createState() => _PlayOnHostState();
}

class _PlayOnHostState extends ConsumerState<PlayOnHost> {
  CastDevicesNotifier? _cast;
  SpeakerGroupsNotifier? _household;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cast = ref.read(castDevicesProvider.notifier);
      _cast = cast;
      cast.start();
      final household = ref.read(speakerGroupsProvider.notifier);
      _household = household;
      household.watch();
      unawaited(ref.read(upnpRenderersProvider.notifier).refresh());
    });
  }

  @override
  void dispose() {
    _cast?.stop();
    _household?.unwatch();
    super.dispose();
  }

  OutputController get _outputs => ref.read(outputControllerProvider);

  String? _failedHandoff;
  String? _connecting;

  void _selectLocal() {
    unawaited(_outputs.playHere());
    widget.onDone();
  }

  void _connectCloud() {
    final navigator = Navigator.of(context, rootNavigator: true);
    widget.onDone();
    final connect = widget.connectCloud;
    if (connect != null) unawaited(connect(navigator.context));
  }

  Future<void> _handOffTo(ConductorDevice device) async {
    setState(() => _failedHandoff = null);
    final taken = await _outputs.handOffTo(device);
    if (!mounted) return;
    if (taken) {
      widget.onDone();
    } else {
      setState(() => _failedHandoff = device.id);
    }
  }

  String _deviceSubtitle(ConductorDevice device, CloudState conductor) {
    if (conductor.handingOffTo == device.id) {
      return device.isOnline ? 'Connecting…' : 'Waking up…';
    }
    if (_failedHandoff == device.id) {
      return conductor.error ?? 'Could not take over';
    }
    if (device.isRenderer && _sessionFromAnotherServer) {
      return 'Playing on a different server';
    }
    if (_onAnotherServer(device)) return 'Connected to a different server';
    if (device.isRenderer) return 'Playing';
    return device.isOnline ? 'Your device' : 'Asleep';
  }

  bool _onAnotherServer(ConductorDevice device) =>
      ref.read(cloudProvider.notifier).sameBackend(device) == false;

  bool get _sessionFromAnotherServer => !ref.watch(remoteSessionOursProvider);

  void _selectRenderer(UpnpRenderer renderer) =>
      unawaited(_connectTo(UpnpPlaybackTarget(renderer)));

  void _selectCastDevice(GoogleCastDevice device) =>
      unawaited(_connectTo(CastPlaybackTarget(device)));

  Future<void> _connectTo(PlaybackTarget target) async {
    setState(() => _connecting = target.id);
    await _outputs.playOn(target);
    if (!mounted) return;
    final active = ref.read(playbackTargetProvider);
    if (active.id == target.id && active.state.status != PlaybackStatus.error) {
      widget.onDone();
      return;
    }
    setState(() => _connecting = null);
  }

  Future<void> _selectCluster(SpeakerCluster cluster) async {
    final coordinator = cluster.coordinator;
    if (coordinator != null) return _selectRenderer(coordinator);
    final location = cluster.coordinatorLocation;
    if (location == null) return;
    final placeholder = cluster.members.first.id;
    setState(() => _connecting = placeholder);
    final described = await ref
        .read(upnpControlPointProvider)
        .describe(location);
    if (!mounted) return;
    setState(() => _connecting = null);
    if (described == null) return;
    ref.read(upnpRenderersProvider.notifier).adopt(described);
    await _connectTo(UpnpPlaybackTarget(described));
  }

  void _join(UpnpRenderer renderer) =>
      unawaited(ref.read(speakerGroupsProvider.notifier).join(renderer.id));

  void _leave(UpnpRenderer renderer) =>
      unawaited(ref.read(speakerGroupsProvider.notifier).leave(renderer.id));

  void _addByAddress() {
    final navigator = Navigator.of(context, rootNavigator: true);
    widget.onDone();
    final add = widget.addRenderer;
    if (add != null) unawaited(add(navigator.context));
  }

  void _forget(String udn) {
    ref.read(savedRenderersProvider.notifier).remove(udn);
    ref.read(upnpRenderersProvider.notifier).forget(udn);
  }

  bool get _manualDevices =>
      ref.watch(settingProvider(AppSetting.manualDlnaDevices));

  PlayOnAction? _forgetAction(UpnpRenderer renderer, {required bool selected}) {
    if (selected || !_manualDevices) return null;
    if (!ref.watch(savedRenderersProvider).any((s) => s.udn == renderer.id)) {
      return null;
    }
    return PlayOnAction(
      kind: PlayOnActionKind.forget,
      onPressed: () => _forget(renderer.id),
    );
  }

  void _rescan() {
    _cast?.refresh();
    unawaited(ref.read(upnpRenderersProvider.notifier).refresh());
  }

  Future<void> _shareDevices(List<UpnpRenderer> renderers) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final diagnostics = ref.read(diagnosticsProvider);
    final payload = deviceReportPayload(renderers);

    widget.onDone();
    final confirmed = await widget.confirmShare(context, renderers.length);
    if (confirmed != true) return;

    await diagnostics.report(upnpDeviceReportMessage, data: payload);
    messenger?.showSnackBar(
      const SnackBar(content: Text('Device list sent. Thank you!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(playbackTargetProvider);
    final household = ref.watch(speakerGroupsProvider);
    final discovery = ref.watch(upnpRenderersProvider);
    final cast = ref.watch(castDevicesProvider);
    final conductor = ref.watch(cloudProvider);
    final host = ref.watch(controlPointHostProvider);
    final scanning = discovery.scanning || cast.scanning;
    final renderers = visibleRenderers(
      discovery.renderers,
      castDevices: cast.devices,
      host: host,
      activeId: active.id,
    );
    final elsewhere = ref.watch(remoteRendererProvider);
    final onThisDevice =
        active.kind == PlaybackTargetKind.local && elsewhere == null;
    final route = onThisDevice ? ref.watch(externalOutputRouteProvider) : null;
    final sharedNames = _sharedNames(renderers);
    final unreached = _manualDevices
        ? [
            for (final saved in ref.watch(savedRenderersProvider))
              if (!discovery.renderers.any((r) => r.id == saved.udn)) saved,
          ]
        : const <SavedRenderer>[];

    final entries = <PlayOnEntry>[
      if (route == null)
        PlayOnTarget(
          icon: _thisDeviceIcon,
          title: 'This device',
          selected: onThisDevice,
          onTap: (_) => _selectLocal(),
        ),
      if (widget.connectCloud != null &&
          ref.watch(cloudAvailableProvider) &&
          conductor.account == null &&
          !ref.watch(settingProvider(AppSetting.hideContinuityInCastPicker)))
        PlayOnTarget(
          icon: Icons.cloud_off_outlined,
          title: 'Continuity not available',
          subtitle: 'Tap to connect',
          selected: false,
          onTap: (_) => _connectCloud(),
        ),
      for (final device in conductor.targets) ...[
        PlayOnTarget(
          icon: conductorDeviceIcon(device.platform),
          title: device.name,
          subtitle: _deviceSubtitle(device, conductor),
          selected: device.id == elsewhere?.id,
          busy: conductor.handingOffTo == device.id,
          onTap:
              device.isRenderer ||
                  conductor.handingOffTo == device.id ||
                  _onAnotherServer(device)
              ? null
              : (_) => unawaited(_handOffTo(device)),
        ),
        if (device.id == elsewhere?.id) const PlayOnVolume(),
      ],
      for (final device in cast.devices) ...[
        PlayOnTarget(
          icon: castDeviceIcon(device),
          badge: _castBadge,
          title: device.friendlyName,
          subtitle: ['Chromecast', ?device.modelName].join(' · '),
          selected: elsewhere == null && active.id == 'cast:${device.deviceID}',
          busy: _connecting == 'cast:${device.deviceID}',
          onTap: _connecting != null ? null : (_) => _selectCastDevice(device),
        ),
        if (elsewhere == null && active.id == 'cast:${device.deviceID}')
          const PlayOnVolume(),
      ],
      ..._speakerSection(
        renderers,
        household,
        active: elsewhere == null ? active : null,
        host: host,
        sharedNames: sharedNames,
      ),
      for (final renderer in renderers)
        if (!renderer.isGroupable) ...[
          _rendererTarget(
            renderer,
            selected: elsewhere == null && active.id == renderer.id,
            host: host,
            sharedNames: sharedNames,
          ),
          if (elsewhere == null && active.id == renderer.id)
            const PlayOnVolume(),
        ],
      for (final saved in unreached)
        PlayOnTarget(
          icon: Icons.speaker,
          badge: _dlnaBadge,
          title: saved.name,
          subtitle: discovery.scanning
              ? 'Looking for it at ${saved.host}…'
              : 'Not reachable at ${saved.host}',
          selected: false,
          action: PlayOnAction(
            kind: PlayOnActionKind.forget,
            onPressed: () => _forget(saved.udn),
          ),
          onTap: null,
        ),
      if (renderers.isEmpty &&
          cast.devices.isEmpty &&
          conductor.targets.isEmpty &&
          unreached.isEmpty &&
          !scanning)
        PlayOnEmpty(
          castSupported
              ? 'No Cast or DLNA devices found on this network.'
              : 'No DLNA devices found on this network.',
        ),
      if (_manualDevices && widget.addRenderer != null)
        PlayOnTarget(
          icon: Icons.add,
          title: 'Add DLNA device by address',
          selected: false,
          onTap: (_) => _addByAddress(),
        ),
      if (NativeRoutePicker.isSupported) ...[
        PlayOnTarget(
          icon: route == null ? Icons.airplay : outputRouteIcon(route.kind),
          title: 'AirPlay & Bluetooth',
          subtitle: route?.name,
          selected: route != null,
          onTap: _showSystemOutputs,
        ),
        if (route != null) const PlayOnVolume(),
      ],
    ];

    return widget.builder(context, (
      scanning: scanning,
      onRescan: _rescan,
      onShare: discovery.scanning || discovery.renderers.isEmpty
          ? null
          : () => _shareDevices(discovery.renderers),
      entries: entries,
    ));
  }

  void _showSystemOutputs(BuildContext row) {
    final box = row.findRenderObject() as RenderBox?;
    final anchor = box?.localToGlobal(box.size.center(Offset.zero));
    if (ref.read(playingElsewhereProvider)) unawaited(_outputs.playHere());
    widget.onDone();
    unawaited(NativeRoutePicker.showOutputSwitcher(anchor: anchor));
  }

  static Set<String> _sharedNames(List<UpnpRenderer> renderers) {
    final seen = <String>{};
    return {
      for (final renderer in renderers)
        if (!seen.add(renderer.name)) renderer.name,
    };
  }

  static String _dlnaSubtitle(UpnpRenderer renderer, Set<String> sharedNames) =>
      [
        'DLNA',
        if (sharedNames.contains(renderer.name)) renderer.host,
        ?renderer.model,
      ].join(' · ');

  List<PlayOnEntry> _speakerSection(
    List<UpnpRenderer> renderers,
    SpeakerGroupsState household, {
    required PlaybackTarget? active,
    required ControlPointHost host,
    required Set<String> sharedNames,
  }) {
    final clusters = speakerClusters(renderers, household.topology);
    if (clusters.isEmpty) return const [];
    final activeId = active is UpnpPlaybackTarget && active.renderer.isGroupable
        ? active.id
        : null;

    return [
      for (final cluster in clusters)
        ..._speakerCluster(
          cluster,
          household,
          activeId: activeId,
          isActive: activeId != null && cluster.contains(activeId),
          host: host,
          sharedNames: sharedNames,
        ),
    ];
  }

  List<PlayOnEntry> _speakerCluster(
    SpeakerCluster cluster,
    SpeakerGroupsState household, {
    required String? activeId,
    required bool isActive,
    required ControlPointHost host,
    required Set<String> sharedNames,
  }) {
    final together = cluster.members.length > 1;
    final entries = <PlayOnEntry>[
      if (isActive && together) ...[
        const PlayOnCaption('Group volume'),
        const PlayOnVolume(),
      ],
      for (final renderer in cluster.members) ...[
        _speakerTarget(
          renderer,
          cluster,
          household,
          selected: renderer.id == activeId,
          isActive: isActive,
          canJoin: activeId != null && !isActive,
          host: host,
          sharedNames: sharedNames,
        ),
        if (isActive && together) PlayOnSpeakerVolume(renderer.id),
        if (isActive && !together && renderer.id == activeId)
          const PlayOnVolume(),
      ],
    ];
    if (!together) return entries;
    return [PlayOnGroup(highlighted: isActive, entries: entries)];
  }

  PlayOnTarget _speakerTarget(
    UpnpRenderer renderer,
    SpeakerCluster cluster,
    SpeakerGroupsState household, {
    required bool selected,
    required bool isActive,
    required bool canJoin,
    required ControlPointHost host,
    required Set<String> sharedNames,
  }) {
    final blocked = castingBlockedReason(
      deviceHoldsQueue: renderer.holdsQueue,
      host: host,
    );
    final busy =
        _connecting == renderer.id || household.busy.contains(renderer.id);
    final isCoordinator = renderer.id == cluster.coordinator?.id;

    PlayOnAction? action;
    if (!busy && canJoin && blocked == null) {
      action = PlayOnAction(
        kind: PlayOnActionKind.join,
        onPressed: () => _join(renderer),
      );
    } else if (!busy && isActive && !selected) {
      action = PlayOnAction(
        kind: PlayOnActionKind.leave,
        onPressed: () => _leave(renderer),
      );
    } else if (!busy && !isActive) {
      action = _forgetAction(renderer, selected: selected);
    }

    final subtitle = cluster.members.length > 1 || !isCoordinator
        ? renderer.model
        : _dlnaSubtitle(renderer, sharedNames);

    return PlayOnTarget(
      icon: rendererIcon(renderer),
      image: renderer.iconUrl,
      badge: _dlnaBadge,
      title: renderer.name,
      subtitle: blocked ?? subtitle,
      selected: selected,
      busy: busy,
      action: action,
      onTap: blocked != null || _connecting != null
          ? null
          : isActive
          ? (_) => widget.onDone()
          : (_) => unawaited(_selectCluster(cluster)),
    );
  }

  PlayOnTarget _rendererTarget(
    UpnpRenderer renderer, {
    required bool selected,
    required ControlPointHost host,
    required Set<String> sharedNames,
  }) {
    final blocked = castingBlockedReason(
      deviceHoldsQueue: renderer.holdsQueue,
      host: host,
    );

    return PlayOnTarget(
      icon: rendererIcon(renderer),
      badge: _dlnaBadge,
      title: renderer.name,
      subtitle: blocked ?? _dlnaSubtitle(renderer, sharedNames),
      selected: selected,
      busy: _connecting == renderer.id,
      action: _forgetAction(renderer, selected: selected),
      onTap: blocked == null && _connecting == null
          ? (_) => _selectRenderer(renderer)
          : null,
    );
  }

  IconData get _thisDeviceIcon {
    if (Platform.isIOS) return Icons.phone_iphone;
    if (Platform.isAndroid) return Icons.smartphone;
    return Icons.laptop_mac;
  }
}

IconData activeOutputIcon(ActiveOutput output) => switch (output) {
  RemoteDeviceOutput(:final platform) => conductorDeviceIcon(platform),
  SystemRouteOutput(:final kind) => outputRouteIcon(kind),
  UpnpOutput(:final renderer) => rendererIcon(renderer),
  CastOutput(:final device) => castDeviceIcon(device),
  OtherOutput() => Icons.speaker,
};

IconData conductorDeviceIcon(String platform) => switch (platform) {
  'ios' => Icons.phone_iphone,
  'android' => Icons.phone_android,
  'androidtv' => Icons.tv_rounded,
  'macos' => Icons.laptop_mac,
  'windows' => Icons.laptop_windows,
  'linux' => Icons.computer,
  _ => Icons.devices_other,
};

IconData outputRouteIcon(OutputRouteKind kind) => switch (kind) {
  OutputRouteKind.airPlay => Icons.airplay,
  OutputRouteKind.bluetooth => Icons.bluetooth_audio,
  OutputRouteKind.wired => Icons.headphones,
  OutputRouteKind.car => Icons.directions_car,
  OutputRouteKind.builtIn || OutputRouteKind.other => Icons.speaker,
};

List<UpnpRenderer> visibleRenderers(
  List<UpnpRenderer> renderers, {
  required List<GoogleCastDevice> castDevices,
  required ControlPointHost host,
  String? activeId,
}) => [
  for (final renderer in renderers)
    if (renderer.id == activeId ||
        castingBlockedReason(
              deviceHoldsQueue: renderer.holdsQueue,
              host: host,
            ) ==
            null ||
        !castDevices.any((device) => _sameEndDevice(device, renderer)))
      renderer,
];

bool _sameEndDevice(GoogleCastDevice device, UpnpRenderer renderer) {
  final ip = device.ipAddress;
  if (ip != null && ip.isNotEmpty) return ip == renderer.host;
  return _plainName(device.friendlyName) == _plainName(renderer.name);
}

String _plainName(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

IconData castDeviceIcon(GoogleCastDevice device) {
  final haystack = [
    device.friendlyName,
    device.modelName ?? '',
  ].join(' ').toLowerCase();

  if (haystack.contains('tv') ||
      haystack.contains('display') ||
      haystack.contains('chromecast') ||
      haystack.contains('shield')) {
    return Icons.tv;
  }
  return Icons.speaker;
}

IconData rendererIcon(UpnpRenderer renderer) {
  final haystack = [
    renderer.name,
    renderer.model ?? '',
    renderer.device.deviceType,
  ].join(' ').toLowerCase();

  if (haystack.contains('tv') ||
      haystack.contains('display') ||
      haystack.contains('screen') ||
      haystack.contains('bravia') ||
      haystack.contains('roku')) {
    return Icons.tv;
  }
  if (haystack.contains('receiver') ||
      haystack.contains('amplifier') ||
      haystack.contains('denon') ||
      haystack.contains('yamaha') ||
      haystack.contains('marantz')) {
    return Icons.settings_input_component;
  }
  return Icons.speaker;
}

const upnpDeviceReportMessage = 'upnp device report';

Map<String, Object?> deviceReportPayload(List<UpnpRenderer> renderers) => {
  'devices': [
    for (final renderer in renderers) _reportEntry(renderer),
  ],
};

Map<String, Object?> _reportEntry(UpnpRenderer renderer) {
  final fingerprint = renderer.fingerprint;
  return {
    'manufacturer': fingerprint.manufacturer,
    'modelName': fingerprint.modelName,
    'modelNumber': fingerprint.modelNumber,
    'deviceType': fingerprint.deviceType,
    'hasFriendlyName': fingerprint.friendlyName != null,
    'hasRoomName': renderer.device.roomName != null,
    'services': {
      for (final service in fingerprint.services) service: true,
    },
    'actions': {for (final action in fingerprint.actions) action: true},
    'sinkMimeTypes': {
      for (final mimeType in fingerprint.sinkMimeTypes) mimeType: true,
    },
    'queue': renderer.queueKind.name,
    'queueDriven': renderer.holdsQueue,
    'groups': renderer.isGroupable,
    'quirks': renderer.quirks.toJson(),
    'rules': rulesFor(fingerprint).map((rule) => rule.name).toList(),
  };
}

const shareDevicesTitle = 'Share what JellyBox found?';

String shareDevicesMessage(int count) => count == 1
    ? 'Send the details of the DLNA device on your network? It stays '
          'private and is only used to build proper support for '
          'different manufacturers.'
    : 'Send the details of the $count DLNA devices on your network? It '
          'stays private and is only used to build proper support for '
          'different manufacturers.';

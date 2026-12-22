import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/playback/cast_playback_target.dart';
import 'package:jplayer/src/domain/playback/control_point_host_provider.dart';
import 'package:jplayer/src/domain/playback/output_controller.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/playback/speaker_clusters.dart';
import 'package:jplayer/src/domain/playback/upnp_playback_target.dart';
import 'package:jplayer/src/domain/providers/active_output_provider.dart';
import 'package:jplayer/src/domain/providers/cast_devices_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/domain/providers/speaker_groups_provider.dart';
import 'package:jplayer/src/domain/providers/upnp_renderers_provider.dart';
import 'package:optional_features/upnp_quirks.dart';

typedef OutputRouteSender =
    Future<void> Function(String method, [Map<String, Object?>? arguments]);

class AndroidOutputRoute {
  AndroidOutputRoute(this._ref, {OutputRouteSender? send})
    : _send = send ?? _channelSend {
    _ref
      ..listen(playbackTargetProvider, (_, _) => _schedule())
      ..listen(cloudProvider, (_, _) => _schedule())
      ..listen(speakerGroupsProvider, (_, _) => _schedule())
      ..listen(upnpRenderersProvider, (_, _) => _schedule())
      ..listen(castDevicesProvider, (_, _) => _schedule())
      ..listen(deviceVolumeProvider, (_, _) => _schedule());
    _schedule();
  }

  static const volumeMax = 100;
  static const scanEvery = Duration(seconds: 30);
  static const castScanFor = Duration(seconds: 15);
  static const _channel = MethodChannel('jellybox/output_route');

  static void initialize(ProviderContainer ref) {
    if (!Platform.isAndroid) return;
    final route = AndroidOutputRoute(ref);
    _channel.setMethodCallHandler(route.handleCall);
  }

  final ProviderContainer _ref;
  final OutputRouteSender _send;
  bool _scheduled = false;
  String? _sent;
  String? _current;
  String? _picked;
  DateTime? _scannedAt;
  Timer? _castScan;

  static Future<void> _channelSend(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      return;
    } on PlatformException catch (error) {
      debugPrint('[OutputRoute] $method failed: $error');
    }
  }

  Future<void> handleCall(MethodCall call) async {
    switch (call.method) {
      case 'setVolume':
        final level = (call.arguments as num?)?.toDouble();
        if (level == null) return;
        await _ref.read(deviceVolumeProvider.notifier).setLevel(level);
      case 'phoneSelected':
        if (_current == null || _current != call.arguments) return;
        _picked = null;
        await _ref.read(outputControllerProvider).playHere();
      case 'outputSelected':
        final id = call.arguments as String?;
        if (id == null || id == _current) return;
        await _playOn(id);
      case 'scan':
        _scan();
    }
  }

  Future<void> _playOn(String id) async {
    _picked = id;
    _schedule();
    final outputs = _ref.read(outputControllerProvider);
    try {
      if (id.startsWith(_linkPrefix)) {
        final deviceId = id.substring(_linkPrefix.length);
        final device = _ref
            .read(cloudProvider)
            .targets
            .where((device) => device.id == deviceId)
            .firstOrNull;
        if (device != null) await outputs.handOffTo(device);
        return;
      }
      final cast = _ref
          .read(castDevicesProvider)
          .devices
          .where((device) => 'cast:${device.deviceID}' == id)
          .firstOrNull;
      if (cast != null) {
        await outputs.playOn(CastPlaybackTarget(cast));
        return;
      }
      final renderer = _ref
          .read(upnpRenderersProvider)
          .renderers
          .where((renderer) => renderer.id == id)
          .firstOrNull;
      if (renderer != null) await outputs.playOn(UpnpPlaybackTarget(renderer));
    } finally {
      if (_picked == id) _picked = null;
      _schedule();
    }
  }

  void _scan() {
    final now = DateTime.now();
    final last = _scannedAt;
    if (last != null && now.difference(last) < scanEvery) return;
    _scannedAt = now;
    unawaited(_ref.read(upnpRenderersProvider.notifier).refresh());
    final cast = _ref.read(castDevicesProvider.notifier)..refresh();
    _castScan?.cancel();
    _castScan = Timer(castScanFor, cast.stop);
  }

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    scheduleMicrotask(_sync);
  }

  void _sync() {
    _scheduled = false;
    final active = _currentRoute(_ref.read(activeOutputProvider));
    final routes = _routes();
    if (active != null) {
      routes
        ..removeWhere((route) => route.id == active.id)
        ..insert(0, active);
    }
    final current = _picked ?? active?.id;
    final volume = _ref.read(deviceVolumeProvider).effectiveLevel;
    final message = <String, Object?>{
      'routes': [
        for (final route in routes) {'id': route.id, 'name': route.name},
      ],
      'current': current,
      'volume': (volume * volumeMax).round().clamp(0, volumeMax),
    };
    final encoded = jsonEncode(message);
    _current = current;
    if (encoded == _sent) return;
    _sent = encoded;
    unawaited(_send('publish', message));
  }

  static const _linkPrefix = 'link:';

  ({String id, String name})? _currentRoute(ActiveOutput? output) {
    final id = switch (output) {
      null || SystemRouteOutput() => null,
      RemoteDeviceOutput() => switch (_ref.read(remoteRendererProvider)) {
        final device? => '$_linkPrefix${device.id}',
        null => null,
      },
      UpnpOutput() || CastOutput() || OtherOutput() => _ref
          .read(playbackTargetProvider)
          .id,
    };
    if (id == null || output == null) return null;
    return (id: id, name: output.name);
  }

  List<({String id, String name})> _routes() {
    final host = _ref.read(controlPointHostProvider);
    final renderers = [
      for (final renderer in _ref.read(upnpRenderersProvider).renderers)
        if (castingSupported(
          deviceHoldsQueue: renderer.holdsQueue,
          host: host,
        ))
          renderer,
    ];
    final topology = _ref.read(speakerGroupsProvider).topology;
    final cloud = _ref.read(cloudProvider);
    final cloudNotifier = _ref.read(cloudProvider.notifier);
    return [
      for (final device in cloud.targets)
        if (!device.isSelf && cloudNotifier.sameBackend(device) != false)
          (id: '$_linkPrefix${device.id}', name: device.name),
      for (final device in _ref.read(castDevicesProvider).devices)
        (id: 'cast:${device.deviceID}', name: device.friendlyName),
      for (final cluster in speakerClusters(renderers, topology))
        if (cluster.coordinator case final coordinator?)
          (id: coordinator.id, name: cluster.name),
      for (final renderer in renderers)
        if (!renderer.isGroupable) (id: renderer.id, name: renderer.name),
    ];
  }
}

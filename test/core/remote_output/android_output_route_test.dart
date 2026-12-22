import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/platform/volume_keys.dart';
import 'package:jplayer/src/core/remote_output/android_output_route.dart';
import 'package:jplayer/src/core/upnp/av_transport.dart';
import 'package:jplayer/src/core/upnp/upnp_device.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/system_volume_provider.dart';
import 'package:jplayer/src/domain/providers/upnp_renderers_provider.dart';
import 'package:jplayer/src/domain/providers/volume_keys_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:optional_features/jellybox_cloud.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubPlayback extends StateNotifier<PlaybackState>
    implements PlaybackNotifier {
  _StubPlayback() : super(PlaybackState.initial());

  final switched = <String>[];

  @override
  Future<void> switchTarget(
    PlaybackTarget to, {
    bool carryQueue = true,
  }) async => switched.add(to.id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubCloud extends StateNotifier<CloudState> implements CloudNotifier {
  _StubCloud() : super(const CloudState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTarget implements PlaybackTarget {
  _FakeTarget({required this.id, required this.kind, required this.name});

  @override
  final String id;
  @override
  final PlaybackTargetKind kind;
  @override
  final String name;

  final applied = <double>[];

  @override
  Future<void> setVolume(double level) async => applied.add(level);

  @override
  Future<double?> currentVolume() async => applied.lastOrNull;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockAvTransport extends Mock implements AvTransport {}

class _FakeKeys implements HardwareVolumeKeys {
  @override
  Stream<VolumeKey> get presses => const Stream.empty();

  @override
  Future<void> setCapture(bool enabled) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _StubPlayback playback;
  late List<String> sent;
  late AndroidOutputRoute route;
  final tv = _FakeTarget(
    id: 'uuid:samsung',
    kind: PlaybackTargetKind.upnp,
    name: 'Samsung 32',
  );

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  String describe(Map<String, Object?>? message) {
    final routes = [
      for (final route in message!['routes']! as List<Object?>)
        (route! as Map<String, Object?>)['name'],
    ];
    return '${routes.join(', ')} | current ${message['current']} '
        '| volume ${message['volume']}';
  }

  UpnpRenderer renderer(String udn, String name) => UpnpRenderer(
    device: UpnpDevice(
      udn: udn,
      friendlyName: name,
      deviceType: 'urn:schemas-upnp-org:device:MediaRenderer:1',
      location: Uri.parse('http://192.168.0.20:49152/description.xml'),
      services: const [],
    ),
    avTransport: _MockAvTransport(),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tv.applied.clear();
    sent = [];
    playback = _StubPlayback();
    container = ProviderContainer(
      overrides: [
        cloudProvider.overrideWith((_) => _StubCloud()),
        remoteRendererProvider.overrideWithValue(null),
        usesSystemVolumeProvider.overrideWithValue(true),
        appSettingsProvider.overrideWith((_) => AppSettingsNotifier(prefs)),
        localPlaybackTargetProvider.overrideWithValue(
          _FakeTarget(
            id: 'phone',
            kind: PlaybackTargetKind.local,
            name: 'Phone',
          ),
        ),
        playbackProvider.overrideWith((_) => playback),
        hardwareVolumeKeysProvider.overrideWithValue(_FakeKeys()),
      ],
    );
    addTearDown(container.dispose);
    route = AndroidOutputRoute(
      container,
      send: (method, [arguments]) async => sent.add(describe(arguments)),
    );
    await pump();
  });

  Future<void> castTo(PlaybackTarget target) async {
    container.read(playbackTargetProvider.notifier).select(target);
    await pump();
  }

  test('- lists what the phone can play on and names the current output',
      () async {
    container
        .read(upnpRenderersProvider.notifier)
        .adopt(renderer('uuid:kitchen', 'Kitchen'));
    await pump();
    expect(sent.last, 'Kitchen | current null | volume 100');

    await castTo(tv);
    await container.read(deviceVolumeProvider.notifier).setLevel(0.3);
    await pump();
    expect(sent.last, 'Samsung 32, Kitchen | current uuid:samsung | volume 30');

    await castTo(container.read(localPlaybackTargetProvider));
    expect(sent.last, startsWith('Kitchen | current null'));
  });

  test('- picking a speaker in the system output switcher plays there',
      () async {
    container
        .read(upnpRenderersProvider.notifier)
        .adopt(renderer('uuid:kitchen', 'Kitchen'));
    await pump();

    await route.handleCall(const MethodCall('outputSelected', 'uuid:kitchen'));

    expect(playback.switched, ['uuid:kitchen']);
  });

  test('- a volume change from the system output switcher reaches the speaker',
      () async {
    await castTo(tv);

    await route.handleCall(const MethodCall('setVolume', 0.4));
    await pump();

    expect(tv.applied.last, 0.4);
  });

  test('- picking the phone in the system output switcher plays here',
      () async {
    await castTo(tv);

    await route.handleCall(const MethodCall('phoneSelected', 'uuid:old'));
    expect(playback.switched, isEmpty);

    await route.handleCall(const MethodCall('phoneSelected', 'uuid:samsung'));
    expect(playback.switched, ['phone']);
  });
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:jplayer/src/core/diagnostics/diagnostics.dart';
import 'package:jplayer/src/core/upnp/av_transport.dart';
import 'package:jplayer/src/core/upnp/connection_manager.dart';
import 'package:jplayer/src/core/upnp/rendering_control.dart';
import 'package:jplayer/src/core/upnp/ssdp_discovery.dart';
import 'package:jplayer/src/core/upnp/upnp_device.dart';
import 'package:jplayer/src/core/upnp/upnp_soap_client.dart';
import 'package:optional_features/upnp_quirks.dart';

class UpnpRenderer {
  const UpnpRenderer({
    required this.device,
    required this.avTransport,
    this.renderingControl,
    this.sinkMimeTypes = const <String>{},
    this.fingerprint = const DeviceFingerprint(),
    this.quirks = DeviceQuirks.defaults,
    this.queueDriver,
    this.groups,
  });

  final UpnpDevice device;
  final AvTransport avTransport;
  final RenderingControl? renderingControl;
  final Set<String> sinkMimeTypes;
  final DeviceFingerprint fingerprint;
  final DeviceQuirks quirks;
  final DeviceQueue? queueDriver;
  final SpeakerGroups? groups;

  Set<String> get playableMimeTypes => quirks.playableMimeTypes(sinkMimeTypes);

  DeviceQueueKind get queueKind =>
      quirks.queueOverride ?? detectQueue(fingerprint);

  bool get holdsQueue => queueDriver != null;

  bool get isGroupable => groups != null;

  Uri? get iconUrl => device.iconUrl;

  String get id => device.udn;

  String get name => device.displayName;

  String? get model => device.modelName;

  String get host => device.host;
}

class UpnpControlPoint {
  UpnpControlPoint({
    Dio? dio,
    SsdpDiscovery? discovery,
    UpnpSoapClient? soap,
    Diagnostics diagnostics = const Diagnostics(),
    List<DescriptionCandidate> descriptionCandidates = commonDescriptions,
  }) : _candidates = descriptionCandidates,
       _dio =
           dio ??
           Dio(BaseOptions(connectTimeout: UpnpSoapClient.connectTimeout)),
       _discovery = discovery ?? SsdpDiscovery(),
       _soap = soap ?? UpnpSoapClient(dio: dio),
       _diagnostics = diagnostics;

  final Dio _dio;
  final SsdpDiscovery _discovery;
  final UpnpSoapClient _soap;
  final Diagnostics _diagnostics;
  final List<DescriptionCandidate> _candidates;

  Stream<UpnpRenderer> discoverRenderers({
    Duration timeout = const Duration(seconds: 4),
  }) {
    final controller = StreamController<UpnpRenderer>();
    final described = <String>{};
    var pending = 0;
    var searching = true;

    void maybeClose() {
      if (!searching && pending == 0 && !controller.isClosed) {
        unawaited(controller.close());
      }
    }

    final subscription = _discovery
        .search(timeout: timeout)
        .listen(
          (response) {
            if (!described.add('${response.location}')) return;
            pending++;
            unawaited(
              describe(response.location)
                  .then((renderer) {
                    if (renderer != null && !controller.isClosed) {
                      controller.add(renderer);
                    }
                  })
                  .whenComplete(() {
                    pending--;
                    maybeClose();
                  }),
            );
          },
          onDone: () {
            searching = false;
            maybeClose();
          },
          onError: (Object _) {
            searching = false;
            maybeClose();
          },
        );

    controller.onCancel = () async {
      searching = false;
      await subscription.cancel();
    };

    return controller.stream;
  }

  Future<List<UpnpRenderer>> findAt(Uri address) async {
    if (address.path.isNotEmpty && address.path != '/') {
      final renderer = await describe(address);
      return [?renderer];
    }
    return probeHost(address);
  }

  Future<UpnpRenderer?> locate(Uri location, String udn) async {
    final described = await describe(location);
    if (described?.id == udn) return described;
    final found = await probeHost(
      Uri(scheme: location.scheme, host: location.host),
    );
    return found.where((renderer) => renderer.id == udn).firstOrNull;
  }

  Future<List<UpnpRenderer>> probeHost(Uri address) async {
    final paths = {for (final candidate in _candidates) candidate.path};
    final locations = address.hasPort
        ? [for (final path in paths) address.replace(path: path)]
        : [
            for (final candidate in _candidates)
              address.replace(port: candidate.port, path: candidate.path),
          ];

    final described = await Future.wait(
      locations.map((location) => describe(location, quiet: true)),
    );
    final renderers = <String, UpnpRenderer>{};
    for (final renderer in described.nonNulls) {
      renderers.putIfAbsent(renderer.id, () => renderer);
    }
    _diagnostics.trail(
      'probed ${locations.length} description URLs on ${address.host}: '
      '${renderers.isEmpty ? 'none answered' : '${renderers.length} found'}',
      category: 'upnp',
    );
    return renderers.values.toList();
  }

  Future<UpnpRenderer?> describe(Uri location, {bool quiet = false}) async {
    final device = await _fetchDevice(location, quiet: quiet);
    if (device == null) return null;

    final transportService = device.serviceOfType('AVTransport');
    if (transportService == null) return null;

    final actions = await _fetchActions(transportService.scpdUrl);
    final renderingService = device.serviceOfType('RenderingControl');
    final connectionService = device.serviceOfType('ConnectionManager');
    final sinkMimeTypes = connectionService == null
        ? const <String>{}
        : await _fetchSinkMimeTypes(connectionService.controlUrl);

    final fingerprint = DeviceFingerprint(
      manufacturer: device.manufacturer,
      modelName: device.modelName,
      modelNumber: device.modelNumber,
      deviceType: device.deviceType,
      friendlyName: device.friendlyName,
      softwareGeneration: device.softwareGeneration,
      actions: actions,
      sinkMimeTypes: sinkMimeTypes,
      services: {for (final service in device.services) service.type},
    );
    final quirks = quirksFor(fingerprint);
    final kind = quirks.queueOverride ?? detectQueue(fingerprint);
    final rules = rulesFor(fingerprint).map((rule) => rule.name).toList();
    final context = _context(device, transportService, quirks);
    final queueDriver = buildDeviceQueue(kind, context);

    _diagnostics.trail(
      'renderer described: ${device.manufacturer ?? 'unknown maker'} '
      '${device.modelName ?? 'unknown model'}, queue ${kind.name} '
      '${queueDriver == null ? 'without' : 'with'} a driver, rules $rules, '
      'next-URI ${actions.contains('SetNextAVTransportURI') ? 'yes' : 'no'}, '
      'services ${device.services.map((s) => s.shortType).toList()}',
      category: 'upnp',
      data: {
        ...fingerprint.redacted().toJson(),
        'quirks': quirks.toJson(),
        'queue': kind.name,
        'rules': rules,
      },
    );

    return UpnpRenderer(
      queueDriver: queueDriver,
      groups: buildSpeakerGroups(fingerprint, context),
      device: device,
      avTransport: AvTransport(
        soap: _soap,
        controlUrl: transportService.controlUrl,
        actions: actions,
        timeout: quirks.commandTimeout,
      ),
      renderingControl: renderingService == null
          ? null
          : RenderingControl(
              soap: _soap,
              controlUrl: renderingService.controlUrl,
            ),
      sinkMimeTypes: sinkMimeTypes,
      fingerprint: fingerprint,
      quirks: quirks,
    );
  }

  DeviceQueueContext _context(
    UpnpDevice device,
    UpnpService transport,
    DeviceQuirks quirks,
  ) => DeviceQueueContext(
    udn: device.udn,
    transportControlUrl: transport.controlUrl,
    controlUrls: {
      for (final service in device.services)
        service.shortType: service.controlUrl,
    },
    invoke: (controlUrl, serviceType, action, arguments) => _soap.invoke(
      controlUrl: controlUrl,
      serviceType: serviceType,
      action: action,
      arguments: arguments,
      timeout: quirks.queueCommandTimeout ?? quirks.commandTimeout,
    ),
    log: (message) => _diagnostics.trail(message, category: 'upnp'),
  );

  Future<UpnpDevice?> _fetchDevice(Uri location, {bool quiet = false}) async {
    try {
      final response = await _dio.getUri<String>(
        location,
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      final body = response.data;
      if (body == null) return null;
      return UpnpDevice.parse(body, location: location);
    } on Object catch (error) {
      if (quiet) return null;
      _diagnostics.trail(
        'device description failed for ${location.host}: ${_brief(error)}',
        category: 'upnp',
        data: {'error': '$error'},
      );
      return null;
    }
  }

  static String _brief(Object error) =>
      error is DioException ? error.type.name : '$error';

  Future<Set<String>> _fetchActions(Uri? scpdUrl) async {
    if (scpdUrl == null) return const {};
    try {
      final response = await _dio.getUri<String>(
        scpdUrl,
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      final body = response.data;
      return body == null ? const {} : parseScpdActions(body);
    } on Object catch (error) {
      _diagnostics.trail(
        'service description failed: $error',
        category: 'upnp',
        data: {'error': '$error'},
      );
      return const {};
    }
  }

  Future<Set<String>> _fetchSinkMimeTypes(Uri controlUrl) async {
    try {
      return await ConnectionManager(
        soap: _soap,
        controlUrl: controlUrl,
      ).sinkMimeTypes();
    } on Object catch (error) {
      _diagnostics.trail(
        'GetProtocolInfo failed: $error',
        category: 'upnp',
        data: {'error': '$error'},
      );
      return const {};
    }
  }
}

typedef DescriptionCandidate = ({int port, String path});

const List<DescriptionCandidate> commonDescriptions = [
  (port: 49152, path: '/description.xml'),
  (port: 49153, path: '/description.xml'),
  (port: 49154, path: '/description.xml'),
  (port: 59152, path: '/description.xml'),
  (port: 49494, path: '/description.xml'),
  (port: 8080, path: '/description.xml'),
  (port: 49154, path: '/MediaRenderer/desc.xml'),
  (port: 8080, path: '/MediaRenderer/desc.xml'),
  (port: 8888, path: '/upnp_descriptor_0'),
  (port: 1400, path: '/xml/device_description.xml'),
  (port: 9197, path: '/dmr'),
  (port: 52323, path: '/dmr.xml'),
  (port: 60006, path: '/upnp/desc/aios_device/aios_device.xml'),
];

Uri? parseRendererAddress(String input) {
  final text = input.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  final uri = Uri.tryParse(text.contains('://') ? text : 'http://$text');
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  return uri;
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/domain/providers/saved_renderers_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _udn = 'uuid:69ce01d4-b126-4a93-b879-d59d4cee99c4';

void main() {
  late HttpServer server;
  late Uri description;

  setUp(() async {
    final xml = File(
      'test/fixtures/upnp/samsung_dmr_description.xml',
    ).readAsStringSync();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) {
        if (request.uri.path == '/dmr') {
          request.response
            ..headers.contentType = ContentType('text', 'xml')
            ..write(xml);
        } else {
          request.response.statusCode = HttpStatus.notFound;
        }
        unawaited(request.response.close());
      });
    description = Uri.parse('http://127.0.0.1:${server.port}/dmr');
  });

  tearDown(() => server.close(force: true));

  group('parseRendererAddress', () {
    test('- turns a bare IP or host into an http address', () {
      expect(
        parseRendererAddress(' 192.168.1.20 '),
        Uri.parse('http://192.168.1.20'),
      );
      expect(
        parseRendererAddress('tv.home:9197/dmr'),
        Uri.parse('http://tv.home:9197/dmr'),
      );
    });

    test('- keeps a full URL as typed', () {
      expect(
        parseRendererAddress('https://10.0.0.5:8443/desc.xml'),
        Uri.parse('https://10.0.0.5:8443/desc.xml'),
      );
    });

    test('- rejects empty, spaced and non-http input', () {
      expect(parseRendererAddress(''), isNull);
      expect(parseRendererAddress('living room tv'), isNull);
      expect(parseRendererAddress('ftp://10.0.0.5/desc.xml'), isNull);
    });
  });

  group('UpnpControlPoint.findAt', () {
    UpnpControlPoint probing(List<DescriptionCandidate> candidates) =>
        UpnpControlPoint(descriptionCandidates: candidates);

    test('- describes a full description URL as given', () async {
      final found = await probing(const []).findAt(description);

      expect(found.map((renderer) => renderer.id), [_udn]);
    });

    test('- probes the common description URLs for a bare IP', () async {
      final found = await probing([
        (port: 1, path: '/description.xml'),
        (port: server.port, path: '/description.xml'),
        (port: server.port, path: '/dmr'),
      ]).findAt(Uri.parse('http://127.0.0.1'));

      expect(found.single.id, _udn);
      expect(found.single.device.location, description);
    });

    test('- probes only the given port when one is typed', () async {
      final found = await probing([
        (port: 1, path: '/dmr'),
      ]).findAt(Uri.parse('http://127.0.0.1:${server.port}'));

      expect(found.single.device.location, description);
    });

    test('- finds nothing when no description URL answers', () async {
      final found = await probing([
        (port: server.port, path: '/description.xml'),
      ]).findAt(Uri.parse('http://127.0.0.1'));

      expect(found, isEmpty);
    });
  });

  group('SavedRenderersNotifier', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('- keeps saved devices across restarts and forgets them', () async {
      final prefs = await SharedPreferences.getInstance();
      final renderer = (await UpnpControlPoint().findAt(description)).single;

      SavedRenderersNotifier(prefs).save([renderer]);
      final restored = SavedRenderersNotifier(prefs);
      expect(restored.state.single.udn, _udn);
      expect(restored.state.single.location, description);
      expect(restored.state.single.name, renderer.name);

      restored.remove(_udn);
      expect(SavedRenderersNotifier(prefs).state, isEmpty);
    });

    test('- follows a device whose description moved to a new port', () async {
      SharedPreferences.setMockInitialValues({
        'saved_upnp_renderers': jsonEncode([
          SavedRenderer(
            udn: _udn,
            location: Uri.parse('http://127.0.0.1:1/dmr'),
            name: 'TV',
          ).toJson(),
        ]),
      });
      final prefs = await SharedPreferences.getInstance();
      final saved = SavedRenderersNotifier(prefs);
      final controlPoint = UpnpControlPoint(
        descriptionCandidates: [(port: server.port, path: '/dmr')],
      );

      final reached = await saved.reach(controlPoint);

      expect(reached.single.id, _udn);
      expect(SavedRenderersNotifier(prefs).state.single.location, description);
    });
  });
}

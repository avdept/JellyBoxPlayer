import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/network/certificate_trust.dart';
import 'package:jplayer/src/core/network/stream_proxy_isolate.dart';

bool _proxyNothing(Uri uri, CertificateTrust trust) => false;

bool _trustedHttp(Uri uri, CertificateTrust trust) =>
    trust.isTrusted(uri.host, uri.port);

Future<HttpServer> _serveSong() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    request.response
      ..headers.contentType = ContentType('audio', 'flac')
      ..write('abcdefghi');
    await request.response.close();
  });
  return server;
}

Future<void> _blockedCaller(SendPort reply) async {
  final origin = await _serveSong();
  final inbox = ReceivePort();
  reply.send((origin.port, inbox.sendPort));
  final url = await inbox.first as String;
  final watch = Stopwatch()..start();
  final client = HttpClient();
  final response = await (await client.getUrl(Uri.parse(url))).close();
  final body = await response.transform(utf8.decoder).join();
  reply.send((watch.elapsedMilliseconds, response.statusCode, body));
  client.close(force: true);
  await origin.close(force: true);
}

void main() {
  late HttpServer origin;
  late List<String> paths;
  late List<String> endpoints;
  late List<String> switched;
  late CertificateTrust trust;
  late StreamProxyIsolate proxy;

  setUp(() async {
    paths = [];
    switched = [];
    trust = CertificateTrust();
    origin = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) async {
        paths.add(request.uri.path);
        request.response
          ..headers.contentType = ContentType('audio', 'flac')
          ..write('abcdefghi');
        await request.response.close();
      });
    endpoints = ['http://127.0.0.1:${origin.port}/jellyfin'];
    proxy = StreamProxyIsolate(
      shouldProxy: _proxyNothing,
      trust: trust,
      endpoints: () => endpoints,
      onEndpointSwitched: switched.add,
      connectTimeout: const Duration(seconds: 2),
      recheckAfter: Duration.zero,
    );
  });

  tearDown(() async {
    await proxy.close();
    await origin.close(force: true);
  });

  Future<(int, String)> get(Uri uri) async {
    final client = HttpClient();
    final response = await (await client.getUrl(uri)).close();
    final body = await response.transform(utf8.decoder).join();
    client.close();
    return (response.statusCode, body);
  }

  Future<String> deadEndpoint() async {
    final closed = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final port = closed.port;
    await closed.close(force: true);
    return 'http://127.0.0.1:$port';
  }

  test('streams a server location through the worker isolate', () async {
    final uri = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));

    expect(uri.host, '127.0.0.1');
    expect(uri.port, proxy.port);
    expect(await get(uri), (200, 'abcdefghi'));
    expect(paths, ['/jellyfin/Audio/1/x.flac']);
  });

  test('a queued track plays again once a lost listener is replaced', () async {
    final uri = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));
    await proxy.debugDropListener();

    await expectLater(get(uri), throwsA(isA<SocketException>()));

    await proxy.ensureListening();

    expect(proxy.port, uri.port);
    expect(await get(uri), (200, 'abcdefghi'));
  });

  test('a track queued after the listener died plays first time', () async {
    final before = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));
    await proxy.debugDropListener();

    final after = await proxy.forLocation(Uri.parse('Audio/2/x.flac'));

    expect(after.port, before.port);
    expect(await get(after), (200, 'abcdefghi'));
  });

  test('starts a new worker when the old one dies', () async {
    final uri = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));
    proxy.debugKillWorker();
    await _until(() => proxy.port == null);

    await proxy.ensureListening();

    expect(proxy.port, isNotNull);
    expect(await get(uri.replace(port: proxy.port)), (200, 'abcdefghi'));
  });

  test('replaces a worker that stops answering', () async {
    proxy = StreamProxyIsolate(
      shouldProxy: _proxyNothing,
      trust: trust,
      endpoints: () => endpoints,
      recheckAfter: Duration.zero,
      checkTimeout: const Duration(milliseconds: 200),
    );
    final uri = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));
    proxy.debugSilenceWorker();

    await proxy.ensureListening();

    expect(proxy.port, isNot(uri.port));
    expect(await get(uri.replace(port: proxy.port)), (200, 'abcdefghi'));
  });

  test('picks up a new endpoint list on the next track', () async {
    final first = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));
    await get(first);
    endpoints = ['http://127.0.0.1:${origin.port}/moved'];
    final second = await proxy.forLocation(Uri.parse('Audio/2/x.flac'));
    await get(second);

    expect(paths, ['/jellyfin/Audio/1/x.flac', '/moved/Audio/2/x.flac']);
  });

  test('publish moves a queued track to the new endpoint', () async {
    final uri = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));
    endpoints = ['http://127.0.0.1:${origin.port}/moved'];
    proxy.publish();

    expect(await get(uri), (200, 'abcdefghi'));
    expect(paths, ['/moved/Audio/1/x.flac']);
  });

  test('reports a failover back to the starting isolate', () async {
    final live = endpoints.single;
    endpoints = [await deadEndpoint(), live];
    final uri = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));

    expect(await get(uri), (200, 'abcdefghi'));
    await _until(() => switched.isNotEmpty);
    expect(switched, [live]);
  });

  test('follows certificate trust changes', () async {
    proxy = StreamProxyIsolate(shouldProxy: _trustedHttp, trust: trust);
    final song = Uri.parse('http://127.0.0.1:${origin.port}/Audio/1/x.flac');

    expect(await proxy.resolve(song), same(song));

    await trust.trust(
      ServerCertificate(
        host: '127.0.0.1',
        port: origin.port,
        fingerprint: 'aa11',
        subject: '/CN=local',
        issuer: '/CN=local',
        validFrom: DateTime.utc(2026),
        validTo: DateTime.utc(2036),
      ),
    );
    final proxied = await proxy.resolve(song);

    expect(proxied.port, proxy.port);
    expect(await get(proxied), (200, 'abcdefghi'));

    await trust.clear();
    proxy.publish();

    expect((await get(proxied)).$1, HttpStatus.forbidden);
  });

  test('keeps streaming while the starting isolate is blocked', () async {
    final inbox = ReceivePort();
    final replies = StreamIterator(inbox);
    await Isolate.spawn(_blockedCaller, inbox.sendPort);
    await replies.moveNext();
    final (helperOrigin, helper) = replies.current as (int, SendPort);
    endpoints = ['http://127.0.0.1:$helperOrigin'];
    final uri = await proxy.forLocation(Uri.parse('Audio/1/x.flac'));

    helper.send(uri.toString());
    sleep(const Duration(seconds: 3));

    await replies.moveNext();
    final (elapsed, status, body) = replies.current as (int, int, String);
    inbox.close();

    expect(status, 200);
    expect(body, 'abcdefghi');
    expect(elapsed, lessThan(1500));
  });
}

Future<void> _until(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) fail('condition never met');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

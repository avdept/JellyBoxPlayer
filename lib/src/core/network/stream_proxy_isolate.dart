import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/network/certificate_trust.dart';
import 'package:jplayer/src/core/network/stream_proxy_server.dart';

typedef ProxyPredicate = bool Function(Uri uri, CertificateTrust trust);

bool proxyTrustedHttps(Uri uri, CertificateTrust trust) =>
    uri.isScheme('https') && trust.isTrusted(uri.host, uri.port);

typedef _Config = ({List<String> endpoints, TrustSnapshot trust});

typedef _Start = ({
  SendPort events,
  String secret,
  ProxyPredicate shouldProxy,
  Duration connectTimeout,
  _Config config,
});

typedef _Worker = ({Isolate isolate, SendPort commands, int port});

class StreamProxyIsolate {
  StreamProxyIsolate({
    required ProxyPredicate shouldProxy,
    required CertificateTrust trust,
    List<String> Function()? endpoints,
    void Function(String endpoint)? onEndpointSwitched,
    Duration connectTimeout = const Duration(seconds: 5),
    Duration recheckAfter = const Duration(seconds: 2),
  }) : _shouldProxy = shouldProxy,
       _recheckAfter = recheckAfter,
       _trust = trust,
       _endpoints = endpoints,
       _onEndpointSwitched = onEndpointSwitched,
       _connectTimeout = connectTimeout;

  static const _listEquality = ListEquality<String>();
  static const _mapEquality = MapEquality<String, String>();

  final ProxyPredicate _shouldProxy;
  final CertificateTrust _trust;
  final List<String> Function()? _endpoints;
  final void Function(String endpoint)? _onEndpointSwitched;
  final Duration _connectTimeout;
  final Duration _recheckAfter;
  final String _secret = StreamProxyServer.randomSecret();

  _Worker? _worker;
  Future<_Worker>? _starting;
  ReceivePort? _events;
  _Config? _sent;
  bool _closed = false;
  Future<void>? _checking;
  DateTime? _checkedAt;

  int? get port => _worker?.port;

  Future<Uri> resolve(Uri uri) async {
    if (!_shouldProxy(uri, _trust)) return uri;
    return _loopback(await _listeningPort(), uri, 'u');
  }

  Future<Uri> forLocation(Uri location) async {
    return _loopback(await _listeningPort(), location, 'l');
  }

  Future<int> _listeningPort() async {
    final worker = await _synced();
    await ensureListening();
    return _worker?.port ?? worker.port;
  }

  Future<void> ensureListening() {
    final at = _checkedAt;
    if (at != null && DateTime.now().difference(at) < _recheckAfter) {
      return Future.value();
    }
    return _checking ??= _check().whenComplete(() {
      _checking = null;
      _checkedAt = DateTime.now();
    });
  }

  Future<void> _check() async {
    final worker = _worker;
    if (worker == null) return;
    final reply = ReceivePort();
    worker.commands.send((reply: reply.sendPort));
    final ({int port, bool rebound}) result;
    try {
      result =
          await reply.first.timeout(const Duration(seconds: 10))
              as ({int port, bool rebound});
    } on TimeoutException {
      debugPrint('[StreamProxy] listener check got no answer');
      return;
    } finally {
      reply.close();
    }
    if (!result.rebound) return;
    debugPrint(
      '[StreamProxy] the loopback listener was gone; '
      'listening again on ${result.port} (was ${worker.port})',
    );
    if (result.port != worker.port && identical(_worker, worker)) {
      _worker = (
        isolate: worker.isolate,
        commands: worker.commands,
        port: result.port,
      );
    }
  }

  @visibleForTesting
  Future<void> debugDropListener() async {
    final worker = _worker;
    if (worker == null) return;
    final dropped = ReceivePort();
    worker.commands.send((dropped: dropped.sendPort));
    await dropped.first;
    dropped.close();
  }

  void publish() {
    final worker = _worker;
    if (worker == null) return;
    final config = _config();
    if (_same(config, _sent)) return;
    _sent = config;
    worker.commands.send((config, null));
  }

  Future<void> close() async {
    _closed = true;
    final worker = _worker;
    _worker = null;
    worker?.isolate.kill(priority: Isolate.immediate);
    if (worker != null || _starting == null) {
      _events?.close();
      _events = null;
    }
  }

  Uri _loopback(int port, Uri target, String key) =>
      StreamProxyServer.loopbackUri(
        port: port,
        secret: _secret,
        target: target,
        key: key,
      );

  _Config _config() =>
      (endpoints: _endpoints?.call() ?? const [], trust: _trust.snapshot);

  static bool _same(_Config a, _Config? b) =>
      b != null &&
      _listEquality.equals(a.endpoints, b.endpoints) &&
      _mapEquality.equals(a.trust.trusted, b.trust.trusted) &&
      _mapEquality.equals(a.trust.pins, b.trust.pins);

  Future<_Worker> _synced() async {
    final worker = _worker ?? await (_starting ??= _spawn());
    final config = _config();
    if (!_same(config, _sent)) {
      _sent = config;
      final ack = ReceivePort();
      worker.commands.send((config, ack.sendPort));
      await ack.first;
    }
    return worker;
  }

  Future<_Worker> _spawn() async {
    if (_closed) throw StateError('stream proxy is closed');
    final events = ReceivePort();
    _events = events;
    final ready = Completer<(int, SendPort)>();
    events.listen((message) {
      switch (message) {
        case (final int port, final SendPort commands):
          if (!ready.isCompleted) ready.complete((port, commands));
        case final String endpoint:
          _onEndpointSwitched?.call(endpoint);
        case null:
          _lost(events);
          if (!ready.isCompleted) {
            ready.completeError(StateError('stream proxy failed to start'));
          }
      }
    });

    final config = _config();
    final Isolate isolate;
    try {
      isolate = await Isolate.spawn<_Start>(
        _run,
        (
          events: events.sendPort,
          secret: _secret,
          shouldProxy: _shouldProxy,
          connectTimeout: _connectTimeout,
          config: config,
        ),
        onExit: events.sendPort,
        debugName: 'stream-proxy',
      );
    } on Object {
      _lost(events);
      rethrow;
    }

    final (port, commands) = await ready.future;
    if (_closed) {
      isolate.kill(priority: Isolate.immediate);
      _lost(events);
      throw StateError('stream proxy is closed');
    }
    _sent = config;
    final worker = (isolate: isolate, commands: commands, port: port);
    _worker = worker;
    _checkedAt = DateTime.now();
    return worker;
  }

  void _lost(ReceivePort events) {
    if (!identical(_events, events)) return;
    events.close();
    _events = null;
    _worker = null;
    _starting = null;
    _sent = null;
  }

  static Future<void> _run(_Start start) async {
    final trust = CertificateTrust()..restore(start.config.trust);
    var endpoints = start.config.endpoints;
    HttpOverrides.global = TrustedCertificateHttpOverrides(trust);

    final server = StreamProxyServer(
      secret: start.secret,
      shouldProxy: (uri) => start.shouldProxy(uri, trust),
      endpoints: () => endpoints,
      onEndpointSwitched: start.events.send,
      connectTimeout: start.connectTimeout,
    );

    final commands = ReceivePort()
      ..listen((message) async {
        switch (message) {
          case (final _Config config, final SendPort? ack):
            endpoints = config.endpoints;
            trust.restore(config.trust);
            ack?.send(null);
          case (:final SendPort reply):
            reply.send(await server.ensureListening());
          case (:final SendPort dropped):
            await server.debugDropListener();
            dropped.send(null);
        }
      });

    final port = await server.start();
    start.events.send((port, commands.sendPort));
  }
}

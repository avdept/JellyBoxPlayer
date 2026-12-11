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
    Duration checkTimeout = const Duration(seconds: 10),
  }) : _shouldProxy = shouldProxy,
       _recheckAfter = recheckAfter,
       _checkTimeout = checkTimeout,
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
  final Duration _checkTimeout;
  final String _secret = StreamProxyServer.randomSecret();

  _Worker? _worker;
  Future<_Worker>? _starting;
  ReceivePort? _events;
  _Config? _sent;
  bool _closed = false;
  Future<void>? _checking;
  DateTime? _checkedAt;
  int _lastPort = 0;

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
    if (_closed) return;
    final worker = _worker;
    if (worker == null) {
      if (_lastPort != 0) await _startAgain();
      return;
    }
    var result = await _ask(worker, _checkTimeout);
    if (result == null) {
      debugPrint('[StreamProxy] listener check got no answer');
      if (!identical(_worker, worker)) {
        await _startAgain();
        return;
      }
      result = await _ask(worker, _checkTimeout);
    }
    switch (result) {
      case null:
        debugPrint(
          '[StreamProxy] the worker isolate stopped answering; replacing it',
        );
        _drop(worker);
        await _startAgain();
      case final String error:
        debugPrint('[StreamProxy] listener check failed: $error');
      case (:final int port, :final bool rebound):
        if (!rebound) return;
        debugPrint(
          '[StreamProxy] the loopback listener was gone; '
          'listening again on $port (was ${worker.port})',
        );
        if (port != worker.port && identical(_worker, worker)) {
          _lastPort = port;
          _worker = (
            isolate: worker.isolate,
            commands: worker.commands,
            port: port,
          );
        }
    }
  }

  Future<Object?> _ask(_Worker worker, Duration timeout) async {
    final reply = ReceivePort();
    worker.commands.send((reply: reply.sendPort));
    try {
      return await reply.first.timeout(timeout);
    } on TimeoutException {
      return null;
    } finally {
      reply.close();
    }
  }

  Future<void> _startAgain() async {
    try {
      await _synced();
    } on Object catch (error) {
      debugPrint('[StreamProxy] could not start a new worker: $error');
    }
  }

  void _drop(_Worker worker) {
    if (!identical(_worker, worker)) return;
    worker.isolate.kill(priority: Isolate.immediate);
    final events = _events;
    if (events != null) _lost(events);
  }

  @visibleForTesting
  void debugKillWorker() {
    _worker?.isolate.kill(priority: Isolate.immediate);
  }

  @visibleForTesting
  void debugSilenceWorker() {
    _worker?.commands.send((silence: true));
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
        case [final Object? error, final Object? stack]:
          debugPrint('[StreamProxy] worker error: $error\n$stack');
        case null:
          if (identical(_events, events) && !_closed) {
            debugPrint('[StreamProxy] the worker isolate exited');
          }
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
        errorsAreFatal: false,
        onError: events.sendPort,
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
    if (_lastPort != 0) {
      debugPrint(
        '[StreamProxy] started a new worker on $port (was $_lastPort)',
      );
    }
    _lastPort = port;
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

    var silent = false;
    final commands = ReceivePort()
      ..listen((message) async {
        switch (message) {
          case (final _Config config, final SendPort? ack):
            endpoints = config.endpoints;
            trust.restore(config.trust);
            ack?.send(null);
          case (:final SendPort reply):
            if (silent) return;
            try {
              reply.send(await server.ensureListening());
            } on Object catch (error) {
              reply.send('$error');
            }
          case (silence: true):
            silent = true;
          case (:final SendPort dropped):
            await server.debugDropListener();
            dropped.send(null);
        }
      });

    final port = await server.start();
    start.events.send((port, commands.sendPort));
  }
}

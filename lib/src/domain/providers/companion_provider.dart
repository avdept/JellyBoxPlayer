import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/companion/companion_client.dart';
import 'package:jplayer/src/core/companion/companion_discovery.dart';
import 'package:jplayer/src/core/companion/companion_models.dart';
import 'package:jplayer/src/core/http/user_agent.dart';
import 'package:jplayer/src/core/telemetry/telemetry.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/keychain_access.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';

enum CompanionStatus { loading, unpaired, checking, pairing, paired }

@immutable
class CompanionState {
  const CompanionState({
    required this.status,
    this.url = '',
    this.token,
    this.pairing,
    this.name = '',
    this.error,
  });

  final CompanionStatus status;
  final String url;
  final String? token;
  final PairingRequest? pairing;
  final String name;
  final String? error;

  bool get isPaired => status == CompanionStatus.paired && token != null;

  String get label => name.isEmpty ? url : name;
}

class CompanionNotifier extends StateNotifier<CompanionState> {
  CompanionNotifier(
    Ref ref, {
    bool restore = true,
    this.pollInterval = const Duration(seconds: 2),
    CompanionClient Function(String url, String? token)? clientFactory,
  }) : _ref = ref,
       _clientFactory = clientFactory,
       super(const CompanionState(status: CompanionStatus.loading)) {
    if (restore) unawaited(_restore());
  }

  static const tokenKey = 'companion_token';
  static const _unpaired = CompanionState(status: CompanionStatus.unpaired);

  final Ref _ref;
  final Duration pollInterval;
  final CompanionClient Function(String url, String? token)? _clientFactory;
  var _attempt = 0;

  CompanionClient client([String? url, String? token]) {
    final u = url ?? state.url;
    final t = token ?? state.token;
    return _clientFactory?.call(u, t) ??
        CompanionClient(u, token: t, userAgent: jellyboxUserAgent());
  }

  Future<void> _restore() async {
    final attempt = _attempt;
    try {
      await _ref.read(sharedPreferencesProvider.future);
      final url = _ref
          .read(appSettingsProvider.notifier)
          .valueOf(AppSetting.companionUrl);
      final token = await KeychainAccess(
        _ref.read(secureStorageProvider),
      ).readSessionKey(tokenKey);
      if (!mounted || attempt != _attempt) return;
      if (url.isNotEmpty && token != null && token.isNotEmpty) {
        state = CompanionState(
          status: CompanionStatus.paired,
          url: url,
          token: token,
        );
        unawaited(refresh());
        return;
      }
    } on Object catch (error) {
      debugPrint('[Companion] restoring the pairing failed: $error');
    }
    if (mounted && attempt == _attempt) state = _unpaired;
  }

  Future<void> refresh() async {
    if (!state.isPaired) return;
    final attempt = _attempt;
    try {
      final info = await client().info();
      if (!mounted || attempt != _attempt) return;
      if (!info.paired) {
        await _forget(
          error: 'The companion no longer knows this device. Pair it again.',
        );
        return;
      }
      state = CompanionState(
        status: CompanionStatus.paired,
        url: state.url,
        token: state.token,
        name: info.name,
      );
    } on CompanionException catch (error) {
      debugPrint('[Companion] check failed: $error');
    }
  }

  Future<void> pair(String address, {String name = ''}) async {
    final url = CompanionClient.normalizeBaseUrl(address);
    if (url.isEmpty) {
      state = const CompanionState(
        status: CompanionStatus.unpaired,
        error: 'Enter the address of the companion',
      );
      return;
    }
    final attempt = ++_attempt;
    state = CompanionState(status: CompanionStatus.checking, url: url);
    try {
      final c = client(url);
      final info = await c.info();
      if (info.id.isEmpty) {
        throw CompanionException(
          'This address does not answer like a JellyBox Companion.',
        );
      }
      final request = await c.startPairing(_ref.read(deviceNameProvider));
      if (!mounted || attempt != _attempt) return;
      state = CompanionState(
        status: CompanionStatus.pairing,
        url: url,
        pairing: request,
        name: info.name.isEmpty ? name : info.name,
      );
      await _waitForApproval(c, request, attempt);
    } on CompanionException catch (error) {
      if (mounted && attempt == _attempt) {
        state = CompanionState(
          status: CompanionStatus.unpaired,
          url: url,
          error: error.message,
        );
      }
    }
  }

  Future<void> _waitForApproval(
    CompanionClient c,
    PairingRequest request,
    int attempt,
  ) async {
    while (mounted && attempt == _attempt) {
      await Future<void>.delayed(pollInterval);
      if (!mounted || attempt != _attempt) return;
      final String? token;
      try {
        token = await c.pollPairing(request);
      } on CompanionException catch (error) {
        if (error.expired) {
          state = CompanionState(
            status: CompanionStatus.unpaired,
            url: state.url,
            error: 'The code expired. Start again.',
          );
          return;
        }
        continue;
      }
      if (token == null) continue;
      await _save(state.url, token);
      Telemetry.track('companion-connected');
      if (!mounted || attempt != _attempt) return;
      state = CompanionState(
        status: CompanionStatus.paired,
        url: state.url,
        token: token,
        name: state.name,
      );
      return;
    }
  }

  void cancelPairing() {
    _attempt++;
    state = CompanionState(status: CompanionStatus.unpaired, url: state.url);
  }

  Future<void> unpair() async {
    if (state.isPaired) {
      try {
        await client().unpair();
      } on CompanionException catch (error) {
        debugPrint('[Companion] unpair on the companion failed: $error');
      }
    }
    await _forget();
  }

  Future<void> _save(String url, String token) async {
    _ref
        .read(appSettingsProvider.notifier)
        .setValue(AppSetting.companionUrl, url);
    try {
      await _ref.read(secureStorageProvider).write(key: tokenKey, value: token);
    } on Object catch (error) {
      debugPrint('[Companion] could not store the token: $error');
    }
  }

  Future<void> _forget({String? error}) async {
    _attempt++;
    final url = state.url;
    state = CompanionState(
      status: CompanionStatus.unpaired,
      url: url,
      error: error,
    );
    _ref
        .read(appSettingsProvider.notifier)
        .setValue(AppSetting.companionUrl, '');
    try {
      await _ref.read(secureStorageProvider).delete(key: tokenKey);
    } on Object catch (e) {
      debugPrint('[Companion] could not remove the token: $e');
    }
  }

  Future<void> deviceRemoved() => _forget(
    error: 'The companion no longer knows this device. Pair it again.',
  );
}

final companionProvider =
    StateNotifierProvider<CompanionNotifier, CompanionState>(
      CompanionNotifier.new,
    );

final companionPairedProvider = Provider<bool>(
  (ref) => ref.watch(companionProvider.select((s) => s.isPaired)),
);

typedef CompanionSearch = ({List<FoundCompanion> found, bool done});

final AutoDisposeStreamProvider<CompanionSearch> foundCompanionsProvider =
    StreamProvider.autoDispose<CompanionSearch>((ref) async* {
      final found = <FoundCompanion>[];
      yield (found: const [], done: false);
      final serverHost = Uri.tryParse(ref.read(baseUrlProvider) ?? '')?.host;
      final probes = <Future<FoundCompanion?>>[
        if (serverHost != null && serverHost.isNotEmpty)
          _probe('http://$serverHost:${CompanionClient.defaultPort}'),
      ];
      await for (final c in const CompanionDiscovery().discover()) {
        if (found.any((f) => f.id == c.id)) continue;
        found.add(c);
        yield (found: [...found], done: false);
      }
      for (final c in await Future.wait(probes)) {
        if (c == null || found.any((f) => f.id == c.id)) continue;
        found.add(c);
      }
      yield (found: [...found], done: true);
    });

sealed class CompanionCheck {
  const CompanionCheck(this.url);

  final String url;
}

class CompanionReachable extends CompanionCheck {
  const CompanionReachable(super.url, this.companion);

  final FoundCompanion companion;
}

class CompanionUnreachable extends CompanionCheck {
  const CompanionUnreachable(super.url, this.message);

  final String message;
}

Future<CompanionCheck> checkCompanion(
  String address, {
  Duration connectTimeout = const Duration(seconds: 2),
}) async {
  final url = CompanionClient.normalizeBaseUrl(address);
  if (url.isEmpty) {
    return CompanionUnreachable(url, 'This is not a valid address.');
  }
  try {
    final info = await CompanionClient(
      url,
      dio: Dio(
        BaseOptions(
          connectTimeout: connectTimeout,
          receiveTimeout: const Duration(seconds: 3),
        ),
      ),
    ).info();
    if (info.id.isEmpty) {
      return CompanionUnreachable(
        url,
        'Something answers here, but it is not a JellyBox Companion.',
      );
    }
    return CompanionReachable(
      url,
      FoundCompanion(
        id: info.id,
        address: url,
        name: info.name,
        version: info.version,
      ),
    );
  } on CompanionException catch (error) {
    return CompanionUnreachable(
      url,
      error.status == null
          ? 'Nothing answers at $url.'
          : 'Something answers here, but it is not a JellyBox Companion.',
    );
  } on Object {
    return CompanionUnreachable(
      url,
      'Something answers here, but it is not a JellyBox Companion.',
    );
  }
}

Future<FoundCompanion?> _probe(String url) async =>
    switch (await checkCompanion(url)) {
      CompanionReachable(:final companion) => companion,
      CompanionUnreachable() => null,
    };

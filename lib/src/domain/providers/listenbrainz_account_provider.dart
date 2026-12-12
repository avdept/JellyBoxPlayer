import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_service.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:jplayer/src/core/telemetry/telemetry.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/keychain_access.dart';
import 'package:jplayer/src/data/storages/profile_secrets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';

enum ListenBrainzStatus {
  loading,
  disconnected,
  connecting,
  connected,
  tokenRejected,
}

@immutable
class ListenBrainzAccount {
  const ListenBrainzAccount({
    required this.status,
    this.userName,
    this.token,
    this.error,
    this.apiUrl = ListenBrainzClient.defaultApiUrl,
  });

  final ListenBrainzStatus status;
  final String? userName;
  final String? token;
  final String? error;
  final String apiUrl;

  bool get isConnected => status == ListenBrainzStatus.connected;
}

class ListenBrainzAccountNotifier extends StateNotifier<ListenBrainzAccount> {
  ListenBrainzAccountNotifier(
    Ref ref, {
    String? profile,
    ListenBrainzClient? client,
    bool restore = true,
    this.service = ListenBrainzService.listenBrainz,
  }) : _ref = ref,
       _profile = profile,
       _client = client ?? ListenBrainzClient(),
       super(
         ListenBrainzAccount(
           status: ListenBrainzStatus.loading,
           apiUrl: service.defaultApiUrl ?? '',
         ),
       ) {
    if (restore) unawaited(_restore());
  }

  final ListenBrainzService service;
  final Ref _ref;
  final String? _profile;
  final ListenBrainzClient _client;
  var _attempt = 0;

  Future<void> _restore() async {
    final attempt = _attempt;
    try {
      final keychain = KeychainAccess(_ref.read(secureStorageProvider));
      final token = await keychain.readSessionKey(_key(service.tokenKey));
      final userName = await keychain.readSessionKey(_key(service.userKey));
      final apiUrl = await keychain.readSessionKey(_key(service.apiUrlKey));
      if (!mounted || attempt != _attempt) return;
      if (token != null &&
          token.isNotEmpty &&
          userName != null &&
          userName.isNotEmpty) {
        state = ListenBrainzAccount(
          status: ListenBrainzStatus.connected,
          userName: userName,
          token: token,
          apiUrl: apiUrl == null || apiUrl.isEmpty ? _defaultApiUrl : apiUrl,
        );
        return;
      }
    } on Object catch (error) {
      debugPrint('[${service.name}] restoring the account failed: $error');
    }
    if (mounted && attempt == _attempt) state = _disconnected;
  }

  Future<bool> connect(String token, {String? apiUrl}) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      _fail('Enter your ${service.name} ${service.tokenNoun}');
      return false;
    }
    final endpoint = service.normalizeApiUrl(apiUrl ?? '');
    if (endpoint == null) {
      _fail(
        service.defaultApiUrl == null
            ? 'Enter the address of your ${service.name} server'
            : 'Enter a valid ${service.name} API URL',
      );
      return false;
    }

    final attempt = ++_attempt;
    state = ListenBrainzAccount(
      status: ListenBrainzStatus.connecting,
      apiUrl: endpoint,
    );
    try {
      final userName = await _client.validateToken(trimmed, apiUrl: endpoint);
      if (!mounted || attempt != _attempt) return false;
      final storage = _ref.read(secureStorageProvider);
      await storage.write(key: _key(service.tokenKey), value: trimmed);
      await storage.write(key: _key(service.userKey), value: userName);
      if (endpoint == service.defaultApiUrl) {
        await storage.delete(key: _key(service.apiUrlKey));
      } else {
        await storage.write(key: _key(service.apiUrlKey), value: endpoint);
      }
      if (!mounted || attempt != _attempt) return false;
      state = ListenBrainzAccount(
        status: ListenBrainzStatus.connected,
        userName: userName,
        token: trimmed,
        apiUrl: endpoint,
      );
      Telemetry.integrationConnected(service.id);
      return true;
    } on NotListenBrainzServerException catch (error) {
      if (attempt != _attempt) return false;
      _fail('${error.apiUrl} is not a ${service.name} server');
      return false;
    } on ScrobbleException catch (error) {
      if (attempt != _attempt) return false;
      _fail(
        error.isUnauthorized
            ? '${service.name} did not accept this ${service.tokenNoun}'
            : 'Could not reach ${service.name}: ${error.message}',
      );
      return false;
    } on Object catch (error) {
      if (attempt != _attempt) return false;
      _fail('Connecting failed: $error');
      return false;
    }
  }

  Future<void> disconnect() async {
    _attempt++;
    state = _disconnected;
    final storage = _ref.read(secureStorageProvider);
    for (final key in [service.tokenKey, service.userKey, service.apiUrlKey]) {
      try {
        await storage.delete(key: _key(key));
      } on Object catch (error) {
        debugPrint('[${service.name}] removing $key failed: $error');
      }
    }
  }

  String get _defaultApiUrl => service.defaultApiUrl ?? '';

  ListenBrainzAccount get _disconnected => ListenBrainzAccount(
    status: ListenBrainzStatus.disconnected,
    apiUrl: _defaultApiUrl,
  );

  String _key(String name) => ProfileSecrets.key(name, _profile);

  void markTokenRejected() {
    if (!state.isConnected) return;
    state = ListenBrainzAccount(
      status: ListenBrainzStatus.tokenRejected,
      userName: state.userName,
      token: state.token,
      apiUrl: state.apiUrl,
      error:
          '${service.name} rejected the saved ${service.tokenNoun}. '
          'Connect again with a new one.',
    );
  }

  void _fail(String message) {
    if (!mounted) return;
    state = ListenBrainzAccount(
      status: ListenBrainzStatus.disconnected,
      error: message,
      apiUrl: state.apiUrl,
    );
  }
}

final listenBrainzAccountProvider =
    StateNotifierProvider<ListenBrainzAccountNotifier, ListenBrainzAccount>(
      (ref) => ListenBrainzAccountNotifier(
        ref,
        profile: ref.watch(activeProfileIdProvider),
      ),
    );

final koitoAccountProvider =
    StateNotifierProvider<ListenBrainzAccountNotifier, ListenBrainzAccount>(
      (ref) => ListenBrainzAccountNotifier(
        ref,
        profile: ref.watch(activeProfileIdProvider),
        service: ListenBrainzService.koito,
      ),
    );

StateNotifierProvider<ListenBrainzAccountNotifier, ListenBrainzAccount>
listenBrainzAccountProviderFor(ListenBrainzService service) =>
    switch (service) {
      ListenBrainzService.listenBrainz => listenBrainzAccountProvider,
      ListenBrainzService.koito => koitoAccountProvider,
    };

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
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
  }) : _ref = ref,
       _profile = profile,
       _client = client ?? ListenBrainzClient(),
       super(const ListenBrainzAccount(status: ListenBrainzStatus.loading)) {
    if (restore) unawaited(_restore());
  }

  static const String tokenKey = ProfileSecrets.listenBrainzToken;
  static const String userKey = ProfileSecrets.listenBrainzUser;
  static const String apiUrlKey = ProfileSecrets.listenBrainzApiUrl;
  static const _disconnected = ListenBrainzAccount(
    status: ListenBrainzStatus.disconnected,
  );

  final Ref _ref;
  final String? _profile;
  final ListenBrainzClient _client;
  var _attempt = 0;

  Future<void> _restore() async {
    final attempt = _attempt;
    try {
      final keychain = KeychainAccess(_ref.read(secureStorageProvider));
      final token = await keychain.readSessionKey(_key(tokenKey));
      final userName = await keychain.readSessionKey(_key(userKey));
      final apiUrl = await keychain.readSessionKey(_key(apiUrlKey));
      if (!mounted || attempt != _attempt) return;
      if (token != null &&
          token.isNotEmpty &&
          userName != null &&
          userName.isNotEmpty) {
        state = ListenBrainzAccount(
          status: ListenBrainzStatus.connected,
          userName: userName,
          token: token,
          apiUrl: apiUrl == null || apiUrl.isEmpty
              ? ListenBrainzClient.defaultApiUrl
              : apiUrl,
        );
        return;
      }
    } on Object catch (error) {
      debugPrint('[ListenBrainz] restoring the account failed: $error');
    }
    if (mounted && attempt == _attempt) state = _disconnected;
  }

  Future<bool> connect(String token, {String? apiUrl}) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      _fail('Enter your ListenBrainz user token');
      return false;
    }
    final endpoint = ListenBrainzClient.normalizeApiUrl(apiUrl ?? '');
    if (endpoint == null) {
      _fail('Enter a valid ListenBrainz API URL');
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
      await storage.write(key: _key(tokenKey), value: trimmed);
      await storage.write(key: _key(userKey), value: userName);
      if (endpoint == ListenBrainzClient.defaultApiUrl) {
        await storage.delete(key: _key(apiUrlKey));
      } else {
        await storage.write(key: _key(apiUrlKey), value: endpoint);
      }
      if (!mounted || attempt != _attempt) return false;
      state = ListenBrainzAccount(
        status: ListenBrainzStatus.connected,
        userName: userName,
        token: trimmed,
        apiUrl: endpoint,
      );
      Telemetry.integrationConnected('listenbrainz');
      return true;
    } on NotListenBrainzServerException catch (error) {
      if (attempt != _attempt) return false;
      _fail('${error.apiUrl} is not a ListenBrainz server');
      return false;
    } on ScrobbleException catch (error) {
      if (attempt != _attempt) return false;
      _fail(
        error.isUnauthorized
            ? 'ListenBrainz did not accept this token'
            : 'Could not reach ListenBrainz: ${error.message}',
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
    for (final key in const [tokenKey, userKey, apiUrlKey]) {
      try {
        await storage.delete(key: _key(key));
      } on Object catch (error) {
        debugPrint('[ListenBrainz] removing $key failed: $error');
      }
    }
  }

  String _key(String name) => ProfileSecrets.key(name, _profile);

  void markTokenRejected() {
    if (!state.isConnected) return;
    state = ListenBrainzAccount(
      status: ListenBrainzStatus.tokenRejected,
      userName: state.userName,
      token: state.token,
      apiUrl: state.apiUrl,
      error:
          'ListenBrainz rejected the saved token. Connect again with a new one.',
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

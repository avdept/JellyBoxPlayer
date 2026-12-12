import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jplayer/src/core/scrobbling/scrobble_queue.dart';
import 'package:optional_features/jellybox_cloud.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Service = ({List<String> secrets, List<String> settings});

abstract final class ProfileSecrets {
  static const listenBrainzToken = 'listenbrainz_token';
  static const listenBrainzUser = 'listenbrainz_user';
  static const listenBrainzApiUrl = 'listenbrainz_api_url';
  static const lastFmApiKey = 'lastfm_api_key';
  static const lastFmApiSecret = 'lastfm_api_secret';
  static const lastFmSessionKey = 'lastfm_session_key';
  static const lastFmUser = 'lastfm_user';
  static const koitoApiKey = 'koito_api_key';
  static const koitoUser = 'koito_user';
  static const koitoServerUrl = 'koito_server_url';
  static const rockskyApiKey = 'rocksky_api_key';
  static const rockskyUser = 'rocksky_user';
  static const rockskyApiUrl = 'rocksky_api_url';
  static const String linkAccount = JellyboxCloud.accountStorageKey;

  static const List<String> scrobbleServices = [
    'listenbrainz',
    'lastfm',
    'koito',
    'rocksky',
  ];

  static const _appSettingsKey = 'app_settings';

  static const List<_Service> _services = [
    (
      secrets: [listenBrainzToken],
      settings: [listenBrainzUser, listenBrainzApiUrl],
    ),
    (
      secrets: [lastFmApiKey, lastFmApiSecret, lastFmSessionKey],
      settings: [lastFmUser],
    ),
    (secrets: [koitoApiKey, koitoUser, koitoServerUrl], settings: []),
    (secrets: [rockskyApiKey, rockskyUser, rockskyApiUrl], settings: []),
    (secrets: [linkAccount], settings: []),
  ];

  static String key(String name, String? profileId) =>
      profileId == null ? name : '$name.profile.$profileId';

  static Future<void> adoptAppWide(
    FlutterSecureStorage storage, {
    required List<String> profiles,
    String? active,
  }) async {
    if (profiles.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final settings = _appSettings(prefs);
    for (final service in _services) {
      final values = {
        for (final name in service.secrets)
          if (await storage.read(key: name) case final value?
              when value.isNotEmpty)
            name: value,
      };
      if (values.isEmpty) continue;
      for (final name in service.settings) {
        if (settings[name] case final String value when value.isNotEmpty) {
          values[name] = value;
        }
      }
      for (final profile in profiles) {
        for (final MapEntry(key: name, :value) in values.entries) {
          final scoped = key(name, profile);
          if (await storage.read(key: scoped) == null) {
            await storage.write(key: scoped, value: value);
          }
        }
      }
      for (final name in service.secrets) {
        await storage.delete(key: name);
      }
    }
    final owner = active ?? profiles.first;
    for (final service in scrobbleServices) {
      final legacy = ScrobbleQueue.storageKeyFor(service);
      final pending = prefs.getString(legacy);
      if (pending == null) continue;
      final scoped = ScrobbleQueue.storageKeyFor(service, profile: owner);
      if (prefs.getString(scoped) == null) {
        await prefs.setString(scoped, pending);
      }
      await prefs.remove(legacy);
    }
  }

  static Future<void> deleteFor(
    FlutterSecureStorage storage,
    String profileId,
  ) async {
    for (final service in _services) {
      for (final name in [...service.secrets, ...service.settings]) {
        await storage.delete(key: key(name, profileId));
      }
    }
    final prefs = await SharedPreferences.getInstance();
    for (final service in scrobbleServices) {
      await prefs.remove(
        ScrobbleQueue.storageKeyFor(service, profile: profileId),
      );
    }
  }

  static Future<List<String>> storedLinkAccounts(
    FlutterSecureStorage storage,
    Iterable<String> profiles,
  ) async => [
    for (final profile in profiles)
      if (await storage.read(key: key(linkAccount, profile)) case final value?
          when value.isNotEmpty)
        value,
  ];

  static Map<String, Object?> _appSettings(SharedPreferences prefs) {
    try {
      final stored = prefs.getString(_appSettingsKey);
      if (stored == null) return const {};
      return (jsonDecode(stored) as Map).cast<String, Object?>();
    } on Object {
      return const {};
    }
  }
}

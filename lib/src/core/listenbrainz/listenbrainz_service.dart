import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/data/storages/profile_secrets.dart';

enum ListenBrainzService {
  listenBrainz(
    id: 'listenbrainz',
    name: 'ListenBrainz',
    tokenNoun: 'user token',
    tokenKey: ProfileSecrets.listenBrainzToken,
    userKey: ProfileSecrets.listenBrainzUser,
    apiUrlKey: ProfileSecrets.listenBrainzApiUrl,
    defaultApiUrl: ListenBrainzClient.defaultApiUrl,
  ),
  koito(
    id: 'koito',
    name: 'Koito',
    tokenNoun: 'API key',
    tokenKey: ProfileSecrets.koitoApiKey,
    userKey: ProfileSecrets.koitoUser,
    apiUrlKey: ProfileSecrets.koitoServerUrl,
    apiPath: '/apis/listenbrainz',
  ),
  rocksky(
    id: 'rocksky',
    name: 'Rocksky',
    tokenNoun: 'API key',
    tokenKey: ProfileSecrets.rockskyApiKey,
    userKey: ProfileSecrets.rockskyUser,
    apiUrlKey: ProfileSecrets.rockskyApiUrl,
    defaultApiUrl: 'https://audioscrobbler.rocksky.app',
    maxBatchSize: 1,
  );

  const ListenBrainzService({
    required this.id,
    required this.name,
    required this.tokenNoun,
    required this.tokenKey,
    required this.userKey,
    required this.apiUrlKey,
    this.defaultApiUrl,
    this.apiPath = '',
    this.maxBatchSize = 100,
  });

  final String id;
  final String name;
  final String tokenNoun;
  final String tokenKey;
  final String userKey;
  final String apiUrlKey;
  final String? defaultApiUrl;
  final String apiPath;
  final int maxBatchSize;

  List<String> candidateApiUrls(String input) {
    final value = input.trim();
    if (value.isEmpty) return [?defaultApiUrl];
    final url = _withPath(ListenBrainzClient.normalizeApiUrl(value));
    if (url == null) return const [];
    if (value.contains('://')) return [url];
    return [url, url.replaceFirst('https://', 'http://')];
  }

  bool rejectsKey(String message) {
    if (this != rocksky) return true;
    const prefix = 'Invalid token: ';
    if (!message.startsWith(prefix)) return true;
    final reason = message.substring(prefix.length);
    return reason == 'Invalid token' || reason.contains('session expired');
  }

  String? _withPath(String? url) {
    if (url == null || apiPath.isEmpty || url.endsWith(apiPath)) return url;
    return '$url$apiPath';
  }
}

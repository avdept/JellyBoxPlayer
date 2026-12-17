import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

const _saltLength = 16;
const _hexDigits = '0123456789abcdef';
const _plainPrefix = 'plain:';
const _apiKeyPrefix = 'apikey:';

String subsonicSalt({Random? random}) {
  final rng = random ?? Random.secure();
  return String.fromCharCodes(
    Iterable.generate(
      _saltLength,
      (_) => _hexDigits.codeUnitAt(rng.nextInt(_hexDigits.length)),
    ),
  );
}

String subsonicTokenFor({required String password, required String salt}) =>
    md5.convert(utf8.encode('$password$salt')).toString();

String subsonicServerId(String serverUrl) =>
    serverUrl.trim().replaceAll(RegExp(r'/+$'), '');

class SubsonicCredentials {
  const SubsonicCredentials({
    required this.username,
    required String this.token,
    required String this.salt,
  }) : password = null,
       apiKey = null;

  const SubsonicCredentials.plain({
    required this.username,
    required String this.password,
  }) : token = null,
       salt = null,
       apiKey = null;

  const SubsonicCredentials.apiKey({
    required this.username,
    required String this.apiKey,
  }) : token = null,
       salt = null,
       password = null;

  factory SubsonicCredentials.fromPassword({
    required String username,
    required String password,
    String? salt,
  }) {
    final resolvedSalt = salt ?? subsonicSalt();
    return SubsonicCredentials(
      username: username,
      token: subsonicTokenFor(password: password, salt: resolvedSalt),
      salt: resolvedSalt,
    );
  }

  static SubsonicCredentials? decode({
    required String username,
    required String encodedToken,
  }) {
    if (encodedToken.startsWith(_apiKeyPrefix)) {
      final apiKey = encodedToken.substring(_apiKeyPrefix.length);
      if (apiKey.isEmpty) return null;
      return SubsonicCredentials.apiKey(username: username, apiKey: apiKey);
    }
    if (encodedToken.startsWith(_plainPrefix)) {
      final password = encodedToken.substring(_plainPrefix.length);
      if (password.isEmpty) return null;
      return SubsonicCredentials.plain(username: username, password: password);
    }
    final separator = encodedToken.indexOf(':');
    if (separator <= 0 || separator == encodedToken.length - 1) return null;
    return SubsonicCredentials(
      username: username,
      token: encodedToken.substring(0, separator),
      salt: encodedToken.substring(separator + 1),
    );
  }

  final String username;
  final String? token;
  final String? salt;
  final String? password;
  final String? apiKey;

  bool get usesPlainPassword => password != null;

  bool get usesApiKey => apiKey != null;

  String get encodedToken => switch ((apiKey, password)) {
    (final String apiKey, _) => '$_apiKeyPrefix$apiKey',
    (_, final String password) => '$_plainPrefix$password',
    _ => '$token:$salt',
  };

  Map<String, String> get queryParameters => {
    if (apiKey case final apiKey?)
      'apiKey': apiKey
    else ...{
      'u': username,
      if (password case final password?)
        'p': password
      else ...{
        't': token!,
        's': salt!,
      },
    },
  };
}

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';

void main() {
  group('SubsonicCredentials', () {
    test('- hashes the password with the salt as md5 hex', () {
      final credentials = SubsonicCredentials.fromPassword(
        username: 'joe',
        password: 'sesame',
        salt: 'c19b2d',
      );

      expect(credentials.token, '26719a1196d2a940705a59634eb18eab');
      expect(credentials.queryParameters, {
        'u': 'joe',
        't': '26719a1196d2a940705a59634eb18eab',
        's': 'c19b2d',
      });
    });

    test('- round-trips through the stored token form', () {
      final original = SubsonicCredentials.fromPassword(
        username: 'joe',
        password: 'sesame',
      );

      final decoded = SubsonicCredentials.decode(
        username: 'joe',
        encodedToken: original.encodedToken,
      );

      expect(decoded?.token, original.token);
      expect(decoded?.salt, original.salt);
      expect(decoded?.queryParameters, original.queryParameters);
    });

    test('- sends the plain password when the server rejects tokens', () {
      const credentials = SubsonicCredentials.plain(
        username: 'joe',
        password: 'open:sesame',
      );

      expect(credentials.usesPlainPassword, isTrue);
      expect(credentials.queryParameters, {'u': 'joe', 'p': 'open:sesame'});
      expect(credentials.encodedToken, 'plain:open:sesame');
    });

    test('- sends only the API key, never a username', () {
      const credentials = SubsonicCredentials.apiKey(
        username: 'joe',
        apiKey: 'key:123',
      );

      expect(credentials.usesApiKey, isTrue);
      expect(credentials.queryParameters, {'apiKey': 'key:123'});
      expect(credentials.encodedToken, 'apikey:key:123');
    });

    test('- round-trips API key credentials through the stored token form', () {
      final decoded = SubsonicCredentials.decode(
        username: 'joe',
        encodedToken: 'apikey:key:123',
      );

      expect(decoded?.usesApiKey, isTrue);
      expect(decoded?.username, 'joe');
      expect(decoded?.queryParameters, {'apiKey': 'key:123'});
      expect(
        SubsonicCredentials.decode(username: 'joe', encodedToken: 'apikey:'),
        isNull,
      );
    });

    test('- round-trips plain credentials through the stored token form', () {
      const original = SubsonicCredentials.plain(
        username: 'joe',
        password: 'open:sesame',
      );

      final decoded = SubsonicCredentials.decode(
        username: 'joe',
        encodedToken: original.encodedToken,
      );

      expect(decoded?.usesPlainPassword, isTrue);
      expect(decoded?.password, 'open:sesame');
      expect(decoded?.queryParameters, original.queryParameters);
    });

    test('- keeps decoding token credentials stored before plain auth', () {
      final decoded = SubsonicCredentials.decode(
        username: 'joe',
        encodedToken: '26719a1196d2a940705a59634eb18eab:c19b2d',
      );

      expect(decoded?.usesPlainPassword, isFalse);
      expect(decoded?.token, '26719a1196d2a940705a59634eb18eab');
      expect(decoded?.salt, 'c19b2d');
    });

    test('- rejects malformed stored tokens', () {
      expect(
        SubsonicCredentials.decode(username: 'joe', encodedToken: 'plain:'),
        isNull,
      );
      expect(
        SubsonicCredentials.decode(username: 'joe', encodedToken: ''),
        isNull,
      );
      expect(
        SubsonicCredentials.decode(username: 'joe', encodedToken: 'abc'),
        isNull,
      );
      expect(
        SubsonicCredentials.decode(username: 'joe', encodedToken: 'abc:'),
        isNull,
      );
      expect(
        SubsonicCredentials.decode(username: 'joe', encodedToken: ':salt'),
        isNull,
      );
    });

    test('- generates a fresh 16 character hex salt per login', () {
      final first = subsonicSalt(random: Random(1));
      final second = subsonicSalt(random: Random(2));

      expect(first, matches(RegExp(r'^[0-9a-f]{16}$')));
      expect(second, matches(RegExp(r'^[0-9a-f]{16}$')));
      expect(first, isNot(second));
    });
  });

  test('subsonicServerId strips whitespace and trailing slashes', () {
    expect(
      subsonicServerId(' http://music.local:4533/// '),
      'http://music.local:4533',
    );
    expect(
      subsonicServerId('https://music.local/nav/'),
      'https://music.local/nav',
    );
  });
}

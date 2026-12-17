import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/server_session.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_authenticator.dart';
import 'package:jplayer/src/data/params/params.dart';

import 'subsonic_test_support.dart';

void main() {
  const serverUrl = 'http://music.local';
  const credentials = UserCredentials(
    username: 'joe',
    pw: 'sesame',
    serverUrl: serverUrl,
  );

  late SubsonicFakeServer server;
  late SubsonicAuthenticator authenticator;

  setUpAll(registerSubsonicFallbacks);

  setUp(() {
    server = SubsonicFakeServer();
    authenticator = SubsonicAuthenticator(server.dio);
  });

  group('SubsonicAuthenticator', () {
    test(
      '- signs in with a salted token and never sends the password',
      () async {
        server.ok('ping', const {});

        final session = await authenticator.signIn(
          credentials,
          serverUrl: serverUrl,
        );

        final pings = server.calls('ping');
        expect(pings, hasLength(1));
        expect(pings.single.queryParameters.containsKey('p'), isFalse);
        expect(pings.single.queryParameters['t'], isNotEmpty);
        expect(pings.single.queryParameters['s'], isNotEmpty);
        expect(session.userId, 'joe');
        expect(session.token, isNot(contains('sesame')));
        expect(
          session.token,
          startsWith('${pings.single.queryParameters['t']}:'),
        );
      },
    );

    test(
      '- falls back to the plain password when tokens are unsupported',
      () async {
        server.on(
          'ping',
          (uri) => uri.queryParameters.containsKey('t')
              ? subsonicFailed(41, 'Token-based authentication not supported')
              : subsonicOk(),
        );

        final session = await authenticator.signIn(
          credentials,
          serverUrl: serverUrl,
        );

        final pings = server.calls('ping');
        expect(pings, hasLength(2));
        expect(pings.first.queryParameters.containsKey('p'), isFalse);
        expect(pings.last.queryParameters['p'], 'sesame');
        expect(pings.last.queryParameters.containsKey('t'), isFalse);
        expect(session.token, 'plain:sesame');
      },
    );

    test('- does not retry a wrong password in plain text', () async {
      server.on(
        'ping',
        (_) => subsonicFailed(40, 'Wrong username or password'),
      );

      await expectLater(
        authenticator.signIn(credentials, serverUrl: serverUrl),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
      expect(server.calls('ping'), hasLength(1));
    });
  });

  group('SubsonicAuthenticator API key', () {
    void listExtensions(List<String> names) => server.ok(
      'getOpenSubsonicExtensions',
      {
        'openSubsonicExtensions': [
          for (final name in names)
            {
              'name': name,
              'versions': [1],
            },
        ],
      },
    );

    test('- signs in with the key and learns the username', () async {
      listExtensions(['songLyrics', 'apiKeyAuthentication']);
      server.ok('tokenInfo', {
        'tokenInfo': {'username': 'joe'},
      });

      final session = await authenticator.signInWithApiKey(
        'k3y',
        serverUrl: serverUrl,
      );

      final extensionCall = server.calls('getOpenSubsonicExtensions').single;
      expect(extensionCall.queryParameters.containsKey('apiKey'), isFalse);
      final tokenInfo = server.calls('tokenInfo').single.queryParameters;
      expect(tokenInfo['apiKey'], 'k3y');
      expect(tokenInfo.keys, isNot(contains('u')));
      expect(tokenInfo.keys, isNot(contains('t')));
      expect(tokenInfo.keys, isNot(contains('p')));
      expect(session.userId, 'joe');
      expect(session.userName, 'joe');
      expect(session.token, 'apikey:k3y');
      expect(session.serverId, serverUrl);
    });

    test('- refuses servers without the API key extension', () async {
      listExtensions(['songLyrics']);

      await expectLater(
        authenticator.signInWithApiKey('k3y', serverUrl: serverUrl),
        throwsA(isA<ApiKeyAuthUnsupportedException>()),
      );
      expect(server.calls('tokenInfo'), isEmpty);
    });

    test('- reports a rejected key as unauthorized', () async {
      listExtensions(['apiKeyAuthentication']);
      server.on('tokenInfo', (_) => subsonicFailed(44, 'Invalid API key'));

      await expectLater(
        authenticator.signInWithApiKey('bad', serverUrl: serverUrl),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    });
  });
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_service.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/profile_secrets.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _FakeClient extends ListenBrainzClient {
  final users = <String, String>{'good': 'alex'};
  final apiUrls = <String>[];
  ScrobbleException? failWith;
  Future<String> Function(String token)? validate;

  @override
  Future<String> validateToken(
    String token, {
    String apiUrl = ListenBrainzClient.defaultApiUrl,
  }) async {
    apiUrls.add(apiUrl);
    if (validate case final override?) return override(token);
    if (apiUrl.contains('jellyfin')) {
      throw NotListenBrainzServerException(apiUrl);
    }
    if (failWith case final error?) throw error;
    final user = users[token];
    if (user == null) {
      throw ScrobbleException.fromStatus(401, 'Invalid token');
    }
    return user;
  }
}

final _activeProfile = StateProvider<String?>((ref) => null);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockSecureStorage storage;
  late _FakeClient client;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = MockSecureStorage();
    client = _FakeClient();
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => null);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});
  });

  ProviderContainer build() {
    final container = createProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        activeProfileIdProvider.overrideWith(
          (ref) => ref.watch(_activeProfile),
        ),
        listenBrainzAccountProvider.overrideWith(
          (ref) => ListenBrainzAccountNotifier(
            ref,
            profile: ref.watch(activeProfileIdProvider),
            client: client,
          ),
        ),
      ],
    );
    return container;
  }

  Future<ListenBrainzAccount> settled(ProviderContainer container) async {
    container.read(listenBrainzAccountProvider);
    await container.read(sharedPreferencesProvider.future);
    await pumpEventQueue();
    await pumpEventQueue();
    return container.read(listenBrainzAccountProvider);
  }

  test('starts disconnected when nothing is stored', () async {
    final container = build();
    final account = await settled(container);
    expect(account.status, ListenBrainzStatus.disconnected);
  });

  test('connect validates, stores the token and remembers the user', () async {
    final container = build();
    await settled(container);

    final ok = await container
        .read(listenBrainzAccountProvider.notifier)
        .connect(' good ');

    expect(ok, isTrue);
    final account = container.read(listenBrainzAccountProvider);
    expect(account.status, ListenBrainzStatus.connected);
    expect(account.userName, 'alex');
    expect(account.token, 'good');
    verify(
      () => storage.write(
        key: ProfileSecrets.listenBrainzToken,
        value: 'good',
      ),
    ).called(1);
    verify(
      () => storage.write(
        key: ProfileSecrets.listenBrainzUser,
        value: 'alex',
      ),
    ).called(1);
  });

  test('connect validates against a custom API URL and remembers it', () async {
    final container = build();
    await settled(container);

    final ok = await container
        .read(listenBrainzAccountProvider.notifier)
        .connect('good', apiUrl: 'lb.example.com/1/');

    expect(ok, isTrue);
    expect(client.apiUrls.single, 'https://lb.example.com');
    expect(
      container.read(listenBrainzAccountProvider).apiUrl,
      'https://lb.example.com',
    );
    verify(
      () => storage.write(
        key: ProfileSecrets.listenBrainzApiUrl,
        value: 'https://lb.example.com',
      ),
    ).called(1);
  });

  test('connect rejects an invalid API URL without calling it', () async {
    final container = build();
    await settled(container);

    final ok = await container
        .read(listenBrainzAccountProvider.notifier)
        .connect('good', apiUrl: 'ftp://lb.example.com');

    expect(ok, isFalse);
    expect(client.apiUrls, isEmpty);
    expect(container.read(listenBrainzAccountProvider).error, isNotNull);
  });

  test('connect reports an address that is not ListenBrainz', () async {
    final container = build();
    await settled(container);

    final ok = await container
        .read(listenBrainzAccountProvider.notifier)
        .connect('good', apiUrl: 'https://jellyfin.home');

    expect(ok, isFalse);
    expect(
      container.read(listenBrainzAccountProvider).error,
      'https://jellyfin.home is not a ListenBrainz server',
    );
    verifyNever(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    );
  });

  test('connect reports a rejected token without storing it', () async {
    final container = build();
    await settled(container);

    final ok = await container
        .read(listenBrainzAccountProvider.notifier)
        .connect('bad');

    expect(ok, isFalse);
    final account = container.read(listenBrainzAccountProvider);
    expect(account.status, ListenBrainzStatus.disconnected);
    expect(account.error, contains('did not accept'));
    verifyNever(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    );
  });

  test('connect requires a token', () async {
    final container = build();
    await settled(container);
    final ok = await container
        .read(listenBrainzAccountProvider.notifier)
        .connect('   ');
    expect(ok, isFalse);
    expect(container.read(listenBrainzAccountProvider).error, isNotNull);
  });

  test('restores a connected account from storage', () async {
    when(
      () => storage.read(key: ProfileSecrets.listenBrainzUser),
    ).thenAnswer((_) async => 'alex');
    when(
      () => storage.read(key: ProfileSecrets.listenBrainzToken),
    ).thenAnswer((_) async => 'stored');

    final account = await settled(build());

    expect(account.status, ListenBrainzStatus.connected);
    expect(account.userName, 'alex');
    expect(account.token, 'stored');
    expect(account.apiUrl, ListenBrainzClient.defaultApiUrl);
  });

  test('restores a custom API URL', () async {
    when(
      () => storage.read(key: ProfileSecrets.listenBrainzUser),
    ).thenAnswer((_) async => 'alex');
    when(
      () => storage.read(key: ProfileSecrets.listenBrainzApiUrl),
    ).thenAnswer((_) async => 'https://lb.example.com');
    when(
      () => storage.read(key: ProfileSecrets.listenBrainzToken),
    ).thenAnswer((_) async => 'stored');

    final account = await settled(build());

    expect(account.status, ListenBrainzStatus.connected);
    expect(account.apiUrl, 'https://lb.example.com');
  });

  test('disconnect forgets the token and the user', () async {
    when(
      () => storage.read(key: ProfileSecrets.listenBrainzToken),
    ).thenAnswer((_) async => 'stored');
    when(
      () => storage.read(key: ProfileSecrets.listenBrainzUser),
    ).thenAnswer((_) async => 'alex');
    final container = build();
    await settled(container);

    await container.read(listenBrainzAccountProvider.notifier).disconnect();

    expect(
      container.read(listenBrainzAccountProvider).status,
      ListenBrainzStatus.disconnected,
    );
    for (final key in const [
      ProfileSecrets.listenBrainzToken,
      ProfileSecrets.listenBrainzUser,
      ProfileSecrets.listenBrainzApiUrl,
    ]) {
      verify(() => storage.delete(key: key)).called(1);
    }
  });

  test('each profile keeps its own ListenBrainz account', () async {
    final saved = <String, String>{};
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenAnswer((call) async => saved[call.namedArguments[#key]]);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async {
      saved[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    final container = build();
    void signInAs(String profile) {
      container.read(_activeProfile.notifier).state = profile;
    }

    signInAs('anna');
    await settled(container);
    await container.read(listenBrainzAccountProvider.notifier).connect('good');

    signInAs('ben');
    expect(
      (await settled(container)).status,
      ListenBrainzStatus.disconnected,
    );

    signInAs('anna');
    final anna = await settled(container);
    expect(anna.status, ListenBrainzStatus.connected);
    expect(anna.token, 'good');
    expect(saved.keys, contains('listenbrainz_token.profile.anna'));
    expect(saved.keys, isNot(contains('listenbrainz_token')));
  });

  test('a slow restore does not overwrite a completed connect', () async {
    final gate = Completer<String?>();
    when(
      () => storage.read(key: ProfileSecrets.listenBrainzToken),
    ).thenAnswer((_) => gate.future);
    final container = build()..read(listenBrainzAccountProvider);
    await container.read(sharedPreferencesProvider.future);
    await pumpEventQueue();

    await container.read(listenBrainzAccountProvider.notifier).connect('good');
    gate.complete(null);
    await pumpEventQueue();

    final account = container.read(listenBrainzAccountProvider);
    expect(account.status, ListenBrainzStatus.connected);
    expect(account.userName, 'alex');
  });

  test('a disconnect during connect wins', () async {
    final gate = Completer<String>();
    client.validate = (_) => gate.future;
    final container = build();
    await settled(container);
    final notifier = container.read(listenBrainzAccountProvider.notifier);

    final connecting = notifier.connect('good');
    await notifier.disconnect();
    gate.complete('alex');
    expect(await connecting, isFalse);

    expect(
      container.read(listenBrainzAccountProvider).status,
      ListenBrainzStatus.disconnected,
    );
    verifyNever(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    );
  });

  test('markTokenRejected only applies to a connected account', () async {
    final container = build();
    await settled(container);
    final notifier = container.read(listenBrainzAccountProvider.notifier)
      ..markTokenRejected();
    expect(
      container.read(listenBrainzAccountProvider).status,
      ListenBrainzStatus.disconnected,
    );
    await notifier.connect('good');
    notifier.markTokenRejected();
    expect(
      container.read(listenBrainzAccountProvider).status,
      ListenBrainzStatus.tokenRejected,
    );
  });

  group('Koito', () {
    ProviderContainer buildKoito() => createProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        activeProfileIdProvider.overrideWith((ref) => null),
        koitoAccountProvider.overrideWith(
          (ref) => ListenBrainzAccountNotifier(
            ref,
            client: client,
            service: ListenBrainzService.koito,
          ),
        ),
      ],
    );

    Future<ListenBrainzAccountNotifier> settledKoito(
      ProviderContainer container,
    ) async {
      container.read(koitoAccountProvider);
      await container.read(sharedPreferencesProvider.future);
      await pumpEventQueue();
      await pumpEventQueue();
      return container.read(koitoAccountProvider.notifier);
    }

    test('connect adds the ListenBrainz path to the server address', () async {
      final container = buildKoito();
      final notifier = await settledKoito(container);

      expect(
        await notifier.connect('good', apiUrl: 'koito.home:4110/'),
        isTrue,
      );

      expect(
        client.apiUrls.single,
        'https://koito.home:4110/apis/listenbrainz',
      );
      verify(
        () => storage.write(key: ProfileSecrets.koitoApiKey, value: 'good'),
      ).called(1);
      verify(
        () => storage.write(
          key: ProfileSecrets.koitoServerUrl,
          value: 'https://koito.home:4110/apis/listenbrainz',
        ),
      ).called(1);
      verifyNever(
        () => storage.write(
          key: ProfileSecrets.listenBrainzToken,
          value: any(named: 'value'),
        ),
      );
    });

    test(
      'connect accepts the full ListenBrainz URL from the Koito docs',
      () async {
        final container = buildKoito();
        final notifier = await settledKoito(container);

        await notifier.connect(
          'good',
          apiUrl: 'http://koito.home/apis/listenbrainz/1',
        );

        expect(client.apiUrls.single, 'http://koito.home/apis/listenbrainz');
      },
    );

    test('connect requires a server address', () async {
      final container = buildKoito();
      final notifier = await settledKoito(container);

      expect(await notifier.connect('good'), isFalse);

      expect(client.apiUrls, isEmpty);
      expect(
        container.read(koitoAccountProvider).error,
        'Enter the address of your Koito server',
      );
    });

    test('connect names Koito when the address is another server', () async {
      final container = buildKoito();
      final notifier = await settledKoito(container);

      await notifier.connect('good', apiUrl: 'https://jellyfin.home');

      expect(
        container.read(koitoAccountProvider).error,
        'https://jellyfin.home is not a Koito server',
      );
    });

    test('an address without a scheme falls back to http', () async {
      client.validate = (_) async {
        if (client.apiUrls.last.startsWith('https://')) {
          throw ScrobbleException.fromStatus(null, 'Connection refused');
        }
        return 'alex';
      };
      final container = buildKoito();
      final notifier = await settledKoito(container);

      expect(await notifier.connect('good', apiUrl: 'koito.home:4110'), isTrue);

      expect(client.apiUrls, [
        'https://koito.home:4110/apis/listenbrainz',
        'http://koito.home:4110/apis/listenbrainz',
      ]);
      expect(
        container.read(koitoAccountProvider).apiUrl,
        'http://koito.home:4110/apis/listenbrainz',
      );
      verify(
        () => storage.write(
          key: ProfileSecrets.koitoServerUrl,
          value: 'http://koito.home:4110/apis/listenbrainz',
        ),
      ).called(1);
    });

    test('a rejected key over https is not retried over http', () async {
      final container = buildKoito();
      final notifier = await settledKoito(container);

      expect(await notifier.connect('bad', apiUrl: 'koito.home'), isFalse);

      expect(client.apiUrls, ['https://koito.home/apis/listenbrainz']);
      expect(
        container.read(koitoAccountProvider).error,
        'Koito did not accept this API key',
      );
    });

    test('an explicit https address is not retried over http', () async {
      client.failWith = ScrobbleException.fromStatus(null, 'Handshake error');
      final container = buildKoito();
      final notifier = await settledKoito(container);

      await notifier.connect('good', apiUrl: 'https://koito.home');

      expect(client.apiUrls, ['https://koito.home/apis/listenbrainz']);
    });

    test('keeps the https answer when http cannot be reached', () async {
      client.validate = (_) async {
        if (client.apiUrls.last.startsWith('https://')) {
          throw NotListenBrainzServerException(client.apiUrls.last);
        }
        throw ScrobbleException.fromStatus(null, 'Connection refused');
      };
      final container = buildKoito();
      final notifier = await settledKoito(container);

      await notifier.connect('good', apiUrl: 'nas.home');

      expect(client.apiUrls, hasLength(2));
      expect(
        container.read(koitoAccountProvider).error,
        'nas.home is not a Koito server',
      );
    });
  });

  test('Rocksky connects to its hosted API by default', () async {
    final container = createProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        activeProfileIdProvider.overrideWith((ref) => null),
        rockskyAccountProvider.overrideWith(
          (ref) => ListenBrainzAccountNotifier(
            ref,
            client: client,
            service: ListenBrainzService.rocksky,
          ),
        ),
      ],
    );
    final notifier = container.read(rockskyAccountProvider.notifier);
    await container.read(sharedPreferencesProvider.future);
    await pumpEventQueue();
    await pumpEventQueue();

    expect(
      await notifier.connect('good', apiUrl: notifier.state.apiUrl),
      isTrue,
    );

    expect(client.apiUrls.single, 'https://audioscrobbler.rocksky.app');
    verify(
      () => storage.write(key: ProfileSecrets.rockskyApiKey, value: 'good'),
    ).called(1);
    verify(() => storage.delete(key: ProfileSecrets.rockskyApiUrl)).called(1);
  });
}

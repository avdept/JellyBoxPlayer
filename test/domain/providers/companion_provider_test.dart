import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/companion/companion_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/companion_import_provider.dart';
import 'package:jplayer/src/domain/providers/companion_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/companion/fake_companion.dart';
import '../../provider_container.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCompanion fake;
  late MockSecureStorage storage;
  late Map<String, String> stored;

  setUp(() async {
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    fake = await FakeCompanion.start();
    stored = {};
    storage = MockSecureStorage();
    when(() => storage.read(key: any(named: 'key'))).thenAnswer(
      (i) async => stored[i.namedArguments[#key] as String],
    );
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async {
      stored[i.namedArguments[#key] as String] =
          i.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((i) async {
      stored.remove(i.namedArguments[#key] as String);
    });
  });

  tearDown(() => fake.close());

  ProviderContainer build() => createProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(storage),
      deviceNameProvider.overrideWithValue('Test Mac'),
      companionProvider.overrideWith(
        (ref) => CompanionNotifier(
          ref,
          pollInterval: const Duration(milliseconds: 100),
        ),
      ),
    ],
  );

  Future<void> until(bool Function() done) async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) fail('condition never became true');
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  Future<ProviderContainer> paired() async {
    final container = build();
    await container.read(sharedPreferencesProvider.future);
    await until(
      () => container.read(companionProvider).status != CompanionStatus.loading,
    );
    unawaited(container.read(companionProvider.notifier).pair(fake.url));
    await until(
      () => container.read(companionProvider).status == CompanionStatus.pairing,
    );
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    fake.approve('jbxd_t');
    await until(() => container.read(companionProvider).isPaired);
    return container;
  }

  test('pairing shows the code, then keeps the token once approved', () async {
    final container = build();
    await container.read(sharedPreferencesProvider.future);
    await until(
      () => container.read(companionProvider).status != CompanionStatus.loading,
    );

    unawaited(container.read(companionProvider.notifier).pair(fake.url));
    await until(
      () => container.read(companionProvider).status == CompanionStatus.pairing,
    );
    expect(container.read(companionProvider).pairing?.displayCode, 'ABC 123');
    expect(container.read(companionProvider).name, 'nas');

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(container.read(companionProvider).isPaired, isFalse);
    fake.approve('jbxd_t');
    await until(() => container.read(companionProvider).isPaired);

    expect(stored[CompanionNotifier.tokenKey], 'jbxd_t');
    expect(
      container
          .read(appSettingsProvider.notifier)
          .valueOf(AppSetting.companionUrl),
      fake.url,
    );
  });

  test('an expired code goes back to unpaired with a message', () async {
    final container = build();
    await container.read(sharedPreferencesProvider.future);
    unawaited(container.read(companionProvider.notifier).pair(fake.url));
    await until(
      () => container.read(companionProvider).status == CompanionStatus.pairing,
    );
    fake.pairingExpired = true;
    await until(
      () =>
          container.read(companionProvider).status == CompanionStatus.unpaired,
    );
    expect(container.read(companionProvider).error, isNotNull);
    expect(stored, isEmpty);
  });

  test(
    'a device removed on the companion is unpaired on the next check',
    () async {
      final container = await paired();
      fake.validTokens.clear();

      await container.read(companionProvider.notifier).refresh();

      expect(
        container.read(companionProvider).status,
        CompanionStatus.unpaired,
      );
      expect(container.read(companionProvider).error, isNotNull);
      expect(stored.containsKey(CompanionNotifier.tokenKey), isFalse);
    },
  );

  test(
    'sent files become a job, and a duplicate album can be replaced',
    () async {
      final container = await paired();
      final imports = container.read(companionImportProvider.notifier);
      final data = Uint8List.fromList(List.generate(5000, (i) => i % 200));

      await imports.send([
        UploadItem(
          relativePath: 'Album/01.flac',
          length: data.length,
          read: (s, e) => Stream.value(data.sublist(s, e)),
        ),
      ], title: 'Album');

      final batch = container.read(companionImportProvider).batches.single;
      expect(batch.status, UploadBatchStatus.started);
      expect(batch.jobId, 'j1');
      expect(fake.createdJobs.single, ['up1']);
      expect(fake.uploads['up1'], data);

      await fake.sendEvent('job', FakeCompanion.job('j1'));
      await until(
        () =>
            container
                .read(companionImportProvider)
                .jobs['j1']
                ?.albums
                .isNotEmpty ??
            false,
      );
      final album = container
          .read(companionImportProvider)
          .jobs['j1']!
          .albums
          .single;
      expect(album.isDuplicate, isTrue);

      await imports.add('j1', album);
      expect(
        container.read(companionImportProvider).albumErrors[albumKey('j1', 0)],
        contains('already'),
      );

      await imports.add('j1', album, duplicate: 'replace');
      expect(fake.added.last, contains('replace'));
      expect(container.read(companionImportProvider).albumErrors, isEmpty);
      expect(
        container.read(companionImportProvider).jobs['j1']!.albums.single.busy,
        isTrue,
      );
    },
  );

  test('unpairing clears the imports and tells the companion', () async {
    final container = await paired();
    await container.read(companionProvider.notifier).unpair();

    expect(fake.validTokens, isEmpty);
    expect(container.read(companionImportProvider).isEmpty, isTrue);
    expect(stored.containsKey(CompanionNotifier.tokenKey), isFalse);
  });

  test(
    'the live check tells a companion from other servers and dead ports',
    () async {
      final ok = await checkCompanion(fake.url.replaceFirst('http://', ''));
      expect(ok, isA<CompanionReachable>());
      expect((ok as CompanionReachable).companion.name, 'nas');

      final other = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => other.close(force: true));
      other.listen((r) async {
        r.response
          ..statusCode = 200
          ..headers.contentType = ContentType.html
          ..write('<html>Jellyfin</html>');
        await r.response.close();
      });
      final wrong = await checkCompanion('127.0.0.1:${other.port}');
      expect(wrong, isA<CompanionUnreachable>());
      expect(
        (wrong as CompanionUnreachable).message,
        contains('not a JellyBox Companion'),
      );

      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = closed.port;
      await closed.close();
      final dead = await checkCompanion('127.0.0.1:$port');
      expect(
        (dead as CompanionUnreachable).message,
        contains('Nothing answers'),
      );
    },
  );

  test(
    'closing an upload that still waits for review removes it from the companion',
    () async {
      final container = await paired();
      final imports = container.read(companionImportProvider.notifier);
      final data = Uint8List.fromList([1, 2, 3]);
      await imports.send([
        UploadItem(
          relativePath: 'Album/01.flac',
          length: data.length,
          read: (s, e) => Stream.value(data.sublist(s, e)),
        ),
      ], title: 'Album');
      await fake.sendEvent('job', FakeCompanion.job('j1'));
      await until(
        () =>
            container
                .read(companionImportProvider)
                .jobs['j1']
                ?.albums
                .isNotEmpty ??
            false,
      );

      await imports.dismiss(
        container.read(companionImportProvider).batches.single,
      );

      expect(fake.deletedJobs, ['j1']);
      expect(container.read(companionImportProvider).isEmpty, isTrue);
    },
  );

  test('closing a finished upload keeps it in the companion history', () async {
    final container = await paired();
    final imports = container.read(companionImportProvider.notifier);
    final data = Uint8List.fromList([1, 2, 3]);
    await imports.send([
      UploadItem(
        relativePath: 'Album/01.flac',
        length: data.length,
        read: (s, e) => Stream.value(data.sublist(s, e)),
      ),
    ], title: 'Album');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await fake.sendEvent(
      'job',
      FakeCompanion.job(
        'j1',
        state: 'done',
        albumState: 'done',
        updatedAt: '2026-12-14T10:05:00Z',
      ),
    );
    await until(
      () => container.read(companionImportProvider).jobs['j1']?.state == 'done',
    );

    await imports.dismiss(
      container.read(companionImportProvider).batches.single,
    );

    expect(fake.deletedJobs, isEmpty);
    expect(container.read(companionImportProvider).isEmpty, isTrue);
  });

  test(
    'reopening the import list drops finished uploads and keeps open ones',
    () async {
      final container = await paired();
      final imports = container.read(companionImportProvider.notifier);
      final data = Uint8List.fromList([1, 2, 3]);
      await imports.send([
        UploadItem(
          relativePath: 'Album/01.flac',
          length: data.length,
          read: (s, e) => Stream.value(data.sublist(s, e)),
        ),
      ], title: 'Album');
      await fake.sendEvent('job', FakeCompanion.job('j1'));
      await until(
        () =>
            container
                .read(companionImportProvider)
                .jobs['j1']
                ?.albums
                .isNotEmpty ??
            false,
      );

      imports.clearFinished();
      expect(container.read(companionImportProvider).batches, hasLength(1));

      await fake.sendEvent(
        'job',
        FakeCompanion.job(
          'j1',
          state: 'done',
          albumState: 'done',
          updatedAt: '2026-12-14T10:05:00Z',
        ),
      );
      await until(
        () =>
            container.read(companionImportProvider).jobs['j1']?.finished ??
            false,
      );

      imports.clearFinished();
      expect(container.read(companionImportProvider).isEmpty, isTrue);
    },
  );
}

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/companion/companion_client.dart';
import 'package:jplayer/src/core/companion/companion_files.dart';

import 'fake_companion.dart';

UploadItem bytesItem(String path, List<int> data) => UploadItem(
  relativePath: path,
  length: data.length,
  read: (start, end) =>
      Stream.value(Uint8List.fromList(data.sublist(start, end))),
);

void main() {
  late FakeCompanion fake;

  setUp(() async {
    fake = await FakeCompanion.start();
    fake.validTokens.add('jbxd_t');
  });

  tearDown(() => fake.close());

  test('addresses without a port get the companion port', () {
    expect(
      CompanionClient.normalizeBaseUrl('192.168.1.5'),
      'http://192.168.1.5:4550',
    );
    expect(
      CompanionClient.normalizeBaseUrl('http://nas:8080/'),
      'http://nas:8080',
    );
    expect(CompanionClient.normalizeBaseUrl(' '), '');
  });

  test('a reverse proxy on a standard port keeps that port', () {
    const expected = {
      'https://import.example.com': 'https://import.example.com',
      'https://import.example.com:443/': 'https://import.example.com',
      'https://example.com/import/': 'https://example.com/import',
      'https://import.example.com:8443': 'https://import.example.com:8443',
      'https://import.example.com:4550': 'https://import.example.com:4550',
      'http://import.example.com:80': 'http://import.example.com:80',
      'import.example.com:80': 'http://import.example.com:80',
      'http://192.168.1.5': 'http://192.168.1.5:4550',
    };
    for (final MapEntry(key: typed, value: url) in expected.entries) {
      expect(CompanionClient.normalizeBaseUrl(typed), url, reason: typed);
      expect(CompanionClient.normalizeBaseUrl(url), url, reason: 'saved $url');
    }
  });

  test('uploads stay on the paired address behind an https proxy', () async {
    fake.uploadOrigin = 'http://wrong.invalid';
    final id = await CompanionClient(
      fake.url,
      token: 'jbxd_t',
    ).upload(bytesItem('Album/01.flac', [1, 2, 3]));

    expect(fake.uploads[id], [1, 2, 3]);
  });

  test(
    'a file bigger than a chunk arrives whole, in chunk-sized pieces',
    () async {
      final data = List<int>.generate(
        CompanionClient.chunkSize + 1000,
        (i) => i % 251,
      );
      final progress = <int>[];
      final id = await CompanionClient(fake.url, token: 'jbxd_t').upload(
        bytesItem('Album/01.flac', data),
        onProgress: progress.add,
      );

      expect(fake.uploads[id], data);
      expect(fake.uploadPaths[id], 'Album/01.flac');
      expect(fake.patchSizes, [CompanionClient.chunkSize, 1000]);
      expect(progress.last, data.length);
    },
  );

  test(
    'a dropped connection resumes from where the companion stopped',
    () async {
      fake
        ..failNextPatches = 1
        ..failPatchAfterBytes = 300000;
      final data = List<int>.generate(900000, (i) => i % 7);

      final id = await CompanionClient(
        fake.url,
        token: 'jbxd_t',
      ).upload(bytesItem('a.flac', data));

      expect(fake.uploads[id], data);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );

  test('a removed device gets an unauthorized error', () async {
    final client = CompanionClient(fake.url, token: 'jbxd_gone');
    await expectLater(
      client.upload(bytesItem('a.flac', [1, 2, 3])),
      throwsA(
        isA<CompanionException>().having(
          (e) => e.unauthorized,
          'unauthorized',
          true,
        ),
      ),
    );
  });

  test('job events are read from the stream as they come', () async {
    final client = CompanionClient(fake.url, token: 'jbxd_t');
    final events = <CompanionEvent>[];
    final sub = client.events().listen(events.add);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    await fake.sendEvent('job', FakeCompanion.job('j1'));
    await fake.sendEvent('ping', 1);
    await fake.sendEvent('job_deleted', {'id': 'j1'});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await sub.cancel();

    expect(events, hasLength(2));
    final changed = events.first as JobChanged;
    expect(changed.job.albums.single.title, 'Album');
    expect(changed.job.albums.single.trackCount, 2);
    expect((events.last as JobDeleted).id, 'j1');
  });

  test(
    'a folder keeps its name in the paths and leaves out system junk',
    () async {
      final dir = await Directory.systemTemp.createTemp('companion');
      addTearDown(() => dir.delete(recursive: true));
      final album = await Directory(
        '${dir.path}/Some Album/CD1',
      ).create(recursive: true);
      await File('${album.path}/01.flac').writeAsBytes([1, 2, 3]);
      await File('${album.path}/.DS_Store').writeAsBytes([0]);
      await File('${dir.path}/Some Album/cover.jpg').writeAsBytes([4, 5]);
      final loose = await File('${dir.path}/single.mp3').writeAsBytes([9]);

      final items = await collectPaths(['${dir.path}/Some Album', loose.path]);

      expect(items.map((i) => i.relativePath), [
        'Some Album/CD1/01.flac',
        'Some Album/cover.jpg',
        'single.mp3',
      ]);
      expect(items.first.length, 3);
      expect(await items.first.read(1, 3).expand((b) => b).toList(), [2, 3]);
    },
  );
}

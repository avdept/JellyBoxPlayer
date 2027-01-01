@TestOn('mac-os')
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/mpv/mpv_audio_platform.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' show MpvAudioKit;

const _rate = 8000;

Uint8List _wav(Duration length) {
  final samples = _rate * length.inMilliseconds ~/ 1000;
  final data = ByteData(44 + samples * 2);
  void text(int at, String value) {
    for (final (i, unit) in value.codeUnits.indexed) {
      data.setUint8(at + i, unit);
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + samples * 2, Endian.little);
  text(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  data.setUint32(40, samples * 2, Endian.little);
  return data.buffer.asUint8List();
}

void main() {
  const patience = Duration(seconds: 8);
  late HttpServer server;
  late AudioPlayer player;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    MpvAudioKit.ensureInitialized();
    JustAudioPlatform.instance = MpvAudioPlatform(audioDriver: 'null');
  });

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final response = request.response;
      final name = request.uri.pathSegments.first;
      await Future<void>.delayed(const Duration(milliseconds: 40));
      if (name.startsWith('missing')) {
        response.statusCode = HttpStatus.notFound;
        await response.close();
        return;
      }
      if (name.startsWith('refused') || name.startsWith('broken')) {
        response.statusCode = name.startsWith('refused')
            ? HttpStatus.forbidden
            : HttpStatus.badGateway;
        await response.close();
        return;
      }
      final body = _wav(Duration(seconds: int.parse(name.split('-').first)));
      final range = RegExp(
        r'bytes=(\d+)-(\d*)',
      ).firstMatch(request.headers.value(HttpHeaders.rangeHeader) ?? '');
      final start = int.parse(range?[1] ?? '0');
      final end = int.tryParse(range?[2] ?? '') ?? body.length - 1;
      if (range != null) {
        response
          ..statusCode = HttpStatus.partialContent
          ..headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes $start-$end/${body.length}',
          );
      }
      response
        ..headers.contentType = ContentType('audio', 'wav')
        ..headers.set(HttpHeaders.acceptRangesHeader, 'bytes')
        ..contentLength = end - start + 1
        ..add(Uint8List.sublistView(body, start, end + 1));
      await response.close().catchError((Object _) {});
    });
    player = AudioPlayer(
      handleInterruptions: false,
      handleAudioSessionActivation: false,
    );
  });

  tearDown(() async {
    await player.dispose();
    await server.close(force: true);
  });

  AudioSource song(String name) => AudioSource.uri(
    Uri.parse('http://127.0.0.1:${server.port}/$name'),
    tag: name,
  );

  Future<void> until(bool Function() done, String what) async {
    final watch = Stopwatch()..start();
    while (!done()) {
      if (watch.elapsed > patience) {
        fail(
          'no $what: index ${player.currentIndex}, ${player.position}, '
          '${player.playerState}',
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  Future<void> load(
    List<String> names, {
    int index = 0,
    Duration position = Duration.zero,
  }) => player
      .setAudioSources(
        [for (final name in names) song(name)],
        initialIndex: index,
        initialPosition: position,
      )
      .timeout(patience);

  test('- loads paused with the duration of the chosen song', () async {
    await load(['5-a', '7-b', '9-c'], index: 1);

    expect(player.currentIndex, 1);
    expect(player.duration, const Duration(seconds: 7));
    expect(player.processingState, ProcessingState.ready);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(player.position, Duration.zero);
  });

  test('- starts at the saved position', () async {
    await load(['30-a'], position: const Duration(seconds: 12));

    await until(
      () => player.processingState == ProcessingState.ready,
      'ready player',
    );
    expect(player.position.inSeconds, 12);
    unawaited(player.play());
    await until(() => player.position.inMilliseconds > 12300, 'progress');
    expect(player.position.inSeconds, lessThan(16));
  });

  test('- plays through the queue and completes', () async {
    await load(['1-a', '1-b']);
    unawaited(player.play());

    await until(() => player.currentIndex == 1, 'second song');
    expect(player.duration, anyOf(isNull, const Duration(seconds: 1)));
    await until(
      () => player.processingState == ProcessingState.completed,
      'end of the queue',
    );
    expect(player.currentIndex, 1);
  });

  test('- moves on when the same song is queued twice', () async {
    await load(['1-a', '1-a', '20-b']);
    unawaited(player.play());

    await until(() => player.currentIndex == 1, 'repeat of the song');
    await until(() => player.currentIndex == 2, 'song after the repeat');
  });

  test('- skips to another song without starting it while paused', () async {
    await load(['20-a', '21-b', '22-c']);

    await player.seek(const Duration(seconds: 5), index: 2);
    await until(
      () => player.duration == const Duration(seconds: 22),
      'third song',
    );
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(player.currentIndex, 2);
    expect(player.position.inSeconds, 5);
    expect(player.playing, isFalse);
  });

  test('- skips and seeks while playing', () async {
    await load(['20-a', '21-b']);
    unawaited(player.play());
    await until(() => player.position.inMilliseconds > 200, 'progress');

    await player.seek(const Duration(seconds: 10), index: 1);
    await until(
      () => player.position.inMilliseconds > 10200,
      'progress in the second song',
    );
    expect(player.currentIndex, 1);

    await player.seek(const Duration(seconds: 3));
    await until(
      () =>
          player.position.inMilliseconds > 3200 &&
          player.position.inSeconds < 8,
      'progress after the seek',
    );
  });

  test('- keeps the playing song through queue edits', () async {
    await load(['20-a', '21-b', '22-c']);
    unawaited(player.play());
    await player.seek(const Duration(seconds: 8));
    await until(() => player.position.inMilliseconds > 8200, 'progress');

    await player.insertAudioSources(0, [song('5-x'), song('6-y')]);
    await until(() => player.currentIndex == 2, 'shifted index');
    expect(player.position.inSeconds, greaterThanOrEqualTo(8));

    await player.moveAudioSource(2, 4);
    await until(() => player.currentIndex == 4, 'moved index');
    await player.removeAudioSourceRange(0, 2);
    await until(() => player.currentIndex == 2, 'index after the removal');
    expect(player.duration, const Duration(seconds: 20));
    expect(player.position.inSeconds, greaterThanOrEqualTo(8));

    await player.seek(Duration.zero, index: 0);
    await until(
      () => player.duration == const Duration(seconds: 21),
      'first song of the edited queue',
    );
  });

  test('- a song that cannot be loaded fails the load', () async {
    await expectLater(
      load(['missing-a', '5-b']),
      throwsA(isA<PlayerException>()),
    );
  });

  test('- a song that fails later reports its own index', () async {
    final errors = <PlayerException>[];
    final subscription = player.errorStream.listen(errors.add);
    addTearDown(subscription.cancel);
    await load(['1-a', 'missing-b', '5-c']);
    unawaited(player.play());

    await until(() => errors.isNotEmpty, 'error');
    expect(errors.first.index, 1);
    expect(player.currentIndex, 1);

    await load(['5-c']);
    expect(player.duration, const Duration(seconds: 5));
  });

  for (final name in ['refused', 'broken']) {
    test('- a $name song fails the load while paused', () async {
      await expectLater(load([name]), throwsA(isA<PlayerException>()));

      await load(['5-a']);
      expect(player.duration, const Duration(seconds: 5));
    });

    test('- a skip to a $name song while paused reports it', () async {
      final errors = <PlayerException>[];
      player.errorStream.listen(errors.add);
      await load(['5-a', '5-b', name]);

      unawaited(player.seek(Duration.zero, index: 2));
      await until(() => errors.isNotEmpty, 'error');

      expect(errors.single.index, 2);
    });
  }

  test('- a refused song fails without retries while playing', () async {
    final errors = <PlayerException>[];
    player.errorStream.listen(errors.add);
    await load(['1-a', 'refused']);
    unawaited(player.play());

    await until(() => errors.isNotEmpty, 'error');

    expect(errors.single.index, 1);
  });

  test('- the last of two quick loads wins', () async {
    final first = load(['5-a']);
    final settled = expectLater(
      first,
      throwsA(isA<PlayerInterruptedException>()),
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await load(['9-b']);

    await settled;
    expect(player.duration, const Duration(seconds: 9));
  });

  test('- repeats one song', () async {
    await load(['1-a', '5-b']);
    await player.setLoopMode(LoopMode.one);
    unawaited(player.play());

    await Future<void>.delayed(const Duration(milliseconds: 2500));
    expect(player.currentIndex, 0);
    expect(player.processingState, isNot(ProcessingState.completed));
  });

  test('- plays from the saved position when the output opens late', () async {
    final platform = JustAudioPlatform.instance;
    JustAudioPlatform.instance = MpvAudioPlatform(
      audioDriver: 'null',
      opensOutputOnPlay: true,
    );
    addTearDown(() => JustAudioPlatform.instance = platform);

    await load(['30-a'], position: const Duration(seconds: 12));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(player.position.inSeconds, 12);

    unawaited(player.play());
    await until(() => player.position.inMilliseconds > 12500, 'progress');
    expect(player.position.inSeconds, lessThan(16));
  });
}

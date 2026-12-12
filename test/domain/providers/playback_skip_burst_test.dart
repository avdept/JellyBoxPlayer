import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playback_report.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' hide equals;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeTarget implements PlaybackTarget {
  final _controller = StreamController<TargetPlaybackState>.broadcast();
  final calls = <String>[];

  TargetPlaybackState _state = TargetPlaybackState.idle;
  var _count = 0;
  Completer<void>? holdSkipTo;

  @override
  PlaybackTargetKind get kind => PlaybackTargetKind.local;

  @override
  String get id => 'local';

  @override
  String get name => 'This device';

  @override
  StreamTargetProfile get streamProfile =>
      StreamTargetProfile.localPlayer(isAndroid: false);

  @override
  bool get supportsLocalFiles => true;

  @override
  TargetPlaybackState get state => _state;

  @override
  Stream<TargetPlaybackState> get stateStream => _controller.stream;

  int get _index => _state.currentIndex ?? 0;

  @override
  Future<void> load(
    List<TargetTrack> tracks, {
    required int initialIndex,
    required Duration initialPosition,
    required bool autoPlay,
  }) async {
    _count = tracks.length;
    emit(index: initialIndex, position: initialPosition);
  }

  void emit({required int index, Duration position = Duration.zero}) {
    _state = TargetPlaybackState(
      status: PlaybackStatus.playing,
      position: position,
      currentIndex: index,
    );
    _controller.add(_state);
  }

  @override
  Future<void> seekToNext() async {
    calls.add('next');
    if (_index < _count - 1) emit(index: _index + 1);
  }

  @override
  Future<void> seekToPrevious() async {
    calls.add('previous');
    if (_state.position > const Duration(seconds: 3)) {
      emit(index: _index);
    } else if (_index > 0) {
      emit(index: _index - 1);
    }
  }

  @override
  Future<void> skipTo(int index) async {
    calls.add('skipTo $index');
    final hold = holdSkipTo;
    if (hold != null) await hold.future;
    emit(index: index);
  }

  @override
  Future<void> pause() async {}

  @override
  Future<void> play() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> setVolume(double level) async {}

  @override
  Future<void> dispose() async => _controller.close();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockMediaServerClient extends Mock implements MediaServerClient {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late ProviderContainer container;
  late _FakeTarget target;
  late MediaServerClient client;

  const album = LibraryItem(id: 'album', name: 'Album', kind: ItemKind.album);
  final songs = [
    for (var i = 0; i < 20; i++)
      LibraryItem(
        id: 'song$i',
        name: 'song $i',
        kind: ItemKind.song,
        duration: const Duration(minutes: 3),
      ),
  ];

  const settle = Duration(milliseconds: 60);

  Future<void> settled() =>
      Future<void>.delayed(settle + const Duration(milliseconds: 60));

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('skip_burst_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
    registerFallbackValue(songs.first);
    registerFallbackValue(StreamTargetProfile.download(isAndroid: false));
    registerFallbackValue(
      const PlaybackReport(itemId: 'fallback', playSessionId: 'fallback'),
    );
    PlaybackNotifier.skipBurstGap = const Duration(milliseconds: 300);
    PlaybackNotifier.skipBurstSettle = settle;
  });

  tearDownAll(() {
    PlaybackNotifier.skipBurstGap = const Duration(milliseconds: 600);
    PlaybackNotifier.skipBurstSettle = const Duration(milliseconds: 450);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    deviceId = 'test-device';
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));

    target = _FakeTarget();
    client = _MockMediaServerClient();
    when(
      () => client.resolveStreamSource(
        any(),
        playSessionId: any(named: 'playSessionId'),
        target: any(named: 'target'),
      ),
    ).thenAnswer(
      (_) async => StreamSource(
        uri: Uri.parse('http://server/audio/stream'),
        isHls: false,
        outputContainer: 'flac',
        mimeType: 'audio/flac',
      ),
    );
    when(() => client.reportPlaybackStarted(any())).thenAnswer((_) async {});
    when(() => client.reportPlaybackStopped(any())).thenAnswer((_) async {});
    when(() => client.reportPlaybackProgress(any())).thenAnswer((_) async {});
    when(() => client.reportPlaybackSuspended(any())).thenAnswer((_) async {});

    container = ProviderContainer(
      overrides: [
        localPlaybackTargetProvider.overrideWithValue(target),
        mediaServerClientProvider.overrideWith((_) => client),
        isOfflineProvider.overrideWithValue(false),
      ],
    );
  });

  tearDown(() async {
    await container.read(playbackProvider.notifier).clear();
    container.dispose();
  });

  Future<PlaybackNotifier> playing({int at = 0}) async {
    final notifier = container.read(playbackProvider.notifier);
    await notifier.play(songs[at], songs, album);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    target.calls.clear();
    clearInteractions(client);
    return notifier;
  }

  int? shown() => container.read(playbackProvider).currentMediaIndex;

  test('- two quick skips go to the player one by one', () async {
    final notifier = await playing();

    await notifier.next();
    await notifier.next();
    await settled();

    expect(target.calls, ['next', 'next']);
    expect(shown(), 2);
  });

  test('- skips spaced apart never collapse', () async {
    final notifier = await playing();

    for (var i = 0; i < 4; i++) {
      await notifier.next();
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }

    expect(target.calls, ['next', 'next', 'next', 'next']);
    expect(shown(), 4);
  });

  test('- a burst of skips lands with one jump to the last pick', () async {
    final notifier = await playing();

    for (var i = 0; i < 10; i++) {
      await notifier.next();
    }

    expect(shown(), 10);
    expect(target.calls, ['next', 'next']);
    expect(container.read(skippingProvider), isTrue);

    await settled();
    expect(container.read(skippingProvider), isFalse);

    expect(target.calls, ['next', 'next', 'skipTo 10']);
    expect(shown(), 10);
  });

  test(
    '- the burst index holds while the player still reports old songs',
    () async {
      final notifier = await playing();
      target.holdSkipTo = Completer<void>();

      for (var i = 0; i < 6; i++) {
        await notifier.next();
      }
      await settled();
      target.emit(index: 2, position: const Duration(seconds: 1));
      await Future<void>.delayed(Duration.zero);

      expect(shown(), 6);
      expect(container.read(playbackProvider).position, Duration.zero);

      target.holdSkipTo!.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(shown(), 6);
      expect(target.calls.last, 'skipTo 6');
    },
  );

  test('- songs passed over in a burst are not reported as played', () async {
    final notifier = await playing();

    for (var i = 0; i < 8; i++) {
      await notifier.next();
    }
    await settled();

    final started = verify(
      () => client.reportPlaybackStarted(captureAny()),
    ).captured.cast<PlaybackReport>().map((report) => report.itemId);
    expect(started, isNot(contains('song5')));
    expect(started.last, 'song8');
  });

  test('- a burst stops at the end of the queue', () async {
    final notifier = await playing(at: 15);

    for (var i = 0; i < 10; i++) {
      await notifier.next();
    }
    await settled();

    expect(shown(), 19);
    expect(target.calls.last, 'skipTo 19');
  });

  test('- a burst of previous presses walks back', () async {
    final notifier = await playing(at: 12);

    for (var i = 0; i < 5; i++) {
      await notifier.prev();
    }
    await settled();

    expect(target.calls, ['previous', 'previous', 'skipTo 7']);
    expect(shown(), 7);
  });

  test('- a new queue during a burst drops the pending jump', () async {
    final notifier = await playing();

    for (var i = 0; i < 5; i++) {
      await notifier.next();
    }
    await notifier.play(songs[3], songs.sublist(3, 6), album);
    await settled();

    expect(target.calls.where((call) => call.startsWith('skipTo')), isEmpty);
    expect(container.read(playbackProvider).songs.first.id, 'song3');
  });
}

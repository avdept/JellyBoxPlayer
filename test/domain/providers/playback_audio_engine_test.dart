@TestOn('mac-os')
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/audio/audio_engine.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playback_report.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/queue_cache_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' hide equals;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeTarget implements PlaybackTarget {
  final _controller = StreamController<TargetPlaybackState>.broadcast();

  final loads = <(AudioEngine, int, Duration, bool)>[];
  final stoppedOn = <AudioEngine>[];

  @override
  PlaybackTargetKind kind = PlaybackTargetKind.local;

  @override
  String get id => 'local';

  @override
  String get name => 'This device';

  @override
  StreamTargetProfile get streamProfile =>
      StreamTargetProfile.localPlayer(isAndroid: false);

  @override
  bool get supportsLocalFiles => true;

  TargetPlaybackState _state = TargetPlaybackState.idle;

  @override
  TargetPlaybackState get state => _state;

  void report(PlaybackStatus status, int index, Duration position) {
    _state = TargetPlaybackState(
      status: status,
      position: position,
      currentIndex: index,
    );
    _controller.add(_state);
  }

  @override
  Stream<TargetPlaybackState> get stateStream => _controller.stream;

  @override
  Future<void> load(
    List<TargetTrack> tracks, {
    required int initialIndex,
    required Duration initialPosition,
    required bool autoPlay,
  }) async {
    loads.add((AudioEngine.active, initialIndex, initialPosition, autoPlay));
  }

  @override
  Future<void> stop() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    stoppedOn.add(AudioEngine.active);
  }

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
  late Directory filesDir;

  const album = LibraryItem(id: 'album', name: 'Album', kind: ItemKind.album);
  final songs = [
    for (final id in ['a', 'b', 'c', 'd'])
      LibraryItem(
        id: id,
        name: 'song $id',
        kind: ItemKind.song,
        audioSources: const [
          AudioSourceInfo(
            container: 'flac',
            codec: 'flac',
            bitRate: 1000000,
            sampleRate: 44100,
          ),
        ],
      ),
  ];

  setUpAll(() async {
    AudioEngine.start(AudioEngine.system);
    final dbDir = await Directory.systemTemp.createTemp('audio_engine_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
    registerFallbackValue(songs.first);
    registerFallbackValue(StreamTargetProfile.download(isAndroid: false));
    registerFallbackValue(
      const PlaybackReport(itemId: 'fallback', playSessionId: 'fallback'),
    );
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    deviceId = 'test-device';
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));
    filesDir = await Directory.systemTemp.createTemp('audio_engine_files');

    AudioEngine.use(AudioEngine.system);
    target = _FakeTarget();
    client = _MockMediaServerClient();
    when(
      () => client.resolveStreamSource(
        any(),
        playSessionId: any(named: 'playSessionId'),
        target: any(named: 'target'),
      ),
    ).thenAnswer((invocation) async {
      final song = invocation.positionalArguments.single as LibraryItem;
      final location = Uri.parse('audio/${song.id}');
      return StreamSource(
        uri: Uri.parse('http://server/').resolveUri(location),
        location: location,
        isHls: false,
        outputContainer: 'flac',
        mimeType: 'audio/flac',
        requiresTranscode: false,
      );
    });
    when(() => client.reportPlaybackStarted(any())).thenAnswer((_) async {});
    when(() => client.reportPlaybackStopped(any())).thenAnswer((_) async {});
    when(() => client.reportPlaybackProgress(any())).thenAnswer((_) async {});

    container = ProviderContainer(
      overrides: [
        localPlaybackTargetProvider.overrideWithValue(target),
        mediaServerClientProvider.overrideWith((_) => client),
        isOfflineProvider.overrideWithValue(false),
        queueCacheDatabaseProvider.overrideWith(
          (ref) => QueueCacheDatabase(
            ref.watch(downloadDatabaseProvider),
            directory: () async => filesDir.path,
          ),
        ),
      ],
    );
    await container.read(sharedPreferencesProvider.future);
  });

  tearDown(() async {
    await container.read(playbackProvider.notifier).clear();
    container.dispose();
    if (filesDir.existsSync()) await filesDir.delete(recursive: true);
  });

  Future<void> pumpUntil(bool Function() done) async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (!done() && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  void choose(AudioEngine engine) => container
      .read(appSettingsProvider.notifier)
      .setValue(AppSetting.audioEngine, engine.name);

  Future<void> playAt(PlaybackStatus status) async {
    await container
        .read(playbackProvider.notifier)
        .play(songs.first, songs, album);
    target.report(status, 2, const Duration(seconds: 42));
    await pumpUntil(
      () =>
          container.read(playbackProvider).position ==
          const Duration(seconds: 42),
    );
    target.loads.clear();
  }

  test('- a playing song carries on in the chosen player', () async {
    await playAt(PlaybackStatus.playing);

    choose(AudioEngine.mpv);
    await pumpUntil(() => target.loads.isNotEmpty);

    expect(target.stoppedOn, [AudioEngine.system]);
    expect(target.loads, [
      (AudioEngine.mpv, 2, const Duration(seconds: 42), true),
    ]);
  });

  test('- a paused song stays paused', () async {
    await playAt(PlaybackStatus.paused);

    choose(AudioEngine.mpv);
    await pumpUntil(() => target.loads.isNotEmpty);

    expect(target.loads, [
      (AudioEngine.mpv, 2, const Duration(seconds: 42), false),
    ]);
  });

  test('- changing back and forth ends on the last choice', () async {
    await playAt(PlaybackStatus.playing);

    choose(AudioEngine.mpv);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    choose(AudioEngine.system);
    await pumpUntil(() => target.loads.length == 2);

    expect(AudioEngine.active, AudioEngine.system);
    expect(target.loads.last, (
      AudioEngine.system,
      2,
      const Duration(seconds: 42),
      true,
    ));
  });

  test('- a speaker keeps playing while the player changes', () async {
    await playAt(PlaybackStatus.playing);
    target.kind = PlaybackTargetKind.upnp;
    target.stoppedOn.clear();

    choose(AudioEngine.mpv);
    await pumpUntil(() => AudioEngine.active == AudioEngine.mpv);
    await Future<void>.delayed(const Duration(milliseconds: 150));

    expect(AudioEngine.active, AudioEngine.mpv);
    expect(target.stoppedOn, isEmpty);
    expect(target.loads, isEmpty);
    target.kind = PlaybackTargetKind.local;
  });
}

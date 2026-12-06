import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/playback/local_playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:mocktail/mocktail.dart';

class MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  late MockAudioPlayer player;
  late StreamController<int?> indexes;
  late StreamController<Duration> positions;
  late StreamController<Duration?> durations;
  late StreamController<PlayerState> playerStates;
  late StreamController<PlayerException> errors;
  late StreamController<bool> online;
  late StreamController<LoopMode> loopModes;
  late LocalPlaybackTarget target;
  late List<IndexedAudioSource> sequence;
  int? currentSlot;

  void loadInto(Invocation invocation) {
    sequence = [
      ...(invocation.positionalArguments.first as List)
          .cast<IndexedAudioSource>(),
    ];
    currentSlot = sequence.isEmpty
        ? null
        : invocation.namedArguments[#initialIndex] as int? ?? 0;
  }

  void insertInto(int index, List<IndexedAudioSource> sources) {
    sequence.insertAll(index, sources);
    final current = currentSlot;
    if (current != null && index <= current) {
      currentSlot = current + sources.length;
    }
  }

  void removeFrom(int start, int end) {
    sequence.removeRange(start, end);
    final current = currentSlot;
    if (current == null) return;
    if (sequence.isEmpty) {
      currentSlot = null;
    } else if (end <= current) {
      currentSlot = current - (end - start);
    } else if (start <= current) {
      currentSlot = start.clamp(0, sequence.length - 1);
    }
  }

  void moveIn(int from, int to) {
    sequence.insert(to, sequence.removeAt(from));
    final current = currentSlot;
    if (current == null) return;
    if (current == from) {
      currentSlot = to;
    } else if (from < current && current <= to) {
      currentSlot = current - 1;
    } else if (to <= current && current < from) {
      currentSlot = current + 1;
    }
  }

  setUpAll(() {
    registerFallbackValue(<AudioSource>[]);
    registerFallbackValue(AudioSource.uri(Uri.parse('http://jelly.local')));
    registerFallbackValue(Duration.zero);
    registerFallbackValue(DefaultShuffleOrder());
  });

  void reportPlayer({
    required bool playing,
    required ProcessingState processingState,
    int? index = 0,
    Duration position = Duration.zero,
    Duration? duration,
    Duration bufferedPosition = Duration.zero,
  }) {
    final playerState = PlayerState(playing, processingState);
    when(() => player.playerState).thenReturn(playerState);
    when(() => player.playing).thenReturn(playing);
    currentSlot = index;
    when(() => player.position).thenReturn(position);
    when(() => player.duration).thenReturn(duration);
    when(() => player.bufferedPosition).thenReturn(bufferedPosition);
    playerStates.add(playerState);
  }

  setUp(() {
    player = MockAudioPlayer();
    indexes = StreamController<int?>.broadcast();
    positions = StreamController<Duration>.broadcast();
    durations = StreamController<Duration?>.broadcast();
    playerStates = StreamController<PlayerState>.broadcast();
    errors = StreamController<PlayerException>.broadcast();
    online = StreamController<bool>.broadcast();
    loopModes = StreamController<LoopMode>.broadcast();
    when(() => player.loopModeStream).thenAnswer((_) => loopModes.stream);

    when(() => player.bufferedPosition).thenReturn(Duration.zero);
    when(() => player.errorStream).thenAnswer((_) => errors.stream);
    sequence = [];
    currentSlot = null;
    when(() => player.sequence).thenAnswer((_) => sequence);
    when(() => player.currentIndex).thenAnswer((_) => currentSlot);
    when(() => player.loopMode).thenReturn(LoopMode.off);
    when(player.pause).thenAnswer((_) async {});
    when(() => player.currentIndexStream).thenAnswer((_) => indexes.stream);
    when(() => player.positionStream).thenAnswer((_) => positions.stream);
    when(() => player.durationStream).thenAnswer((_) => durations.stream);
    when(() => player.playerStateStream).thenAnswer((_) => playerStates.stream);
    when(
      () => player.setAudioSources(
        any(),
        initialIndex: any(named: 'initialIndex'),
        initialPosition: any(named: 'initialPosition'),
        preload: any(named: 'preload'),
        shuffleOrder: any(named: 'shuffleOrder'),
      ),
    ).thenAnswer((invocation) async {
      loadInto(invocation);
      return null;
    });
    when(player.play).thenAnswer((_) async {});
    when(player.stop).thenAnswer((_) async {});
    when(
      () => player.seek(any(), index: any(named: 'index')),
    ).thenAnswer((invocation) async {
      final index = invocation.namedArguments[#index] as int?;
      if (index != null) currentSlot = index;
    });
    when(() => player.insertAudioSource(any(), any())).thenAnswer((
      invocation,
    ) async {
      insertInto(invocation.positionalArguments[0] as int, [
        invocation.positionalArguments[1] as IndexedAudioSource,
      ]);
    });
    when(() => player.insertAudioSources(any(), any())).thenAnswer((
      invocation,
    ) async {
      insertInto(
        invocation.positionalArguments[0] as int,
        (invocation.positionalArguments[1] as List).cast<IndexedAudioSource>(),
      );
    });
    when(() => player.addAudioSources(any())).thenAnswer((invocation) async {
      insertInto(
        sequence.length,
        (invocation.positionalArguments[0] as List).cast<IndexedAudioSource>(),
      );
    });
    when(() => player.removeAudioSourceAt(any())).thenAnswer((
      invocation,
    ) async {
      final index = invocation.positionalArguments[0] as int;
      removeFrom(index, index + 1);
    });
    when(() => player.removeAudioSourceRange(any(), any())).thenAnswer((
      invocation,
    ) async {
      removeFrom(
        invocation.positionalArguments[0] as int,
        invocation.positionalArguments[1] as int,
      );
    });
    when(() => player.moveAudioSource(any(), any())).thenAnswer((
      invocation,
    ) async {
      moveIn(
        invocation.positionalArguments[0] as int,
        invocation.positionalArguments[1] as int,
      );
    });
    when(() => player.setVolume(any())).thenAnswer((_) async {});
    reportPlayer(playing: false, processingState: ProcessingState.idle);

    target = LocalPlaybackTarget(player, cubicVolume: false);
  });

  tearDown(() async {
    await target.dispose();
    await indexes.close();
    await positions.close();
    await durations.close();
    await playerStates.close();
    await errors.close();
    await online.close();
    await loopModes.close();
  });

  TargetTrack trackWith({bool isHls = false}) => TargetTrack(
    itemId: 'song-1',
    uri: Uri.parse('http://jelly.local:8096/Audio/song-1/universal'),
    mimeType: 'audio/flac',
    isHls: isHls,
    title: 'Roads',
    duration: const Duration(minutes: 5),
    artist: 'Portishead',
    album: 'Dummy',
    extras: const {'codec': 'flac'},
  );

  group('identity', () {
    test('- streams for a local player and can play downloaded files', () {
      expect(target.id, 'local');
      expect(target.kind, PlaybackTargetKind.local);
      expect(target.supportsLocalFiles, isTrue);
      expect(target.streamProfile.supportsHls, isTrue);
    });
  });

  group('idle stop', () {
    const after = Duration(milliseconds: 30);
    const longer = Duration(milliseconds: 80);

    late LocalPlaybackTarget idle;

    setUp(() => idle = LocalPlaybackTarget(player, idleStopAfter: after));
    tearDown(() => idle.dispose());

    test('- stops the player after staying paused', () async {
      reportPlayer(playing: false, processingState: ProcessingState.ready);
      await Future<void>.delayed(longer);

      verify(player.stop).called(1);
    });

    test('- keeps a player that resumed before the timeout', () async {
      reportPlayer(playing: false, processingState: ProcessingState.ready);
      reportPlayer(playing: true, processingState: ProcessingState.ready);
      await Future<void>.delayed(longer);

      verifyNever(player.stop);
    });

    test(
      '- ignores a player with nothing loaded or a finished queue',
      () async {
        reportPlayer(playing: false, processingState: ProcessingState.idle);
        reportPlayer(
          playing: false,
          processingState: ProcessingState.completed,
        );
        await Future<void>.delayed(longer);

        verifyNever(player.stop);
      },
    );
  });

  test(
    '- a target without an idle timeout never stops a paused player',
    () async {
      reportPlayer(playing: false, processingState: ProcessingState.ready);
      await Future<void>.delayed(const Duration(milliseconds: 80));

      verifyNever(player.stop);
    },
  );

  group('state mapping', () {
    test('- reports playing whatever the processing state says', () async {
      final states = target.stateStream.take(1).toList();
      reportPlayer(
        playing: true,
        processingState: ProcessingState.buffering,
        position: const Duration(seconds: 3),
        duration: const Duration(minutes: 4),
      );

      final state = (await states).single;
      expect(state.status, PlaybackStatus.playing);
      expect(state.position, const Duration(seconds: 3));
      expect(state.duration, const Duration(minutes: 4));
      expect(state.completed, isFalse);
    });

    test('- maps a player that is still activating to buffering', () async {
      final states = target.stateStream.take(1).toList();
      reportPlayer(playing: true, processingState: ProcessingState.idle);

      expect((await states).single.status, PlaybackStatus.buffering);
    });

    test('- maps a ready but idle player to paused', () async {
      final states = target.stateStream.take(1).toList();
      reportPlayer(playing: false, processingState: ProcessingState.ready);

      expect((await states).single.status, PlaybackStatus.paused);
    });

    test('- maps loading and buffering to buffering', () async {
      final states = target.stateStream.take(2).toList();
      reportPlayer(playing: false, processingState: ProcessingState.loading);
      reportPlayer(playing: false, processingState: ProcessingState.buffering);

      expect(
        (await states).map((state) => state.status),
        everyElement(PlaybackStatus.buffering),
      );
    });

    test('- flags a completed queue', () async {
      final states = target.stateStream.take(1).toList();
      reportPlayer(
        playing: false,
        processingState: ProcessingState.completed,
        index: null,
      );

      final state = (await states).single;
      expect(state.completed, isTrue);
      expect(state.status, PlaybackStatus.stopped);
      expect(state.currentIndex, isNull);
    });

    test('- emits on a bare position tick as well', () async {
      final states = target.stateStream.take(1).toList();
      when(() => player.position).thenReturn(const Duration(seconds: 9));
      positions.add(const Duration(seconds: 9));

      expect((await states).single.position, const Duration(seconds: 9));
    });

    test('- keeps the last emitted state readable synchronously', () async {
      reportPlayer(playing: true, processingState: ProcessingState.ready);
      await Future<void>.delayed(Duration.zero);

      expect(target.state.status, PlaybackStatus.playing);
    });
  });

  group('update rate', () {
    late List<TargetPlaybackState> states;
    late StreamSubscription<TargetPlaybackState> subscription;

    setUp(() {
      states = [];
      subscription = target.stateStream.listen(states.add);
    });
    tearDown(() => subscription.cancel());

    void tick(Duration position) {
      when(() => player.position).thenReturn(position);
      positions.add(position);
    }

    test('- coalesces position ticks while playing', () async {
      reportPlayer(playing: true, processingState: ProcessingState.ready);
      for (var ms = 20; ms <= 100; ms += 20) {
        tick(Duration(milliseconds: ms));
      }
      await Future<void>.delayed(Duration.zero);

      expect(states, hasLength(1));

      await Future<void>.delayed(LocalPlaybackTarget.positionInterval);
      tick(const Duration(milliseconds: 300));
      await Future<void>.delayed(Duration.zero);

      expect(states, hasLength(2));
      expect(states.last.position, const Duration(milliseconds: 300));
    });

    test('- passes every position while paused, such as a seek', () async {
      reportPlayer(playing: false, processingState: ProcessingState.ready);
      tick(const Duration(seconds: 30));
      tick(const Duration(seconds: 60));
      await Future<void>.delayed(Duration.zero);

      expect(states, hasLength(3));
      expect(states.last.position, const Duration(seconds: 60));
    });

    test('- ignores a repeated current index', () async {
      indexes
        ..add(0)
        ..add(0)
        ..add(0)
        ..add(1);
      await Future<void>.delayed(Duration.zero);

      expect(states, hasLength(2));
    });
  });

  group('load', () {
    test('- builds a progressive source with precise darwin timing', () async {
      await target.load(
        [trackWith()],
        initialIndex: 0,
        initialPosition: const Duration(seconds: 12),
        autoPlay: true,
      );

      final sources =
          verify(
                () => player.setAudioSources(
                  captureAny(),
                  initialIndex: 0,
                  initialPosition: const Duration(seconds: 12),
                  preload: true,
                  shuffleOrder: any(named: 'shuffleOrder'),
                ),
              ).captured.single
              as List<AudioSource>;

      expect(sources.single, isA<ProgressiveAudioSource>());
      verify(player.play).called(1);
    });

    test('- builds an HLS source for an HLS stream', () async {
      await target.load(
        [trackWith(isHls: true)],
        initialIndex: 0,
        initialPosition: Duration.zero,
        autoPlay: false,
      );

      final sources =
          verify(
                () => player.setAudioSources(
                  captureAny(),
                  initialIndex: any(named: 'initialIndex'),
                  initialPosition: any(named: 'initialPosition'),
                  preload: any(named: 'preload'),
                  shuffleOrder: any(named: 'shuffleOrder'),
                ),
              ).captured.single
              as List<AudioSource>;

      expect(sources.single, isA<HlsAudioSource>());
      verifyNever(player.play);
    });

    group('when the stream cannot be loaded', () {
      const soon = Duration(milliseconds: 10);
      const later = Duration(milliseconds: 60);
      late int attempts;
      late int failures;

      setUp(() async {
        await target.dispose();
        attempts = 0;
        failures = 1;
        when(
          () => player.setAudioSources(
            any(),
            initialIndex: any(named: 'initialIndex'),
            initialPosition: any(named: 'initialPosition'),
            preload: any(named: 'preload'),
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).thenAnswer((invocation) async {
          loadInto(invocation);
          attempts++;
          if (attempts <= failures) throw Exception('no network');
          return null;
        });
      });

      LocalPlaybackTarget targetThatRetries({
        bool isOnline = true,
        Duration offlineRetryEvery = const Duration(seconds: 30),
        int skipAfter = 10,
        Duration retryDelay = soon,
        Duration loadTimeout = LocalPlaybackTarget.defaultLoadTimeout,
        Duration stopTimeout = LocalPlaybackTarget.defaultStopTimeout,
      }) {
        final retrying = LocalPlaybackTarget(
          player,
          isOnline: () => isOnline,
          onlineChanges: () => online.stream,
          retryDelays: [retryDelay],
          offlineRetryEvery: offlineRetryEvery,
          skipAfter: skipAfter,
          loadTimeout: loadTimeout,
          stopTimeout: stopTimeout,
        );
        addTearDown(retrying.dispose);
        return retrying;
      }

      test('- keeps retrying a queue that was meant to play', () async {
        failures = 3;
        final retrying = targetThatRetries();

        await retrying.load(
          [trackWith()],
          initialIndex: 0,
          initialPosition: const Duration(seconds: 12),
          autoPlay: true,
        );

        expect(retrying.state.status, PlaybackStatus.buffering);
        expect(retrying.state.position, const Duration(seconds: 12));
        verifyNever(player.play);

        await Future<void>.delayed(later);

        expect(attempts, 4);
        expect(retrying.retryPending, isFalse);
        verify(player.play).called(1);
        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 0,
            initialPosition: const Duration(seconds: 12),
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(4);
      });

      test('- waits for the connection instead of polling offline', () async {
        final retrying = targetThatRetries(isOnline: false);

        await retrying.load(
          [trackWith()],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        await Future<void>.delayed(later);

        expect(attempts, 1);

        online.add(true);
        await Future<void>.delayed(soon);

        expect(attempts, 2);
        verify(player.play).called(1);
      });

      test('- leaves a paused queue to reload on play', () async {
        final retrying = targetThatRetries();

        await retrying.load(
          [trackWith(), trackWith(), trackWith()],
          initialIndex: 2,
          initialPosition: const Duration(seconds: 40),
          autoPlay: false,
        );
        await Future<void>.delayed(later);

        expect(attempts, 1);
        expect(retrying.state.status, PlaybackStatus.paused);
        expect(retrying.state.currentIndex, 2);
        verifyNever(player.play);

        await retrying.play();

        expect(attempts, 2);
        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 2,
            initialPosition: const Duration(seconds: 40),
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(2);
        verify(player.play).called(1);
      });

      test('- a play that bypassed the target still gets retried', () async {
        failures = 2;
        final retrying = targetThatRetries();
        await retrying.load(
          [trackWith(), trackWith()],
          initialIndex: 1,
          initialPosition: const Duration(seconds: 5),
          autoPlay: false,
        );
        expect(retrying.state.status, PlaybackStatus.paused);

        reportPlayer(playing: true, processingState: ProcessingState.idle);
        errors.add(PlayerException(1, 'Source error', 1));
        await Future<void>.delayed(Duration.zero);

        expect(retrying.state.status, PlaybackStatus.buffering);

        await Future<void>.delayed(later);

        expect(attempts, 3);
        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 1,
            initialPosition: const Duration(seconds: 5),
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(3);
        verify(player.play).called(1);
      });

      test('- skips a track that keeps failing while online', () async {
        when(
          () => player.setAudioSources(
            any(),
            initialIndex: any(named: 'initialIndex'),
            initialPosition: any(named: 'initialPosition'),
            preload: any(named: 'preload'),
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).thenAnswer((invocation) async {
          attempts++;
          if (invocation.namedArguments[#initialIndex] == 0) {
            throw Exception('gone from the server');
          }
          return null;
        });
        final retrying = targetThatRetries(skipAfter: 2);

        await retrying.load(
          [trackWith(), trackWith()],
          initialIndex: 0,
          initialPosition: const Duration(seconds: 12),
          autoPlay: true,
        );
        await Future<void>.delayed(later);

        expect(retrying.state.status, isNot(PlaybackStatus.error));
        expect(retrying.retryPending, isFalse);
        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 1,
            initialPosition: Duration.zero,
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(1);
        verify(player.play).called(1);
      });

      test('- play presses do not restart the skip count', () async {
        failures = 10;
        final retrying = targetThatRetries(
          retryDelay: const Duration(seconds: 5),
          skipAfter: 2,
        );

        await retrying.load(
          [trackWith(), trackWith()],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        expect(attempts, 1);

        await retrying.play();
        expect(attempts, 2);
        await retrying.play();
        await Future<void>.delayed(soon);

        expect(retrying.state.currentIndex, 1);
        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 1,
            initialPosition: Duration.zero,
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(1);
      });

      test('- reports which track failed to load', () async {
        failures = 100;
        final retrying = targetThatRetries(
          retryDelay: const Duration(seconds: 5),
        );
        final reported = <TrackLoadFailure>[];
        retrying.loadFailures.listen(reported.add);

        await retrying.load(
          [trackWith(isHls: true)],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        await Future<void>.delayed(soon);

        expect(reported, hasLength(1));
        expect(reported.single.itemId, 'song-1');
        expect(reported.single.index, 0);
      });

      group('through the loopback proxy', () {
        late List<List<Uri>> loads;
        late List<IndexedAudioSource> sequence;

        TargetTrack trackAt(String id, String uri) => TargetTrack(
          itemId: id,
          uri: Uri.parse(uri),
          mimeType: 'audio/flac',
          isHls: false,
          title: id,
          duration: const Duration(minutes: 4),
        );

        final queue = [
          trackAt('a', 'http://127.0.0.1:52915/secret/stream?l=YQ'),
          trackAt('b', 'http://127.0.0.1:52915/secret/stream?l=Yg'),
          trackAt('c', 'https://music.example.com/rest/stream?id=c'),
        ];

        setUp(() {
          loads = [];
          sequence = [];
          when(() => player.sequence).thenAnswer((_) => sequence);
          when(() => player.effectiveIndices).thenAnswer(
            (_) => [for (var i = 0; i < sequence.length; i++) i],
          );
          when(
            () => player.setAudioSources(
              any(),
              initialIndex: any(named: 'initialIndex'),
              initialPosition: any(named: 'initialPosition'),
              preload: any(named: 'preload'),
              shuffleOrder: any(named: 'shuffleOrder'),
            ),
          ).thenAnswer((invocation) async {
            final sources = (invocation.positionalArguments.first as List)
                .cast<IndexedAudioSource>();
            sequence = sources;
            loads.add([
              for (final source in sources) (source as UriAudioSource).uri,
            ]);
            attempts++;
            if (attempts <= failures) {
              throw PlayerException(
                -1004,
                'Could not connect to the server.',
                0,
              );
            }
            return null;
          });
        });

        test('- retries a refused queue under urls iOS has not seen', () async {
          final retrying = targetThatRetries();

          await retrying.load(
            queue,
            initialIndex: 0,
            initialPosition: Duration.zero,
            autoPlay: true,
          );
          await Future<void>.delayed(later);

          expect(loads, hasLength(2));
          final [first, retry] = loads;
          expect(first, [for (final track in queue) track.uri]);
          expect(retry[0], isNot(first[0]));
          expect(retry[1], isNot(first[1]));
          expect(retry[0].queryParameters['l'], 'YQ');
          expect(retry[0].queryParameters['r'], isNotNull);
          expect(retry[2], first[2]);
          expect(retrying.retryPending, isFalse);
        });

        test('- each failed round gets its own urls', () async {
          failures = 2;
          final retrying = targetThatRetries();

          await retrying.load(
            queue,
            initialIndex: 0,
            initialPosition: Duration.zero,
            autoPlay: true,
          );
          await Future<void>.delayed(later);

          expect(loads, hasLength(3));
          expect({for (final load in loads) load[0]}, hasLength(3));
        });

        test(
          '- a later load of the same songs avoids the refused urls',
          () async {
            final retrying = targetThatRetries();
            await retrying.load(
              queue,
              initialIndex: 0,
              initialPosition: Duration.zero,
              autoPlay: true,
            );
            await Future<void>.delayed(later);

            await retrying.load(
              queue,
              initialIndex: 1,
              initialPosition: Duration.zero,
              autoPlay: true,
            );

            expect(loads.last[1], isNot(queue[1].uri));
            expect(loads.last[2], queue[2].uri);
          },
        );

        test('- keeps the urls of a queue that loads first time', () async {
          failures = 0;
          final retrying = targetThatRetries();

          await retrying.load(
            queue,
            initialIndex: 0,
            initialPosition: Duration.zero,
            autoPlay: true,
          );

          expect(loads.single, [for (final track in queue) track.uri]);
        });

        test('- reports the player error code', () async {
          failures = 100;
          final retrying = targetThatRetries(
            retryDelay: const Duration(seconds: 5),
          );
          final reported = <TrackLoadFailure>[];
          retrying.loadFailures.listen(reported.add);

          await retrying.load(
            queue,
            initialIndex: 0,
            initialPosition: Duration.zero,
            autoPlay: true,
          );
          await Future<void>.delayed(soon);

          expect(reported.single.code, -1004);
        });
      });

      test('- never skips while offline', () async {
        failures = 100;
        final retrying = targetThatRetries(
          isOnline: false,
          offlineRetryEvery: soon,
          skipAfter: 2,
        );

        await retrying.load(
          [trackWith(), trackWith()],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        await Future<void>.delayed(later);

        expect(attempts, greaterThan(3));
        expect(retrying.state.currentIndex, 0);
        expect(retrying.state.status, PlaybackStatus.buffering);
        verifyNever(
          () => player.setAudioSources(
            any(),
            initialIndex: 1,
            initialPosition: any(named: 'initialPosition'),
            preload: any(named: 'preload'),
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        );
      });

      test('- gives up with an error when no track is left', () async {
        failures = 100;
        final retrying = targetThatRetries(skipAfter: 1);

        await retrying.load(
          [trackWith(), trackWith()],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        await Future<void>.delayed(later);

        expect(retrying.state.status, PlaybackStatus.error);
        expect(retrying.retryPending, isFalse);
        final before = attempts;
        await Future<void>.delayed(later);
        expect(attempts, before);
        verifyNever(player.play);
      });

      test('- follows the pending track when the queue shifts', () async {
        failures = 1;
        final retrying = targetThatRetries(
          retryDelay: const Duration(seconds: 5),
        );

        await retrying.load(
          [trackWith(), trackWith()],
          initialIndex: 1,
          initialPosition: const Duration(seconds: 20),
          autoPlay: true,
        );
        expect(retrying.state.currentIndex, 1);

        await retrying.insert(0, trackWith());
        expect(retrying.state.currentIndex, 2);
        verifyNever(() => player.insertAudioSources(any(), any()));
        await retrying.play();

        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 2,
            initialPosition: const Duration(seconds: 20),
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(1);
        expect(retrying.retryPending, isFalse);
      });

      test('- asks for a connection check when a load is deferred', () async {
        var checks = 0;
        final retrying = LocalPlaybackTarget(
          player,
          recheckConnection: () async => checks++,
          retryDelays: const [Duration(seconds: 5)],
        );
        addTearDown(retrying.dispose);

        await retrying.load(
          [trackWith()],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );

        expect(checks, 1);
        expect(retrying.holdsCurrentTrack, isFalse);
      });

      test('- a replaced pending track is retried at once', () async {
        final fresh = TargetTrack(
          itemId: 'song-1',
          uri: Uri.parse('http://tunnel/a'),
          mimeType: 'audio/aac',
          isHls: false,
          title: 'Roads',
          duration: const Duration(minutes: 5),
        );
        failures = 1;
        final retrying = targetThatRetries(
          retryDelay: const Duration(seconds: 5),
          skipAfter: 1,
        );

        await retrying.load(
          [trackWith()],
          initialIndex: 0,
          initialPosition: const Duration(seconds: 42),
          autoPlay: true,
        );
        expect(attempts, 1);

        await retrying.replace(0, fresh);
        await Future<void>.delayed(soon);

        expect(attempts, 2);
        expect(retrying.retryPending, isFalse);
        final sources =
            verify(
                  () => player.setAudioSources(
                    captureAny(),
                    initialIndex: 0,
                    initialPosition: const Duration(seconds: 42),
                    preload: true,
                    shuffleOrder: any(named: 'shuffleOrder'),
                  ),
                ).captured.last
                as List<AudioSource>;
        expect((sources.single as UriAudioSource).uri, fresh.uri);
        verify(player.play).called(1);
      });

      test('- pausing calls the retries off', () async {
        failures = 10;
        final retrying = targetThatRetries(
          retryDelay: const Duration(seconds: 5),
        );

        await retrying.load(
          [trackWith()],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        await retrying.pause();
        await Future<void>.delayed(later);

        expect(attempts, 1);
        expect(retrying.state.status, PlaybackStatus.paused);
      });

      test('- stops a load that never answers and retries it', () async {
        final stuck = Completer<Duration?>();
        var calls = 0;
        when(
          () => player.setAudioSources(
            any(),
            initialIndex: any(named: 'initialIndex'),
            initialPosition: any(named: 'initialPosition'),
            preload: any(named: 'preload'),
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).thenAnswer((_) {
          calls++;
          return calls == 1 ? stuck.future : Future.value();
        });
        final retrying = targetThatRetries(loadTimeout: soon);

        await retrying.load(
          [trackWith()],
          initialIndex: 0,
          initialPosition: const Duration(seconds: 7),
          autoPlay: true,
        );

        expect(retrying.state.status, PlaybackStatus.buffering);
        expect(retrying.retryPending, isTrue);
        verify(player.stop).called(1);
        verifyNever(player.play);

        await Future<void>.delayed(later);

        expect(calls, 2);
        expect(retrying.retryPending, isFalse);
        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 0,
            initialPosition: const Duration(seconds: 7),
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(2);
        verify(player.play).called(1);
      });

      test(
        '- a play that bypassed the target during a stuck load is kept',
        () async {
          final stuck = Completer<Duration?>();
          var calls = 0;
          when(
            () => player.setAudioSources(
              any(),
              initialIndex: any(named: 'initialIndex'),
              initialPosition: any(named: 'initialPosition'),
              preload: any(named: 'preload'),
              shuffleOrder: any(named: 'shuffleOrder'),
            ),
          ).thenAnswer((_) {
            calls++;
            return calls == 1 ? stuck.future : Future.value();
          });
          final retrying = targetThatRetries(loadTimeout: soon);
          reportPlayer(playing: true, processingState: ProcessingState.loading);

          await retrying.load(
            [trackWith()],
            initialIndex: 0,
            initialPosition: const Duration(seconds: 7),
            autoPlay: false,
          );

          expect(retrying.state.status, PlaybackStatus.buffering);
          expect(retrying.retryPending, isTrue);
          verify(player.stop).called(1);
          verifyNever(player.play);

          await Future<void>.delayed(later);

          expect(calls, 2);
          expect(retrying.retryPending, isFalse);
          verify(player.play).called(1);
        },
      );

      test('- a player that will not stop does not block the retry', () async {
        when(player.stop).thenAnswer((_) => Completer<void>().future);
        final retrying = targetThatRetries(stopTimeout: soon);

        await retrying.load(
          [trackWith()],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );

        expect(retrying.retryPending, isTrue);

        await Future<void>.delayed(later);

        expect(attempts, 2);
        expect(retrying.retryPending, isFalse);
        verify(player.play).called(1);
      });

      test('- next while a load is pending moves the retry along', () async {
        failures = 10;
        final retrying = targetThatRetries(
          retryDelay: const Duration(seconds: 5),
        );
        await retrying.load(
          [trackWith(), trackWith()],
          initialIndex: 0,
          initialPosition: const Duration(seconds: 30),
          autoPlay: true,
        );
        expect(attempts, 1);

        await retrying.seekToNext();
        expect(retrying.state.currentIndex, 1);
        expect(retrying.state.position, Duration.zero);
        expect(retrying.state.status, PlaybackStatus.buffering);
        await Future<void>.delayed(soon);

        expect(attempts, 2);
        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 1,
            initialPosition: Duration.zero,
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(1);
        verifyNever(() => player.seek(any(), index: any(named: 'index')));
      });

      test('- previous while pending restarts or steps back', () async {
        failures = 10;
        final retrying = targetThatRetries(
          retryDelay: const Duration(seconds: 5),
        );
        await retrying.load(
          [trackWith(), trackWith()],
          initialIndex: 1,
          initialPosition: const Duration(seconds: 40),
          autoPlay: true,
        );

        await retrying.seekToPrevious();
        expect(retrying.state.currentIndex, 1);
        expect(retrying.state.position, Duration.zero);

        await retrying.seekToPrevious();
        expect(retrying.state.currentIndex, 0);
        await Future<void>.delayed(soon);

        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: 0,
            initialPosition: Duration.zero,
            preload: true,
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(1);
      });

      test(
        '- a queue tap while paused and pending sets up the next play',
        () async {
          final retrying = targetThatRetries(
            retryDelay: const Duration(seconds: 5),
          );
          await retrying.load(
            [trackWith(), trackWith()],
            initialIndex: 0,
            initialPosition: Duration.zero,
            autoPlay: false,
          );
          expect(attempts, 1);

          await retrying.skipTo(1);
          await Future<void>.delayed(soon);
          expect(attempts, 1);
          expect(retrying.state.currentIndex, 1);
          expect(retrying.state.status, PlaybackStatus.paused);

          await retrying.play();

          expect(attempts, 2);
          verify(
            () => player.setAudioSources(
              any(),
              initialIndex: 1,
              initialPosition: Duration.zero,
              preload: true,
              shuffleOrder: any(named: 'shuffleOrder'),
            ),
          ).called(1);
          verify(player.play).called(1);
        },
      );

      test(
        '- a load that overtakes a stuck one gets its own shuffle order',
        () async {
          final stuck = Completer<Duration?>();
          final orders = <ShuffleOrder>[];
          when(
            () => player.setAudioSources(
              any(),
              initialIndex: any(named: 'initialIndex'),
              initialPosition: any(named: 'initialPosition'),
              preload: any(named: 'preload'),
              shuffleOrder: any(named: 'shuffleOrder'),
            ),
          ).thenAnswer((invocation) {
            final sources =
                invocation.positionalArguments.first as List<AudioSource>;
            final order =
                invocation.namedArguments[#shuffleOrder] as ShuffleOrder
                  ..clear()
                  ..insert(0, sources.length);
            orders.add(order);
            return orders.length == 1 ? stuck.future : Future.value();
          });
          final retrying = targetThatRetries(loadTimeout: later);

          final restore = retrying.load(
            [trackWith()],
            initialIndex: 0,
            initialPosition: Duration.zero,
            autoPlay: false,
          );
          await retrying.load(
            List.filled(12, trackWith()),
            initialIndex: 0,
            initialPosition: Duration.zero,
            autoPlay: true,
          );
          stuck.complete();
          await restore;

          expect(orders, hasLength(2));
          expect(identical(orders[0], orders[1]), isFalse);
          expect(orders[0].indices, [0]);
          expect(
            orders[1].indices,
            unorderedEquals(List.generate(12, (i) => i)),
          );
        },
      );

      test('- a stale load cannot undo a newer one', () async {
        final stuck = Completer<Duration?>();
        var calls = 0;
        when(
          () => player.setAudioSources(
            any(),
            initialIndex: any(named: 'initialIndex'),
            initialPosition: any(named: 'initialPosition'),
            preload: any(named: 'preload'),
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).thenAnswer((_) {
          calls++;
          return calls == 1 ? stuck.future : Future.value();
        });
        final retrying = targetThatRetries(loadTimeout: later);

        final first = retrying.load(
          [trackWith()],
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        await retrying.load(
          [trackWith()],
          initialIndex: 1,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        await first;
        await Future<void>.delayed(later + soon);

        expect(calls, 2);
        expect(retrying.retryPending, isFalse);
        verifyNever(player.stop);
        verify(player.play).called(1);
      });

      group('a stream that fails at the same spot after every reload', () {
        late List<int> loadedAt;
        late bool decodeFails;

        setUp(() {
          loadedAt = [];
          decodeFails = true;
          when(
            () => player.setAudioSources(
              any(),
              initialIndex: any(named: 'initialIndex'),
              initialPosition: any(named: 'initialPosition'),
              preload: any(named: 'preload'),
              shuffleOrder: any(named: 'shuffleOrder'),
            ),
          ).thenAnswer((invocation) async {
            loadInto(invocation);
            final index = invocation.namedArguments[#initialIndex] as int;
            loadedAt.add(index);
            reportPlayer(
              playing: true,
              processingState: ProcessingState.ready,
              index: index,
              position: invocation.namedArguments[#initialPosition] as Duration,
            );
            if (index == 0 && decodeFails) {
              unawaited(
                Future<void>.delayed(const Duration(milliseconds: 5), () {
                  if (!errors.isClosed) {
                    errors.add(PlayerException(0, 'Error decoding audio.', 0));
                  }
                }),
              );
            }
            return null;
          });
        });

        test('- backs off and skips the track instead of looping', () async {
          final retrying = targetThatRetries(skipAfter: 3);

          await retrying.load(
            [trackWith(), trackWith()],
            initialIndex: 0,
            initialPosition: const Duration(seconds: 212),
            autoPlay: true,
          );
          await Future<void>.delayed(const Duration(milliseconds: 300));

          expect(loadedAt.where((index) => index == 0), hasLength(5));
          expect(loadedAt.last, 1);
        });

        test('- starts counting again once playback gets past it', () async {
          final retrying = targetThatRetries(
            retryDelay: const Duration(seconds: 5),
          );

          await retrying.load(
            [trackWith(), trackWith()],
            initialIndex: 0,
            initialPosition: const Duration(seconds: 212),
            autoPlay: true,
          );
          decodeFails = false;
          await Future<void>.delayed(const Duration(milliseconds: 30));
          expect(loadedAt, hasLength(2));

          when(() => player.position).thenReturn(const Duration(seconds: 230));
          positions.add(const Duration(seconds: 230));
          errors.add(PlayerException(0, 'Error decoding audio.', 0));
          await Future<void>.delayed(const Duration(milliseconds: 30));

          expect(loadedAt, hasLength(3));
        });

        test('- an error before playback gets past it waits', () async {
          final retrying = targetThatRetries(
            retryDelay: const Duration(seconds: 5),
          );

          await retrying.load(
            [trackWith(), trackWith()],
            initialIndex: 0,
            initialPosition: const Duration(seconds: 212),
            autoPlay: true,
          );
          decodeFails = false;
          await Future<void>.delayed(const Duration(milliseconds: 30));

          errors.add(PlayerException(0, 'Error decoding audio.', 0));
          await Future<void>.delayed(const Duration(milliseconds: 30));

          expect(loadedAt, hasLength(2));
          expect(retrying.retryPending, isTrue);
        });
      });

      test(
        '- a stream that drops while playing resumes where it was',
        () async {
          failures = 0;
          final retrying = targetThatRetries();
          await retrying.load(
            [trackWith(), trackWith()],
            initialIndex: 1,
            initialPosition: Duration.zero,
            autoPlay: true,
          );
          clearInteractions(player);
          reportPlayer(
            playing: true,
            processingState: ProcessingState.ready,
            index: 1,
            position: const Duration(seconds: 30),
          );
          await Future<void>.delayed(Duration.zero);

          errors.add(PlayerException(1, 'Source error', 1));
          await Future<void>.delayed(Duration.zero);

          expect(retrying.state.status, PlaybackStatus.buffering);
          verify(player.stop).called(1);

          await Future<void>.delayed(later);

          verify(
            () => player.setAudioSources(
              any(),
              initialIndex: 1,
              initialPosition: const Duration(seconds: 30),
              preload: true,
              shuffleOrder: any(named: 'shuffleOrder'),
            ),
          ).called(1);
          verify(player.play).called(1);
        },
      );
    });
  });

  group('play', () {
    test('- clears a playing flag that has nothing loaded behind it', () async {
      reportPlayer(playing: true, processingState: ProcessingState.idle);

      await target.play();

      verifyInOrder([player.pause, player.play]);
    });

    test('- leaves a player that is really playing alone', () async {
      reportPlayer(playing: true, processingState: ProcessingState.ready);

      await target.play();

      verifyNever(player.pause);
      verify(player.play).called(1);
    });

    test('- waits for the proxy check before playing', () async {
      final check = Completer<void>();
      final checked = LocalPlaybackTarget(
        player,
        beforePlay: () => check.future,
        cubicVolume: false,
      );
      addTearDown(checked.dispose);
      reportPlayer(playing: false, processingState: ProcessingState.ready);

      final playing = checked.play();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verifyNever(player.play);

      check.complete();
      await playing;
      verify(player.play).called(1);
    });

    test('- plays anyway when the proxy check hangs', () async {
      final checked = LocalPlaybackTarget(
        player,
        beforePlay: () => Completer<void>().future,
        cubicVolume: false,
      );
      addTearDown(checked.dispose);
      reportPlayer(playing: false, processingState: ProcessingState.ready);

      await checked.play();

      verify(player.play).called(1);
    });

    test('- a pause during the proxy check wins', () async {
      final check = Completer<void>();
      final checked = LocalPlaybackTarget(
        player,
        beforePlay: () => check.future,
        cubicVolume: false,
      );
      addTearDown(checked.dispose);
      reportPlayer(playing: false, processingState: ProcessingState.ready);

      final playing = checked.play();
      await checked.pause();
      check.complete();
      await playing;

      verifyNever(player.play);
    });

    test('- a refused audio session leaves the player paused', () async {
      reportPlayer(playing: false, processingState: ProcessingState.ready);
      when(player.play).thenAnswer(
        (_) async => throw PlatformException(code: 'Session activation failed'),
      );

      await target.play();

      verifyInOrder([player.play, player.pause]);
    });
  });

  group('queue edits', () {
    TargetTrack trackNamed(String id) => TargetTrack(
      itemId: id,
      uri: Uri.parse('http://jelly.local:8096/Audio/$id/universal'),
      mimeType: 'audio/flac',
      isHls: false,
      title: id,
      duration: const Duration(minutes: 3),
    );

    List<String> ids() => [
      for (final source in sequence)
        ((source as UriAudioSource).tag as MediaItem).id,
    ];

    Future<void> loadQueue(List<String> queue, {int at = 0}) async {
      await target.load(
        [for (final id in queue) trackNamed(id)],
        initialIndex: at,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: at,
      );
      await Future<void>.delayed(Duration.zero);
      clearInteractions(player);
    }

    test('- reorders the player around the playing song', () async {
      await loadQueue(['a', 'b', 'c', 'd'], at: 1);
      final playing = sequence[1];

      await target.reorder(
        [
          for (final id in ['c', 'a', 'd', 'b']) trackNamed(id),
        ],
        order: const [2, 0, 3, 1],
        currentIndex: 3,
      );

      expect(ids(), ['c', 'a', 'd', 'b']);
      expect(identical(sequence[currentSlot!], playing), isTrue);
      expect(target.state.currentIndex, 3);
      verifyNever(
        () => player.setAudioSources(
          any(),
          initialIndex: any(named: 'initialIndex'),
          initialPosition: any(named: 'initialPosition'),
          preload: any(named: 'preload'),
          shuffleOrder: any(named: 'shuffleOrder'),
        ),
      );
    });

    test('- takes the app order even when the lengths disagree', () async {
      await loadQueue(['a', 'b', 'c']);

      await target.reorder(
        [trackNamed('a'), trackNamed('c')],
        order: const [0, 2],
        currentIndex: 0,
      );

      expect(ids(), ['a', 'c']);
    });

    test('- swaps the source sitting at that index', () async {
      await loadQueue(['a', 'b', 'c']);

      await target.replace(1, trackNamed('b'));

      verifyInOrder([
        () => player.removeAudioSourceAt(1),
        () => player.insertAudioSource(1, any()),
      ]);
      expect(ids(), ['a', 'b', 'c']);
    });

    test('- skips an index the queue does not have', () async {
      await loadQueue(['a', 'b', 'c']);

      await target.replace(3, trackNamed('d'));

      verifyNever(() => player.removeAudioSourceAt(any()));
      verifyNever(() => player.insertAudioSource(any(), any()));
    });

    test('- inserts, moves and removes in the player as well', () async {
      await loadQueue(['a', 'b', 'c'], at: 1);

      await target.insertAll(2, [trackNamed('x'), trackNamed('y')]);
      expect(ids(), ['a', 'b', 'x', 'y', 'c']);
      await target.move(4, 0);
      expect(ids(), ['c', 'a', 'b', 'x', 'y']);
      await target.remove(1);
      expect(ids(), ['c', 'b', 'x', 'y']);

      indexes.add(currentSlot);
      await Future<void>.delayed(Duration.zero);
      expect(target.state.currentIndex, 1);
    });

    test('- replaces everything after the playing song', () async {
      await loadQueue(['a', 'b', 'c'], at: 1);

      await target.replaceAroundCurrent(1, [trackNamed('x'), trackNamed('y')]);

      expect(ids(), ['b', 'x', 'y']);
      expect(currentSlot, 0);
    });
  });

  group('transport', () {
    test('- skipTo restarts the target index from zero', () async {
      await target.load(
        List.filled(5, trackWith()),
        initialIndex: 0,
        initialPosition: Duration.zero,
        autoPlay: false,
      );

      await target.skipTo(3);

      verify(() => player.seek(Duration.zero, index: 3)).called(1);
    });

    test('- forwards volume changes', () async {
      await target.setVolume(0.4);

      verify(() => player.setVolume(0.4)).called(1);
    });
  });

  group('volume normalization', () {
    TargetTrack gained(String id, {double? trackGain, double? albumGain}) =>
        TargetTrack(
          itemId: id,
          uri: Uri.parse('http://jelly.local:8096/Audio/$id/universal'),
          mimeType: 'audio/flac',
          isHls: false,
          title: id,
          duration: const Duration(minutes: 4),
          trackGain: trackGain,
          albumGain: albumGain,
        );

    double lastVolume() =>
        verify(() => player.setVolume(captureAny())).captured.last as double;

    setUp(() async {
      await target.load(
        [
          gained('loud', trackGain: -6),
          gained('louder', trackGain: -12, albumGain: -9),
        ],
        initialIndex: 0,
        initialPosition: Duration.zero,
        autoPlay: false,
      );
      reportPlayer(playing: false, processingState: ProcessingState.ready);
      await Future<void>.delayed(Duration.zero);
    });

    test('- leaves the volume alone while off', () {
      verifyNever(() => player.setVolume(any()));
    });

    test('- turns the current song down by its track gain', () async {
      target.normalization = VolumeNormalization.track;
      await Future<void>.delayed(Duration.zero);

      expect(lastVolume(), closeTo(0.794, 0.001));
    });

    test('- follows the next song', () async {
      target.normalization = VolumeNormalization.track;
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: 1,
      );
      indexes.add(1);
      await Future<void>.delayed(Duration.zero);

      expect(lastVolume(), closeTo(0.398, 0.001));
    });

    test('- uses the album gain in album mode', () async {
      target.normalization = VolumeNormalization.album;
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: 1,
      );
      indexes.add(1);
      await Future<void>.delayed(Duration.zero);

      expect(lastVolume(), closeTo(0.562, 0.001));
    });

    test('- scales the user volume', () async {
      target.normalization = VolumeNormalization.track;
      await target.setVolume(0.5);

      expect(lastVolume(), closeTo(0.397, 0.001));
    });

    test('- takes the cube root for mpv volume', () async {
      final mpv = LocalPlaybackTarget(player, cubicVolume: true);
      addTearDown(mpv.dispose);
      await mpv.load(
        [gained('loud', trackGain: -6)],
        initialIndex: 0,
        initialPosition: Duration.zero,
        autoPlay: false,
      );
      mpv.normalization = VolumeNormalization.track;
      reportPlayer(playing: false, processingState: ProcessingState.ready);
      await Future<void>.delayed(Duration.zero);

      expect(lastVolume(), closeTo(0.926, 0.001));
    });

    test('- restores full volume when turned off', () async {
      target
        ..normalization = VolumeNormalization.track
        ..normalization = VolumeNormalization.off;
      await Future<void>.delayed(Duration.zero);

      expect(lastVolume(), 1);
    });
  });

  group('a big queue', () {
    List<TargetTrack> tracks(int count) => [
      for (var i = 0; i < count; i++)
        TargetTrack(
          itemId: 'song-$i',
          uri: Uri.parse('http://jelly.local:8096/Audio/song-$i/universal'),
          mimeType: 'audio/flac',
          isHls: false,
          title: 'Track $i',
          duration: const Duration(minutes: 4),
        ),
    ];

    ({List<AudioSource> sources, int index}) lastLoad() {
      final captured = verify(
        () => player.setAudioSources(
          captureAny(),
          initialIndex: captureAny(named: 'initialIndex'),
          initialPosition: any(named: 'initialPosition'),
          preload: any(named: 'preload'),
          shuffleOrder: any(named: 'shuffleOrder'),
        ),
      ).captured;
      return (
        sources: captured[captured.length - 2] as List<AudioSource>,
        index: captured.last as int,
      );
    }

    String idOf(AudioSource source) =>
        ((source as UriAudioSource).tag as MediaItem).id;

    Future<void> loadBig({int at = 500}) async {
      await target.load(
        tracks(1000),
        initialIndex: at,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: at - 470,
      );
    }

    test('- loads only a window around the starting track', () async {
      await loadBig();

      final load = lastLoad();
      expect(load.sources, hasLength(131));
      expect(idOf(load.sources.first), 'song-470');
      expect(idOf(load.sources.last), 'song-600');
      expect(load.index, 30);
    });

    test('- reports queue indices, not player slots', () async {
      await loadBig();
      indexes.add(30);
      await Future<void>.delayed(Duration.zero);

      expect(target.state.currentIndex, 500);
    });

    test(
      '- never removes more than half the slots ahead of the current one',
      () async {
        await loadBig();
        reportPlayer(
          playing: true,
          processingState: ProcessingState.ready,
          index: 66,
        );
        indexes.add(66);
        await Future<void>.delayed(Duration.zero);

        verifyInOrder([
          () => player.removeAudioSourceRange(0, 33),
          () => player.removeAudioSourceRange(0, 3),
        ]);
        verifyNever(() => player.removeAudioSourceRange(0, 36));
      },
    );

    test('- slides the window forward as playback nears its end', () async {
      await loadBig();
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: 111,
      );
      indexes.add(111);
      await Future<void>.delayed(Duration.zero);

      final added =
          verify(() => player.addAudioSources(captureAny())).captured.single
              as List<AudioSource>;
      expect(added, hasLength(81));
      expect(idOf(added.first), 'song-601');
      expect(idOf(added.last), 'song-681');
      verifyInOrder([
        () => player.removeAudioSourceRange(0, 55),
        () => player.removeAudioSourceRange(0, 26),
      ]);
      verifyNever(() => player.removeAudioSourceRange(0, 81));
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: 30,
      );
      indexes.add(30);
      await Future<void>.delayed(Duration.zero);
      expect(target.state.currentIndex, 581);
    });

    test('- waits for a head trim before seeking to a slot', () async {
      await loadBig();
      final trimming = Completer<void>();
      when(
        () => player.removeAudioSourceRange(0, 55),
      ).thenAnswer((_) => trimming.future.then((_) => removeFrom(0, 55)));
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: 111,
      );
      indexes.add(111);
      await Future<void>.delayed(Duration.zero);

      final jump = target.skipTo(560);
      await Future<void>.delayed(Duration.zero);
      verifyNever(() => player.seek(any(), index: any(named: 'index')));
      trimming.complete();
      await jump;

      verify(() => player.seek(Duration.zero, index: 9)).called(1);
    });

    test('- reloads the window for a jump far outside it', () async {
      await loadBig();
      await target.skipTo(10);

      final load = lastLoad();
      expect(load.sources, hasLength(111));
      expect(idOf(load.sources.first), 'song-0');
      expect(load.index, 10);
      verifyNever(() => player.seek(any(), index: any(named: 'index')));
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: 10,
      );
      indexes.add(10);
      await Future<void>.delayed(Duration.zero);
      expect(target.state.currentIndex, 10);
    });

    test('- seeks within the window without reloading', () async {
      await loadBig();
      await target.skipTo(520);

      verify(() => player.seek(Duration.zero, index: 50)).called(1);
    });

    test('- keeps indices straight when the queue is edited', () async {
      await loadBig();
      await target.insert(0, tracks(1).single);
      verifyNever(() => player.insertAudioSources(any(), any()));
      indexes.add(30);
      await Future<void>.delayed(Duration.zero);
      expect(target.state.currentIndex, 501);

      await target.remove(0);
      indexes.add(30);
      await Future<void>.delayed(Duration.zero);
      expect(target.state.currentIndex, 500);

      await target.insert(501, tracks(1).single);
      verify(() => player.insertAudioSources(31, any())).called(1);
    });

    group('with repeat-all', () {
      List<String> ids() => [
        for (final source in sequence) idOf(source),
      ];

      Future<void> playIndex(int index) async {
        final slot = sequence.indexWhere(
          (source) => idOf(source) == 'song-$index',
        );
        reportPlayer(
          playing: true,
          processingState: ProcessingState.ready,
          index: slot,
        );
        indexes.add(slot);
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      setUp(() => when(() => player.loopMode).thenReturn(LoopMode.all));

      test('- queues the start of the queue after the last track', () async {
        await loadBig(at: 998);
        await playIndex(999);

        expect(ids().first, 'song-999');
        expect(ids()[1], 'song-0');
        expect(ids(), hasLength(1 + LocalPlaybackTarget.queueWindowAhead));
        expect(currentSlot, 0);
        expect(target.state.currentIndex, 999);
      });

      test('- goes back to a plain window once track 0 plays', () async {
        await loadBig(at: 998);
        await playIndex(999);
        await playIndex(0);

        expect(ids().first, 'song-0');
        expect(currentSlot, 0);
        expect(target.state.currentIndex, 0);
        verify(
          () => player.setAudioSources(
            any(),
            initialIndex: any(named: 'initialIndex'),
            initialPosition: any(named: 'initialPosition'),
            preload: any(named: 'preload'),
            shuffleOrder: any(named: 'shuffleOrder'),
          ),
        ).called(1);
      });

      test('- drops the wrapped tracks when repeat is turned off', () async {
        await loadBig(at: 998);
        await playIndex(999);

        when(() => player.loopMode).thenReturn(LoopMode.off);
        loopModes.add(LoopMode.off);
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(ids().last, 'song-999');
        expect(ids(), isNot(contains('song-0')));
      });

      test(
        '- previous on the wrapped last track goes to the one before',
        () async {
          await loadBig(at: 998);
          await playIndex(999);

          await target.seekToPrevious();

          final load = lastLoad();
          expect(idOf(load.sources[load.index]), 'song-998');
        },
      );

      test('- an insert while wrapped reloads from the app queue', () async {
        await loadBig(at: 998);
        await playIndex(999);

        await target.insert(5, tracks(1).single);
        await Future<void>.delayed(const Duration(milliseconds: 10));

        final load = lastLoad();
        expect(idOf(load.sources[load.index]), 'song-999');
        expect(target.state.currentIndex, 1000);
      });
    });

    test('- moves within the window as a single player move', () async {
      await loadBig();

      await target.move(520, 480);

      verify(() => player.moveAudioSource(50, 10)).called(1);
      verifyNever(() => player.removeAudioSourceRange(any(), any()));
      indexes.add(currentSlot);
      await Future<void>.delayed(Duration.zero);
      expect(currentSlot, 31);
      expect(target.state.currentIndex, 501);
    });
  });

  group('streamed FLAC on Apple', () {
    late LocalPlaybackTarget apple;
    late ProgressiveAudioSource streaming;

    bool precise(AudioSource source) => (source as ProgressiveAudioSource)
        .options!
        .darwinAssetOptions!
        .preferPreciseDurationAndTiming;

    TargetTrack cachedFile() => TargetTrack(
      itemId: 'song-1',
      uri: Uri.file('/cache/song-1.flac'),
      mimeType: 'audio/flac',
      isHls: false,
      title: 'Roads',
      duration: const Duration(minutes: 5),
    );

    TargetTrack mp3Stream() => TargetTrack(
      itemId: 'song-2',
      uri: Uri.parse('http://navi.local/rest/stream?id=song-2'),
      mimeType: 'audio/mpeg',
      isHls: false,
      title: 'Glory Box',
      duration: const Duration(minutes: 5),
    );

    Future<List<AudioSource>> loaded(
      LocalPlaybackTarget target,
      List<TargetTrack> tracks, {
      Duration position = Duration.zero,
    }) async {
      await target.load(
        tracks,
        initialIndex: 0,
        initialPosition: position,
        autoPlay: false,
      );
      return verify(
            () => player.setAudioSources(
              captureAny(),
              initialIndex: any(named: 'initialIndex'),
              initialPosition: any(named: 'initialPosition'),
              preload: any(named: 'preload'),
              shuffleOrder: any(named: 'shuffleOrder'),
            ),
          ).captured.single
          as List<AudioSource>;
    }

    setUp(() {
      apple = LocalPlaybackTarget(player, darwin: true);
      streaming =
          playerAudioSource(
                Uri.parse('http://navi.local/rest/stream?id=song-1'),
                tag: 'song-1',
                precise: false,
              )
              as ProgressiveAudioSource;
      reportPlayer(playing: true, processingState: ProcessingState.ready);
      sequence = [
        streaming,
        AudioSource.uri(Uri.parse('http://navi.local/b')),
      ];
      currentSlot = 0;
    });

    tearDown(() => apple.dispose());

    test('- starts a FLAC stream from zero without precise timing', () async {
      final sources = await loaded(apple, [trackWith(), mp3Stream()]);

      expect(precise(sources[0]), isFalse);
      expect(precise(sources[1]), isTrue);
    });

    test('- keeps precise timing for cached files', () async {
      final sources = await loaded(apple, [cachedFile()]);

      expect(precise(sources.single), isTrue);
    });

    test('- keeps precise timing off Apple platforms', () async {
      final other = LocalPlaybackTarget(player, darwin: false);
      addTearDown(other.dispose);

      final sources = await loaded(other, [trackWith()]);

      expect(precise(sources.single), isTrue);
    });

    test('- starts a FLAC stream mid-song with precise timing', () async {
      final sources = await loaded(apple, [
        trackWith(),
        trackWith(),
      ], position: const Duration(seconds: 90));

      expect(precise(sources[0]), isTrue);
      expect(precise(sources[1]), isFalse);
    });

    test('- seeks into the cached file in place of the stream', () async {
      const position = Duration(seconds: 120);

      final replaced = await apple.seekWithin(
        position,
        Future.value(cachedFile()),
      );

      expect(replaced, isTrue);
      final inserted =
          verifyInOrder([
                player.pause,
                () => player.insertAudioSource(1, captureAny()),
                () => player.seek(position, index: 1),
                () => player.removeAudioSourceAt(0),
                player.play,
              ])[1].captured.single
              as ProgressiveAudioSource;
      expect(inserted.uri, Uri.file('/cache/song-1.flac'));
      expect(precise(inserted), isTrue);
    });

    test('- reloads the stream precisely without a cached file', () async {
      final replaced = await apple.seekWithin(
        const Duration(seconds: 120),
        Future.value(),
      );

      expect(replaced, isFalse);
      final inserted =
          verify(
                () => player.insertAudioSource(1, captureAny()),
              ).captured.single
              as ProgressiveAudioSource;
      expect(inserted.uri, streaming.uri);
      expect(precise(inserted), isTrue);
      verify(
        () => player.seek(const Duration(seconds: 120), index: 1),
      ).called(1);
    });

    test('- reports the seek target while it waits', () async {
      final copy = Completer<TargetTrack?>();

      final seeking = apple.seekWithin(
        const Duration(seconds: 120),
        copy.future,
      );
      await Future<void>.delayed(Duration.zero);

      expect(apple.state.position, const Duration(seconds: 120));
      expect(apple.state.status, PlaybackStatus.buffering);
      copy.complete(cachedFile());
      await seeking;
    });

    test('- acts on the last of several seeks only', () async {
      final first = Completer<TargetTrack?>();
      final second = Completer<TargetTrack?>();

      final firstSeek = apple.seekWithin(
        const Duration(seconds: 60),
        first.future,
      );
      final secondSeek = apple.seekWithin(
        const Duration(seconds: 200),
        second.future,
      );
      first.complete(cachedFile());
      second.complete(cachedFile());

      expect(await firstSeek, isFalse);
      expect(await secondSeek, isTrue);
      verify(() => player.insertAudioSource(1, any())).called(1);
      verify(
        () => player.seek(const Duration(seconds: 200), index: 1),
      ).called(1);
      verifyNever(() => player.seek(const Duration(seconds: 60), index: 1));
    });

    test('- stays paused after a seek made while paused', () async {
      reportPlayer(playing: false, processingState: ProcessingState.ready);

      await apple.seekWithin(
        const Duration(seconds: 120),
        Future.value(cachedFile()),
      );

      verifyNever(player.play);
    });

    test('- restarts the stream at zero with a plain seek', () async {
      await apple.seek(Duration.zero);

      verify(() => player.seek(Duration.zero)).called(1);
      verifyNever(() => player.insertAudioSource(any(), any()));
    });

    test('- reloads precisely when seeking without the provider', () async {
      await apple.seek(const Duration(seconds: 30));

      final inserted =
          verify(
                () => player.insertAudioSource(1, captureAny()),
              ).captured.single
              as AudioSource;
      expect(precise(inserted), isTrue);
    });
  });

  group('recovery', () {
    const deadline = Duration(milliseconds: 50);
    const loadTime = Duration(milliseconds: 20);

    TargetTrack song(String id) => TargetTrack(
      itemId: id,
      uri: Uri.parse('http://jelly.local:8096/Audio/$id/universal'),
      mimeType: 'audio/flac',
      isHls: false,
      title: id,
      duration: const Duration(minutes: 4),
    );

    List<TargetTrack> songs(List<String> ids) => [
      for (final id in ids) song(id),
    ];

    List<String> ids(List<AudioSource> sources) => [
      for (final source in sources)
        ((source as UriAudioSource).tag as MediaItem).id,
    ];

    late List<({List<String> ids, int index, Duration position})> loads;
    late bool Function(int attempt) fails;
    late bool Function(int attempt) hangs;
    void Function()? afterLoad;

    Future<void> pumpUntil(bool Function() done) async {
      final until = DateTime.now().add(const Duration(seconds: 3));
      while (!done() && DateTime.now().isBefore(until)) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    setUp(() {
      loads = [];
      fails = (_) => false;
      hangs = (_) => false;
      afterLoad = null;
      when(
        () => player.setAudioSources(
          any(),
          initialIndex: any(named: 'initialIndex'),
          initialPosition: any(named: 'initialPosition'),
          preload: any(named: 'preload'),
          shuffleOrder: any(named: 'shuffleOrder'),
        ),
      ).thenAnswer((invocation) async {
        loadInto(invocation);
        final sources = invocation.positionalArguments.first as List;
        loads.add((
          ids: ids(sources.cast<AudioSource>()),
          index: invocation.namedArguments[#initialIndex] as int,
          position: invocation.namedArguments[#initialPosition] as Duration,
        ));
        final attempt = loads.length;
        if (hangs(attempt)) return Completer<Duration?>().future;
        await Future<void>.delayed(loadTime);
        if (fails(attempt)) throw PlayerException(0, 'Source error', 0);
        afterLoad?.call();
        return null;
      });
    });

    LocalPlaybackTarget recovering({
      Duration retryDelay = const Duration(seconds: 30),
      int skipAfter = 3,
      Duration stallTimeout = LocalPlaybackTarget.defaultStallTimeout,
    }) {
      final target = LocalPlaybackTarget(
        player,
        isOnline: () => true,
        onlineChanges: () => online.stream,
        retryDelays: [retryDelay],
        skipAfter: skipAfter,
        loadTimeout: deadline,
        stopTimeout: deadline,
        editTimeout: deadline,
        stallTimeout: stallTimeout,
        cubicVolume: false,
      );
      addTearDown(target.dispose);
      return target;
    }

    test(
      '- keeps going when loads and stops never answer (JELLYBOX-S8)',
      () async {
        when(player.stop).thenAnswer((_) => Completer<void>().future);
        hangs = (attempt) => attempt <= 3;
        final target = recovering(retryDelay: const Duration(milliseconds: 10));

        await target.load(
          songs(['a', 'b', 'c']),
          initialIndex: 2,
          initialPosition: Duration.zero,
          autoPlay: true,
        );
        await pumpUntil(() => !target.retryPending);

        expect(loads, hasLength(4));
        expect(loads.last.ids, ['a', 'b', 'c']);
        expect(loads.last.index, 2);
        verify(player.play).called(1);
      },
    );

    test('- holds the session before stopping a failed player', () async {
      final calls = <String>[];
      final target = recovering();
      await target.load(
        songs(['a', 'b']),
        initialIndex: 0,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      reportPlayer(playing: true, processingState: ProcessingState.ready);
      when(player.stop).thenAnswer((_) async {
        calls.add('stop, holding=${JustAudioBackground.holdingPlayback}');
      });
      JustAudioBackground.cancelPendingPlayback();

      errors.add(PlayerException(0, 'Source error', 0));
      await pumpUntil(() => calls.isNotEmpty);

      expect(calls.first, 'stop, holding=true');
    });

    test('- a song removed while loads fail never comes back', () async {
      fails = (attempt) => attempt <= 2;
      final target = recovering();
      final failures = <TrackLoadFailure>[];
      target.loadFailures.listen(failures.add);

      await target.load(
        songs(['a', 'b', 'c', 'd']),
        initialIndex: 3,
        initialPosition: const Duration(seconds: 20),
        autoPlay: true,
      );
      expect(target.state.currentIndex, 3);

      await target.remove(1);
      expect(target.state.currentIndex, 2);
      await target.play();
      await target.play();
      await pumpUntil(() => !target.retryPending);

      expect(loads.last.ids, ['a', 'c', 'd']);
      expect(loads.last.index, 2);
      expect(loads.last.position, const Duration(seconds: 20));
      expect(failures.map((failure) => failure.itemId), ['d', 'd']);
    });

    test('- the pending song itself can be removed', () async {
      fails = (attempt) => attempt == 1;
      final target = recovering();

      await target.load(
        songs(['a', 'b', 'c']),
        initialIndex: 1,
        initialPosition: const Duration(seconds: 20),
        autoPlay: true,
      );
      await target.remove(1);
      await target.play();
      await pumpUntil(() => !target.retryPending);

      expect(loads.last.ids, ['a', 'c']);
      expect(loads.last.index, 1);
    });

    test('- a queue edit that hangs reloads the queue from the app', () async {
      final target = recovering();
      await target.load(
        songs(['a', 'b', 'c']),
        initialIndex: 0,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        position: const Duration(seconds: 33),
      );
      when(
        () => player.removeAudioSourceAt(any()),
      ).thenAnswer((_) => Completer<void>().future);

      await target.remove(2);
      await pumpUntil(() => loads.length == 2 && !target.retryPending);

      expect(loads.last.ids, ['a', 'b']);
      expect(loads.last.index, 0);
      expect(loads.last.position, const Duration(seconds: 33));
      verify(player.play).called(2);
    });

    test('- a lost queue edit is caught and the queue reloaded', () async {
      final target = recovering();
      await target.load(
        songs(['a', 'b']),
        initialIndex: 1,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: 1,
      );
      when(
        () => player.insertAudioSources(any(), any()),
      ).thenAnswer((_) async {});

      await target.insertAll(2, songs(['x']));
      await pumpUntil(() => loads.length == 2 && !target.retryPending);

      expect(loads.last.ids, ['a', 'b', 'x']);
      expect(loads.last.index, 1);
      expect(ids(sequence), ['a', 'b', 'x']);
    });

    test('- an edit made during a load is applied once it lands', () async {
      final target = recovering();

      final loading = target.load(
        songs(['a', 'b']),
        initialIndex: 0,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      await target.insertAll(1, songs(['x']));
      await loading;
      await pumpUntil(() => loads.length == 2 && !target.retryPending);

      expect(loads.first.ids, ['a', 'b']);
      expect(loads.last.ids, ['a', 'x', 'b']);
      expect(ids(sequence), ['a', 'x', 'b']);
    });

    test('- a stalled stream is reloaded where it stopped', () async {
      final target = recovering(stallTimeout: const Duration(milliseconds: 80));
      await target.load(
        songs(['a', 'b']),
        initialIndex: 1,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      reportPlayer(
        playing: true,
        processingState: ProcessingState.buffering,
        index: 1,
        position: const Duration(seconds: 42),
        bufferedPosition: const Duration(seconds: 42),
      );
      await pumpUntil(() => loads.length == 2);

      expect(loads.last.index, 1);
      expect(loads.last.position, const Duration(seconds: 42));
    });

    test('- a stream that stalls at the same spot again backs off', () async {
      final target = recovering(stallTimeout: const Duration(milliseconds: 80));
      afterLoad = () => reportPlayer(
        playing: true,
        processingState: ProcessingState.buffering,
        index: 1,
        position: const Duration(seconds: 42),
        bufferedPosition: const Duration(seconds: 42),
      );
      await target.load(
        songs(['a', 'b']),
        initialIndex: 1,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      await pumpUntil(() => loads.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 400));

      expect(loads, hasLength(2));
      expect(target.retryPending, isTrue);
    });

    test('- a stream that keeps buffering is left alone', () async {
      final target = recovering(stallTimeout: const Duration(milliseconds: 80));
      await target.load(
        songs(['a']),
        initialIndex: 0,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      for (var second = 1; second <= 8; second++) {
        reportPlayer(
          playing: true,
          processingState: ProcessingState.buffering,
          position: const Duration(seconds: 42),
          bufferedPosition: Duration(seconds: 42 + second),
        );
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }

      expect(loads, hasLength(1));
    });

    test(
      '- after giving up it tries once more when the network returns',
      () async {
        fails = (_) => true;
        final target = recovering(
          retryDelay: const Duration(milliseconds: 5),
          skipAfter: 0,
        );

        await target.load(
          songs(['a', 'b']),
          initialIndex: 0,
          initialPosition: const Duration(seconds: 15),
          autoPlay: true,
        );
        await pumpUntil(() => target.state.status == PlaybackStatus.error);
        final beforeOnline = loads.length;

        online.add(true);
        await pumpUntil(
          () =>
              loads.length > beforeOnline &&
              target.state.status == PlaybackStatus.error,
        );

        expect(loads, hasLength(beforeOnline + 1));
        expect(loads.last.index, 0);
        expect(loads.last.position, const Duration(seconds: 15));

        online.add(true);
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(loads, hasLength(beforeOnline + 1));
      },
    );

    test('- a stop during a stuck load stays stopped', () async {
      hangs = (attempt) => attempt == 1;
      final target = recovering(retryDelay: const Duration(milliseconds: 5));

      unawaited(
        target.load(
          songs(['a']),
          initialIndex: 0,
          initialPosition: Duration.zero,
          autoPlay: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await target.stop();
      await Future<void>.delayed(deadline * 3);

      expect(loads, hasLength(1));
      expect(target.retryPending, isFalse);
    });

    test('- a queue up to the threshold is loaded whole', () async {
      final target = recovering();
      final queue = [
        for (var i = 0; i < LocalPlaybackTarget.queueWindowThreshold; i++)
          'song-$i',
      ];

      await target.load(
        songs(queue),
        initialIndex: 290,
        initialPosition: Duration.zero,
        autoPlay: true,
      );
      reportPlayer(
        playing: true,
        processingState: ProcessingState.ready,
        index: 299,
      );
      indexes.add(299);
      await Future<void>.delayed(Duration.zero);

      expect(loads.single.ids, queue);
      expect(loads.single.index, 290);
      expect(target.state.currentIndex, 299);
      verifyNever(() => player.removeAudioSourceRange(any(), any()));
    });
  });

  group('a player between sessions', () {
    test(
      '- absorbs the dead channel a stopped service leaves behind',
      () async {
        when(() => player.setVolume(any())).thenThrow(
          MissingPluginException('setVolume'),
        );

        final target = LocalPlaybackTarget(player);
        addTearDown(target.dispose);

        await expectLater(target.setVolume(0.4), completes);
      },
    );
  });
}

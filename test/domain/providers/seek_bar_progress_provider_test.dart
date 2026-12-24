import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:mocktail/mocktail.dart';

class FakePlaybackNotifier extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  FakePlaybackNotifier()
    : super(
        PlaybackState.initial().copyWith(
          status: PlaybackStatus.playing,
          position: Duration.zero,
          totalDuration: const Duration(minutes: 4),
        ),
      );

  void report(Duration position, {Duration? duration}) =>
      state = state.copyWith(
        position: position,
        totalDuration: duration ?? state.totalDuration,
      );
}

void main() {
  late FakePlaybackNotifier playback;
  late ProviderContainer container;
  late List<BarProgress> shown;

  void start(ProgressBarFrequency frequency, {bool followsBar = true}) {
    playback = FakePlaybackNotifier();
    container = ProviderContainer(
      overrides: [
        progressBarFrequencyProvider.overrideWithValue(frequency),
        playingElsewhereProvider.overrideWithValue(false),
        playbackProvider.overrideWith((_) => playback),
      ],
    );
    shown = [];
    container.listen(
      seekBarProgressProvider(followsBar),
      (_, next) => shown.add(next),
    );
  }

  void play(FakeAsync async, Duration length) {
    const step = Duration(milliseconds: 50);
    for (var at = step; at <= length; at += step) {
      playback.report(at);
      async.elapse(step);
    }
  }

  for (final (frequency, perSecond) in [
    (ProgressBarFrequency.medium, 4),
    (ProgressBarFrequency.infrequent, 2),
  ]) {
    for (final followsBar in [true, false]) {
      test(
        '${frequency.name} updates $perSecond times a second '
        '(followsBar: $followsBar)',
        () => fakeAsync((async) {
          start(frequency, followsBar: followsBar);
          play(async, const Duration(seconds: 10));

          final expected = perSecond * 10;
          expect(shown.length, inInclusiveRange(expected - 2, expected + 1));
          container.dispose();
        }),
      );
    }
  }

  test('live passes every report on', () {
    fakeAsync((async) {
      start(ProgressBarFrequency.live);
      play(async, const Duration(seconds: 2));

      expect(shown, hasLength(40));
      container.dispose();
    });
  });

  test('a seek and a new song show at once', () {
    fakeAsync((async) {
      start(ProgressBarFrequency.infrequent);
      playback
        ..report(const Duration(milliseconds: 50))
        ..report(const Duration(minutes: 2));
      expect(shown.last.position, const Duration(minutes: 2));

      playback.report(Duration.zero, duration: const Duration(minutes: 3));
      expect(shown.last.duration, const Duration(minutes: 3));
      container.dispose();
    });
  });

  test('the last report is shown once they stop, then nothing runs', () {
    fakeAsync((async) {
      start(ProgressBarFrequency.infrequent);
      playback
        ..report(const Duration(milliseconds: 50))
        ..report(const Duration(milliseconds: 100));
      async.elapse(const Duration(seconds: 2));

      expect(shown.last.position, const Duration(milliseconds: 100));
      expect(async.pendingTimers, isEmpty);
      container.dispose();
    });
  });

  // Riverpod draws a frame whenever a provider in use has to recompute, so one
  // that recomputes on every report would undo the limit.
  test('a limited bar leaves no provider recomputing on every report', () {
    for (final followsBar in [true, false]) {
      start(ProgressBarFrequency.infrequent, followsBar: followsBar);
      expect(container.exists(barProgressProvider), isFalse);
      container.dispose();
    }
  });
}

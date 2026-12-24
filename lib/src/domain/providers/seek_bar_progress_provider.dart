import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';

/// The progress seek bars and time labels draw. Every change redraws the whole
/// window, so the user can cap how often it happens. The family argument tells
/// whether to follow the bottom player or always the local playback.
final AutoDisposeNotifierProviderFamily<SeekBarProgress, BarProgress, bool>
seekBarProgressProvider = NotifierProvider.autoDispose
    .family<SeekBarProgress, BarProgress, bool>(SeekBarProgress.new);

class SeekBarProgress extends AutoDisposeFamilyNotifier<BarProgress, bool> {
  static const _jump = Duration(seconds: 1);

  Timer? _wait;
  BarProgress? _pending;

  @override
  BarProgress build(bool arg) {
    // Playback is read directly: a provider in between would recompute on
    // every report, and Riverpod draws a frame for that even if nothing changed.
    final source = arg && ref.watch(playingElsewhereProvider)
        ? barProgressProvider
        : playbackProvider.select(BarProgress.of);
    final interval = ref.watch(progressBarFrequencyProvider).interval;
    ref.onDispose(() {
      _wait?.cancel();
      _wait = null;
      _pending = null;
    });
    if (interval == null) return ref.watch(source);

    ref.listen(source, (_, next) {
      if (_wait == null || _isJump(next, interval)) {
        _show(next, interval);
      } else {
        _pending = next;
      }
    });
    return ref.read(source);
  }

  bool _isJump(BarProgress next, Duration interval) =>
      next.duration != state.duration ||
      next.stopped != state.stopped ||
      (next.position - state.position).abs() > interval + _jump;

  void _show(BarProgress next, Duration interval) {
    _wait?.cancel();
    _pending = null;
    state = next;
    _wait = Timer(interval, () {
      _wait = null;
      final pending = _pending;
      if (pending != null) _show(pending, interval);
    });
  }

  @override
  bool updateShouldNotify(BarProgress previous, BarProgress next) =>
      previous != next;
}

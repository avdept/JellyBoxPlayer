import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/stream_proxy_provider.dart';
import 'package:jplayer/src/domain/playback/local_playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/player_provider.dart';

final localPlaybackTargetProvider = Provider<PlaybackTarget>((ref) {
  final target = LocalPlaybackTarget(
    ref.watch(playerProvider),
    idleStopAfter: Platform.isAndroid
        ? LocalPlaybackTarget.androidIdleStop
        : null,
    isOnline: () => ref.read(connectivityProvider),
    onlineChanges: () => ref.read(connectivityProvider.notifier).stream,
    recheckConnection: () => Future.wait([
      ref.read(connectivityProvider.notifier).refresh(),
      ref.read(streamProxyProvider).ensureListening(),
    ]),
    beforePlay: () => ref.read(streamProxyProvider).ensureListening(),
    loopbackPort: () => ref.read(streamProxyProvider).port,
  )..normalization = ref.read(volumeNormalizationProvider);
  ref
    ..listen(
      volumeNormalizationProvider,
      (_, mode) => target.normalization = mode,
    )
    ..onDispose(target.dispose);
  return target;
});

class PlaybackTargetNotifier extends StateNotifier<PlaybackTarget> {
  PlaybackTargetNotifier(this.local) : super(local);

  final PlaybackTarget local;

  void select(PlaybackTarget target) {
    if (target.id == state.id) return;
    state = target;
  }

  void useLocal() => select(local);
}

final playbackTargetProvider =
    StateNotifierProvider<PlaybackTargetNotifier, PlaybackTarget>(
      (ref) => PlaybackTargetNotifier(ref.watch(localPlaybackTargetProvider)),
    );

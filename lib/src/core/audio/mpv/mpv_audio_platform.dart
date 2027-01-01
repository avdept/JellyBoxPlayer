import 'dart:io' show Platform;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/audio/mpv/mpv_audio_player.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';

class MpvAudioPlatform extends JustAudioPlatform {
  MpvAudioPlatform({
    this.audioDriver,
    this.opensOutputOnPlay = false,
    this.onOutputOpened,
  });

  final String? audioDriver;
  final bool opensOutputOnPlay;
  final VoidCallback? onOutputOpened;
  final _players = <String, MpvAudioPlayer>{};

  factory MpvAudioPlatform.forDevice() {
    MpvAudioKit.ensureInitialized();
    return MpvAudioPlatform(
      opensOutputOnPlay: Platform.isIOS,
      onOutputOpened: Platform.isIOS ? _restoreSession : null,
    );
  }

  static Future<void> _restoreSession() async {
    try {
      final session = await AudioSession.instance;
      final wanted = session.configuration;
      final policy = wanted?.avAudioSessionRouteSharingPolicy;
      if (wanted == null || policy == null) return;
      if (await AVAudioSession().routeSharingPolicy == policy) return;
      await session.configure(wanted);
    } on Object catch (error) {
      debugPrint('[mpv] restoring the audio session failed: $error');
    }
  }

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async =>
      _players[request.id] = await MpvAudioPlayer.create(
        request.id,
        audioDriver: audioDriver,
        opensOutputOnPlay: opensOutputOnPlay,
        onOutputOpened: onOutputOpened,
      );

  @override
  Future<DisposePlayerResponse> disposePlayer(
    DisposePlayerRequest request,
  ) async {
    await _players.remove(request.id)?.release();
    return DisposePlayerResponse();
  }

  @override
  Future<DisposeAllPlayersResponse> disposeAllPlayers(
    DisposeAllPlayersRequest request,
  ) async {
    final players = [..._players.values];
    _players.clear();
    await Future.wait([for (final player in players) player.release()]);
    return DisposeAllPlayersResponse();
  }
}

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/audio/mpv/mpv_audio_platform.dart';
import 'package:jplayer/src/core/audio/switchable_audio_platform.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

enum AudioEngine {
  system,
  mpv;

  static AudioEngine _active = system;
  static SwitchableAudioPlatform? _platform;
  static MpvAudioPlatform? _mpvPlatform;

  static AudioEngine get active => _active;

  static bool get isChoosable =>
      Platform.isMacOS || (Platform.isIOS && !kReleaseMode);

  static void start(AudioEngine preferred) {
    if (!isChoosable) return;
    JustAudioPlatform.instance = _platform = SwitchableAudioPlatform(
      JustAudioPlatform.instance,
    );
    use(preferred);
  }

  static bool use(AudioEngine engine) {
    final platform = _platform;
    if (platform == null) return false;
    try {
      platform.current = engine == mpv
          ? _mpvPlatform ??= MpvAudioPlatform.forDevice()
          : platform.system;
      _active = engine;
    } on Object catch (error) {
      debugPrint('[AudioEngine] ${engine.name} did not start: $error');
    }
    debugPrint('[AudioEngine] using ${_active.name}');
    return _active == engine;
  }
}

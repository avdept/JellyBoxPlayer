import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class AndroidDucking {
  static void initialize(ProviderContainer container, SharedPreferences prefs) {
    unawaited(
      _configure(
        AppSettingsNotifier.isEnabledIn(prefs, AppSetting.duckForOtherSounds),
      ),
    );
    container.listen(
      appSettingsProvider.select(
        (settings) => settings[AppSetting.duckForOtherSounds] != false,
      ),
      (_, duck) => unawaited(_configure(duck)),
    );
  }

  static Future<void> _configure(bool duck) async {
    final session = await AudioSession.instance;
    const music = AudioSessionConfiguration.music();
    await session.configure(
      duck
          ? music
          : music.copyWith(
              androidAudioAttributes: const AndroidAudioAttributes(
                contentType: AndroidAudioContentType.speech,
                usage: AndroidAudioUsage.media,
              ),
            ),
    );
  }
}

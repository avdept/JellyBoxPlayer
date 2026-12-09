import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/core/enums/tv_mode_preference.dart';

abstract final class TvMode {
  static const _channel = MethodChannel('jellybox/platform');

  static bool _isTv = false;

  static bool get isTv => _isTv;

  @visibleForTesting
  static set isTv(bool value) => _isTv = value;

  static bool get isChoosable =>
      !kIsWeb && (Platform.isLinux || Platform.isMacOS || Platform.isWindows);

  static Future<void> init({required TvModePreference preference}) async {
    if (kIsWeb) return;
    if (Platform.isAndroid) {
      _isTv = await _detectAndroidTv();
    } else if (isChoosable) {
      _isTv = resolve(preference, Platform.environment);
    }
  }

  static bool resolve(
    TvModePreference preference,
    Map<String, String> environment,
  ) => switch (preference) {
    TvModePreference.enabled => true,
    TvModePreference.disabled => false,
    TvModePreference.auto => detectTvSession(environment),
  };

  static bool detectTvSession(Map<String, String> environment) {
    bool has(String key, String part) =>
        environment[key]?.toLowerCase().contains(part) ?? false;

    return has('PLASMA_PLATFORM', 'mediacenter') ||
        has('PLASMA_DEFAULT_SHELL', 'bigscreen') ||
        has('DESKTOP_SESSION', 'bigscreen');
  }

  static Future<bool> _detectAndroidTv() async {
    try {
      return await _channel.invokeMethod<bool>('isTelevision') ?? false;
    } on PlatformException catch (error) {
      debugPrint('[TvMode] detection failed: $error');
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

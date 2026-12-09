import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const bigscreen = {
    'PLASMA_BIGSCREEN_LAUNCH_REASON': 'swap',
    'DESKTOP_SESSION':
        '/usr/share/wayland-sessions/plasma-bigscreen-wayland.desktop',
    'XDG_SESSION_DESKTOP': 'KDE',
    'XDG_SESSION_TYPE': 'wayland',
    'PLASMA_PLATFORM': 'mediacenter',
    'XDG_CURRENT_DESKTOP': 'KDE',
    'PLASMA_DEFAULT_SHELL': 'org.kde.plasma.bigscreen',
  };

  const plasmaDesktop = {
    'DESKTOP_SESSION': '/usr/share/wayland-sessions/plasma.desktop',
    'XDG_SESSION_DESKTOP': 'KDE',
    'XDG_CURRENT_DESKTOP': 'KDE',
  };

  group('detectTvSession', () {
    test('recognises a Plasma Bigscreen session', () {
      expect(TvMode.detectTvSession(bigscreen), isTrue);
    });

    test('any single Bigscreen variable is enough', () {
      expect(
        TvMode.detectTvSession({'PLASMA_PLATFORM': 'mediacenter'}),
        isTrue,
      );
      expect(
        TvMode.detectTvSession({
          'PLASMA_DEFAULT_SHELL': 'org.kde.plasma.mycroft.bigscreen',
        }),
        isTrue,
      );
      expect(
        TvMode.detectTvSession({'DESKTOP_SESSION': 'plasma-bigscreen-x11'}),
        isTrue,
      );
    });

    test('ignores regular Plasma, Plasma Mobile and empty sessions', () {
      expect(TvMode.detectTvSession(plasmaDesktop), isFalse);
      expect(TvMode.detectTvSession({'PLASMA_PLATFORM': 'phone'}), isFalse);
      expect(TvMode.detectTvSession(const {}), isFalse);
    });
  });

  group('resolve', () {
    test('auto follows the session', () {
      expect(TvMode.resolve(TvModePreference.auto, bigscreen), isTrue);
      expect(TvMode.resolve(TvModePreference.auto, plasmaDesktop), isFalse);
    });

    test('enabled and disabled override the session', () {
      expect(TvMode.resolve(TvModePreference.enabled, plasmaDesktop), isTrue);
      expect(TvMode.resolve(TvModePreference.disabled, bigscreen), isFalse);
    });
  });

  group('storedTvMode', () {
    test('defaults to auto when nothing is stored', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      expect(AppSettingsNotifier.storedTvMode(prefs), TvModePreference.auto);
    });

    test('reads the value the settings page saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      AppSettingsNotifier(
        prefs,
      ).setValue(AppSetting.tvMode, TvModePreference.disabled.name);
      await pumpEventQueue();

      expect(
        AppSettingsNotifier.storedTvMode(prefs),
        TvModePreference.disabled,
      );
    });
  });
}

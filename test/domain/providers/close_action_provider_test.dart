import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

void main() {
  Future<CloseAction> closeActionFor(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    final notifier = AppSettingsNotifier(await SharedPreferences.getInstance());
    final container = createProviderContainer(
      overrides: [appSettingsProvider.overrideWith((_) => notifier)],
    );
    return container.read(closeActionProvider);
  }

  tearDown(() => TvMode.isTv = false);

  test('defaults to hide to tray', () async {
    expect(await closeActionFor({}), CloseAction.hideToTray);
  });

  test('a stored hide becomes hide to tray', () async {
    final stored = {
      'app_settings': jsonEncode({'close_action': 'hide'}),
    };
    expect(await closeActionFor(stored), CloseAction.hideToTray);
  });

  test('reads the stored choice', () async {
    final stored = {
      'app_settings': jsonEncode({'close_action': 'minimize'}),
    };
    expect(await closeActionFor(stored), CloseAction.minimize);
  });

  test('always closes in TV mode', () async {
    TvMode.isTv = true;
    final stored = {
      'app_settings': jsonEncode({'close_action': 'minimize'}),
    };
    expect(await closeActionFor(stored), CloseAction.close);
  });
}

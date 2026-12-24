import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/settings/setting_entry.dart';
import 'package:jplayer/src/presentation/shell/settings/settings_catalog.dart';
import 'package:jplayer/src/presentation/shell/settings/settings_section.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final desktop = DeviceType.fromScreenSize(const Size(1600, 900));
  final phone = DeviceType.fromScreenSize(const Size(390, 800));

  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWith((ref) => prefs),
        cloudAvailableProvider.overrideWithValue(false),
        lidarrAvailableProvider.overrideWithValue(false),
        installedCatalogSourcesProvider.overrideWithValue(const []),
        serverCapabilitiesProvider.overrideWithValue(
          const MediaServerCapabilities(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(sharedPreferencesProvider.future);
  });

  List<SettingEntry> entries(
    SettingsSection section, {
    DeviceType? device,
    bool cellular = false,
    Map<String, String> skins = const {},
  }) => settingsCatalog(
    container.read,
    section,
    SettingsScope(
      device: device ?? desktop,
      cellular: cellular,
      skins: skins,
      skinId: skins.keys.firstOrNull ?? '',
    ),
  );

  Iterable<String> labels(List<SettingEntry> entries) sync* {
    for (final entry in entries) {
      switch (entry) {
        case ToggleEntry(:final label) ||
            ChoiceEntry(:final label) ||
            RangeEntry(:final label) ||
            ActionEntry(:final label):
          yield label;
        case SettingsHeader() || SettingsNote() || CustomEntry():
      }
    }
  }

  test('cellular streaming quality shows only with a cellular radio', () {
    expect(
      labels(entries(SettingsSection.connection)),
      isNot(contains('Streaming quality on cellular')),
    );
    expect(
      labels(entries(SettingsSection.connection, cellular: true)),
      containsAll([
        'Streaming quality on Wi-Fi',
        'Streaming quality on cellular',
        'Update downloaded playlists on cellular',
      ]),
    );
  });

  test('cache ahead follows the cache limit', () {
    expect(
      labels(entries(SettingsSection.connection)),
      isNot(contains('Cache ahead')),
    );
    container
        .read(appSettingsProvider.notifier)
        .setValue(AppSetting.forwardCacheLimit, 'gb1');
    expect(
      labels(entries(SettingsSection.connection)),
      contains('Cache ahead'),
    );
  });

  test('the skin choice needs more than one skin', () {
    expect(labels(entries(SettingsSection.interface)), isNot(contains('Skin')));
    final choice = entries(
      SettingsSection.interface,
      skins: {'classic': 'Classic', 'other': 'Other'},
    ).whereType<ChoiceEntry<String>>().single;
    expect(choice.valueLabel, 'Classic');
  });

  test('the progress bar frequency is a desktop setting, live by default', () {
    const label = 'Progress bar update frequency';
    final choice = entries(
      SettingsSection.interface,
    ).whereType<ChoiceEntry<ProgressBarFrequency>>().single;
    expect(choice.label, label);
    expect(choice.valueLabel, 'Live');
    expect(
      labels(entries(SettingsSection.interface, device: phone)),
      isNot(contains(label)),
    );
  });

  test('the picked progress bar frequency survives a restart', () async {
    container
        .read(appSettingsProvider.notifier)
        .setValue(
          AppSetting.progressBarFrequency,
          ProgressBarFrequency.infrequent.name,
        );
    await pumpEventQueue();

    final prefs = await SharedPreferences.getInstance();
    final restarted = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWith((ref) => prefs)],
    );
    addTearDown(restarted.dispose);
    await restarted.read(sharedPreferencesProvider.future);
    expect(
      restarted.read(progressBarFrequencyProvider),
      ProgressBarFrequency.infrequent,
    );
  });

  test('the last visible browse tab cannot be turned off', () {
    final settings = container.read(appSettingsProvider.notifier);
    for (final tab in ItemList.values.skip(1)) {
      settings.setBrowseTabVisible(tab, visible: false);
    }
    final toggles = entries(SettingsSection.interface)
        .whereType<ToggleEntry>()
        .where((toggle) => toggle.label.endsWith(' tab'))
        .toList();
    expect(toggles.where((toggle) => toggle.value), hasLength(1));
    expect(toggles.firstWhere((toggle) => toggle.value).onChanged, isNull);
    expect(
      toggles.where((toggle) => !toggle.value && toggle.onChanged != null),
      hasLength(ItemList.values.length - 1),
    );
  });

  test('profile options follow multi-user usage', () {
    expect(
      labels(entries(SettingsSection.servers)),
      isNot(contains('Login to last profile')),
    );
    container
        .read(appSettingsProvider.notifier)
        .setEnabled(AppSetting.multiUser, value: true);
    expect(
      labels(entries(SettingsSection.servers)),
      containsAll(['Login to last profile', "Who's listening?"]),
    );
  });

  test('log out is offered off the desktop only', () {
    expect(
      labels(entries(SettingsSection.servers)),
      isNot(contains('Log out')),
    );
    expect(
      labels(entries(SettingsSection.servers, device: phone)),
      contains('Log out'),
    );
  });

  test('lyrics blur is offered only where lyrics can blur', () {
    List<SettingEntry> player({required bool lyricsBlur}) => settingsCatalog(
      container.read,
      SettingsSection.player,
      SettingsScope(device: desktop, cellular: false, lyricsBlur: lyricsBlur),
    );

    expect(
      player(lyricsBlur: true).whereType<ChoiceEntry<LyricsBlur>>(),
      hasLength(1),
    );
    expect(
      player(lyricsBlur: false).whereType<ChoiceEntry<LyricsBlur>>(),
      isEmpty,
    );
  });

  test('no section lists a setting twice', () {
    for (final section in SettingsSection.values) {
      for (final device in [desktop, phone]) {
        final seen = labels(
          entries(section, device: device, cellular: true),
        ).toList();
        expect(seen.toSet().length, seen.length, reason: section.name);
      }
    }
  });
}

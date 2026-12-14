import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ProviderContainer> container() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        appSettingsProvider.overrideWith((ref) => AppSettingsNotifier(prefs)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('all tabs are shown by default', () async {
    final c = await container();

    expect(c.read(visibleBrowseTabsProvider), ItemList.values);
  });

  test('a hidden default tab falls back to the first shown tab', () async {
    final c = await container();
    final settings = c.read(appSettingsProvider.notifier)
      ..setValue(AppSetting.defaultBrowseTab, ItemList.genres.name)
      ..setBrowseTabVisible(ItemList.genres, visible: false)
      ..setBrowseTabVisible(ItemList.albums, visible: false);

    expect(c.read(visibleBrowseTabsProvider), [
      ItemList.artists,
      ItemList.playlists,
      ItemList.songs,
    ]);
    expect(c.read(defaultBrowseTabProvider), ItemList.artists);

    settings.setBrowseTabVisible(ItemList.genres, visible: true);

    expect(c.read(defaultBrowseTabProvider), ItemList.genres);
  });

  test('the last shown tab cannot be hidden', () async {
    final c = await container();
    final settings = c.read(appSettingsProvider.notifier);
    for (final tab in ItemList.values) {
      settings.setBrowseTabVisible(tab, visible: false);
    }

    expect(c.read(visibleBrowseTabsProvider), [ItemList.songs]);
  });
}

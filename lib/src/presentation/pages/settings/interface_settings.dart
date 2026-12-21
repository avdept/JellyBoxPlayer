import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/floating_panels.dart';
import 'package:jplayer/src/presentation/widgets/landscape_player.dart';

class InterfaceSettings extends ConsumerWidget {
  const InterfaceSettings({super.key});

  static const Map<ItemList, String> _browseTabLabels = {
    ItemList.albums: 'Albums',
    ItemList.artists: 'Artists',
    ItemList.songs: 'Songs',
    ItemList.playlists: 'Playlists',
    ItemList.genres: 'Genres',
  };

  static const Map<StartPage, String> _startPageLabels = {
    StartPage.home: 'Home',
    StartPage.browse: 'Browse',
  };

  static const Map<AppFont, String> _fontLabels = {
    AppFont.gilroy: 'Gilroy',
    AppFont.inter: 'Inter',
    AppFont.onest: 'Onest',
    AppFont.montserrat: 'Montserrat',
    AppFont.archivo: 'Archivo',
  };

  static const Map<BrowseLayout, String> _artistAlbumLayoutLabels = {
    BrowseLayout.cards: 'Cards',
    BrowseLayout.rows: 'List',
  };

  static const _dropdownWidth = 180.0;

  static const Map<TvModePreference, String> _tvModeLabels = {
    TvModePreference.auto: 'Auto',
    TvModePreference.enabled: 'Enabled',
    TvModePreference.disabled: 'Disabled',
  };

  static const Map<PanelShadow, String> _panelShadowLabels = {
    PanelShadow.none: 'None',
    PanelShadow.min: 'Minimal',
    PanelShadow.normal: 'Normal',
  };

  static const Map<PanelStyle, String> _panelStyleLabels = {
    PanelStyle.hard: 'Hard edges',
    PanelStyle.floating: 'Floating',
    PanelStyle.infiniteFloating: 'Infinite floating',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        const SettingsGroupHeader('Navigation'),
        SettingsEnumDropdown<StartPage>(
          width: _dropdownWidth,
          label: 'Default start page',
          setting: AppSetting.defaultStartPage,
          value: defaultStartPageProvider,
          options: _startPageLabels,
        ),
        SettingsEnumDropdown<ItemList>(
          width: _dropdownWidth,
          label: 'Default browse tab',
          setting: AppSetting.defaultBrowseTab,
          value: defaultBrowseTabProvider,
          options: {
            for (final tab in ref.watch(visibleBrowseTabsProvider))
              tab: _browseTabLabels[tab]!,
          },
        ),
        const SettingCheckbox(
          setting: AppSetting.letterRuler,
          label: 'Show A–Z index on browse lists sorted by name',
        ),
        const SettingsGroupHeader('Browse tabs'),
        for (final tab in ItemList.values) _browseTabCheckbox(ref, tab),
        const SettingsGroupHeader('Artist page'),
        const SettingCheckbox(
          setting: AppSetting.artistPopularHidden,
          label: 'Hide popular songs and newest release',
        ),
        SettingsEnumDropdown<BrowseLayout>(
          width: _dropdownWidth,
          label: 'Show albums as',
          setting: AppSetting.artistAlbumLayout,
          value: artistAlbumLayoutProvider,
          options: _artistAlbumLayoutLabels,
        ),
        const SettingsGroupHeader('Look'),
        const ColorThemePicker(),
        SettingsEnumDropdown<AppFont>(
          width: _dropdownWidth,
          label: 'App font',
          setting: AppSetting.appFont,
          value: appFontProvider,
          options: _fontLabels,
        ),
        if (device.isDesktop)
          SettingsEnumDropdown<PanelStyle>(
            width: _dropdownWidth,
            label: 'Sidebar and player',
            setting: AppSetting.panelStyle,
            value: panelStyleProvider,
            options: _panelStyleLabels,
          ),
        if (device.isDesktop &&
            ref.watch(panelStyleProvider).isFloating &&
            FloatingPanels.maxRadius >= 1)
          SettingSlider(
            label: 'Corner rounding',
            setting: AppSetting.panelRadius,
            value: panelRadiusProvider,
            min: 0,
            max: FloatingPanels.maxRadius.floorToDouble(),
          ),
        if (device.isDesktop &&
            ref.watch(panelStyleProvider).isFloating &&
            AppColors.from(context).isLight)
          SettingsEnumDropdown<PanelShadow>(
            width: _dropdownWidth,
            label: 'Shadow',
            setting: AppSetting.panelShadow,
            value: panelShadowProvider,
            options: _panelShadowLabels,
          ),
        if (device.isDesktop &&
            ref.watch(panelStyleProvider) == PanelStyle.infiniteFloating)
          const SettingCheckbox(
            setting: AppSetting.panelTranslucent,
            label: 'Make panels semi-transparent',
          ),
        const SettingCheckbox(
          setting: AppSetting.artworkAccent,
          label: 'Match button colours to the current track',
        ),
        const SettingCheckbox(
          setting: AppSetting.nowPlayingHalo,
          label: 'Enable halo effect for currently playing media',
        ),
        const SettingCheckbox(
          setting: AppSetting.ratingsHidden,
          label: 'Hide song ratings',
        ),
        const SettingCheckbox(
          setting: AppSetting.qualityBadgesShown,
          label: 'Show quality badges',
        ),
        const SettingNote(
          'This will show quality badges on song rows. Keep in mind that '
          'local file quality will be shown if a local file is present. '
          'Otherwise server file quality is used.',
        ),
        if (ref.watch(holidaySeasonProvider))
          const SettingCheckbox(
            setting: AppSetting.seasonalEffects,
            label: 'Holiday touches (snow, Santa hat, snowman, greetings)',
          ),
        if (device.isMobile)
          const SettingCheckbox(
            setting: AppSetting.albumArtTint,
            label: 'Tint album pages with cover art colours',
          ),
        const SettingsGroupHeader('Live cover art'),
        const SettingCheckbox(
          setting: AppSetting.animatedCoversAlbum,
          label: 'Show on album page',
        ),
        if (!device.isDesktop)
          const SettingCheckbox(
            setting: AppSetting.animatedCoversNowPlaying,
            label: 'Show on Playing now',
          ),
        if (device.isMobile && supportsLandscapePlayer)
          const SettingCheckbox(
            setting: AppSetting.animatedCoversLandscape,
            label: 'Show in landscape mode',
          ),
        if (ref.watch(hiddenAnimatedCoversProvider).length case final hidden
            when hidden > 0)
          TextButton.icon(
            onPressed: () => ref
                .read(hiddenAnimatedCoversProvider.notifier)
                .showAll()
                .ignore(),
            style: settingsButtonStyle(),
            icon: const Icon(Icons.motion_photos_on_outlined),
            label: Text(
              hidden == 1
                  ? 'Show 1 hidden live cover'
                  : 'Show $hidden hidden live covers',
            ),
          ),
        if (TvMode.isChoosable) ...[
          const SettingsGroupHeader('TV'),
          SettingsEnumDropdown<TvModePreference>(
            width: _dropdownWidth,
            label: 'TV mode',
            setting: AppSetting.tvMode,
            value: tvModePreferenceProvider,
            options: _tvModeLabels,
          ),
          const SettingNote(
            'Auto turns it on in Plasma Bigscreen. Restart JellyBox to apply.',
          ),
        ],
      ],
    );
  }

  Widget _browseTabCheckbox(WidgetRef ref, ItemList tab) {
    final visible = ref.watch(visibleBrowseTabsProvider);
    final enabled = visible.contains(tab);
    return AppCheckbox(
      padding: const EdgeInsets.fromLTRB(9, 8, 12, 8),
      value: enabled,
      label: Text('Enable ${_browseTabLabels[tab]} tab'),
      onChanged: enabled && visible.length == 1
          ? null
          : (value) => ref
                .read(appSettingsProvider.notifier)
                .setBrowseTabVisible(tab, visible: value),
    );
  }
}

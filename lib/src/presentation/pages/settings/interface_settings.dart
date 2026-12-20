import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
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

  static Map<ItemList, String> _browseTabLabels(BuildContext context) => {
    ItemList.albums: S.of(context).albums,
    ItemList.artists: S.of(context).artists,
    ItemList.songs: S.of(context).songs,
    ItemList.playlists: S.of(context).playlists,
    ItemList.genres: S.of(context).genres,
  };

  static Map<StartPage, String> _startPageLabels(BuildContext context) => {
    StartPage.home: S.of(context).home,
    StartPage.browse: S.of(context).browse,
  };

  static const Map<String, String> _languageEndonyms = {
    'de': 'Deutsch',
    'en': 'English',
  };

  static Map<String, String> _languageLabels(BuildContext context) => {
    'system': S.of(context).system,
    for (final locale in S.delegate.supportedLocales)
      locale.toString():
          _languageEndonyms[locale.toString()] ?? locale.toString(),
  };

  static String _selectedLanguage(WidgetRef ref) {
    final value = ref.watch(appSettingsProvider)[AppSetting.appLanguage];
    final known = {
      'system',
      for (final locale in S.delegate.supportedLocales) locale.toString(),
    };
    return value is String && known.contains(value) ? value : 'system';
  }

  static const Map<AppFont, String> _fontLabels = {
    AppFont.gilroy: 'Gilroy',
    AppFont.inter: 'Inter',
    AppFont.onest: 'Onest',
    AppFont.montserrat: 'Montserrat',
    AppFont.archivo: 'Archivo',
  };

  static Map<BrowseLayout, String> _artistAlbumLayoutLabels(
    BuildContext context,
  ) => {
    BrowseLayout.cards: S.of(context).cards,
    BrowseLayout.rows: S.of(context).list,
  };

  static const _dropdownWidth = 180.0;

  static Map<TvModePreference, String> _tvModeLabels(BuildContext context) => {
    TvModePreference.auto: S.of(context).auto,
    TvModePreference.enabled: S.of(context).enabled,
    TvModePreference.disabled: S.of(context).disabled,
  };

  static Map<PanelShadow, String> _panelShadowLabels(BuildContext context) => {
    PanelShadow.none: S.of(context).none,
    PanelShadow.min: S.of(context).minimal,
    PanelShadow.normal: S.of(context).normal,
  };

  static Map<PanelStyle, String> _panelStyleLabels(BuildContext context) => {
    PanelStyle.hard: S.of(context).hardEdges,
    PanelStyle.floating: S.of(context).floating,
    PanelStyle.infiniteFloating: S.of(context).infiniteFloating,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        SettingsGroupHeader(S.of(context).navigation),
        SettingsEnumDropdown<StartPage>(
          width: _dropdownWidth,
          label: S.of(context).defaultStartPage,
          setting: AppSetting.defaultStartPage,
          value: defaultStartPageProvider,
          options: _startPageLabels(context),
        ),
        SettingsEnumDropdown<ItemList>(
          width: _dropdownWidth,
          label: S.of(context).defaultBrowseTab,
          setting: AppSetting.defaultBrowseTab,
          value: defaultBrowseTabProvider,
          options: {
            for (final tab in ref.watch(visibleBrowseTabsProvider))
              tab: _browseTabLabels(context)[tab]!,
          },
        ),
        SettingCheckbox(
          setting: AppSetting.letterRuler,
          label: S.of(context).letterRulerSetting,
        ),
        SettingsGroupHeader(S.of(context).browseTabs),
        for (final tab in ItemList.values)
          _browseTabCheckbox(context, ref, tab),
        SettingsGroupHeader(S.of(context).artistPage),
        SettingCheckbox(
          setting: AppSetting.artistPopularHidden,
          label: S.of(context).artistPopularHiddenSetting,
        ),
        SettingsEnumDropdown<BrowseLayout>(
          width: _dropdownWidth,
          label: S.of(context).showAlbumsAs,
          setting: AppSetting.artistAlbumLayout,
          value: artistAlbumLayoutProvider,
          options: _artistAlbumLayoutLabels(context),
        ),
        SettingsGroupHeader(S.of(context).look),
        SettingDropdown<String>(
          width: _dropdownWidth,
          label: S.of(context).language,
          value: _selectedLanguage(ref),
          options: _languageLabels(context),
          onChanged: (value) => ref
              .read(appSettingsProvider.notifier)
              .setValue(AppSetting.appLanguage, value),
        ),
        const ColorThemePicker(),
        SettingsEnumDropdown<AppFont>(
          width: _dropdownWidth,
          label: S.of(context).appFont,
          setting: AppSetting.appFont,
          value: appFontProvider,
          options: _fontLabels,
        ),
        if (device.isDesktop)
          SettingsEnumDropdown<PanelStyle>(
            width: _dropdownWidth,
            label: S.of(context).sidebarAndPlayer,
            setting: AppSetting.panelStyle,
            value: panelStyleProvider,
            options: _panelStyleLabels(context),
          ),
        if (device.isDesktop &&
            ref.watch(panelStyleProvider).isFloating &&
            FloatingPanels.maxRadius >= 1)
          SettingSlider(
            label: S.of(context).cornerRounding,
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
            label: S.of(context).shadow,
            setting: AppSetting.panelShadow,
            value: panelShadowProvider,
            options: _panelShadowLabels(context),
          ),
        if (device.isDesktop &&
            ref.watch(panelStyleProvider) == PanelStyle.infiniteFloating)
          SettingCheckbox(
            setting: AppSetting.panelTranslucent,
            label: S.of(context).panelTranslucentSetting,
          ),
        SettingCheckbox(
          setting: AppSetting.artworkAccent,
          label: S.of(context).artworkAccentSetting,
        ),
        SettingCheckbox(
          setting: AppSetting.nowPlayingHalo,
          label: S.of(context).nowPlayingHaloSetting,
        ),
        SettingCheckbox(
          setting: AppSetting.ratingsHidden,
          label: S.of(context).hideSongRatings,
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
          SettingCheckbox(
            setting: AppSetting.seasonalEffects,
            label: S.of(context).seasonalEffectsSetting,
          ),
        if (device.isMobile)
          SettingCheckbox(
            setting: AppSetting.albumArtTint,
            label: S.of(context).albumArtTintSetting,
          ),
        SettingsGroupHeader(S.of(context).liveCoverArt),
        SettingCheckbox(
          setting: AppSetting.animatedCoversAlbum,
          label: S.of(context).showOnAlbumPage,
        ),
        if (!device.isDesktop)
          SettingCheckbox(
            setting: AppSetting.animatedCoversNowPlaying,
            label: S.of(context).showOnPlayingNow,
          ),
        if (device.isMobile && supportsLandscapePlayer)
          SettingCheckbox(
            setting: AppSetting.animatedCoversLandscape,
            label: S.of(context).showInLandscapeMode,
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
            label: Text(S.of(context).showHiddenLiveCovers(hidden)),
          ),
        if (TvMode.isChoosable) ...[
          SettingsGroupHeader(S.of(context).tv),
          SettingsEnumDropdown<TvModePreference>(
            width: _dropdownWidth,
            label: S.of(context).tvMode,
            setting: AppSetting.tvMode,
            value: tvModePreferenceProvider,
            options: _tvModeLabels(context),
          ),
          SettingNote(S.of(context).tvModeNote),
        ],
      ],
    );
  }

  Widget _browseTabCheckbox(BuildContext context, WidgetRef ref, ItemList tab) {
    final visible = ref.watch(visibleBrowseTabsProvider);
    final enabled = visible.contains(tab);
    return AppCheckbox(
      padding: const EdgeInsets.fromLTRB(9, 8, 12, 8),
      value: enabled,
      label: Text(
        S.of(context).enableBrowseTab(_browseTabLabels(context)[tab]!),
      ),
      onChanged: enabled && visible.length == 1
          ? null
          : (value) => ref
                .read(appSettingsProvider.notifier)
                .setBrowseTabVisible(tab, visible: value),
    );
  }
}

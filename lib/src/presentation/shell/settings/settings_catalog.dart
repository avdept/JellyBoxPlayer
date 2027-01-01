import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/audio/audio_engine.dart';
import 'package:jplayer/src/core/discord/discord_presence_handler.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/core/telemetry/telemetry.dart';
import 'package:jplayer/src/core/window/close_behavior.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/settings/setting_entry.dart';
import 'package:jplayer/src/presentation/shell/settings/settings_section.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

class SettingsScope {
  const SettingsScope({
    required this.device,
    required this.cellular,
    this.skins = const {},
    this.skinId = '',
    this.landscapePlayer = false,
    this.lyricsBlur = true,
  });

  factory SettingsScope.of(
    BuildContext context,
    WidgetRef ref, {
    bool landscapePlayer = false,
    bool lyricsBlur = true,
  }) => SettingsScope(
    device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
    cellular: deviceHasCellular,
    skins: ref.watch(skinChoicesProvider),
    skinId: ref.watch(activeSkinProvider).id,
    landscapePlayer: landscapePlayer,
    lyricsBlur: lyricsBlur,
  );

  final DeviceType device;
  final bool cellular;
  final Map<String, String> skins;
  final String skinId;
  final bool landscapePlayer;
  final bool lyricsBlur;
}

Map<ItemList, String> get browseTabLabels => <ItemList, String>{
  ItemList.albums: S.current.albums,
  ItemList.artists: S.current.artists,
  ItemList.songs: S.current.songs,
  ItemList.playlists: S.current.playlists,
  ItemList.genres: S.current.genres,
};

Map<AnimationSpeed, String> get animationSpeedLabels =>
    <AnimationSpeed, String>{
      AnimationSpeed.none: S.current.none,
      AnimationSpeed.slow: S.current.slow,
      AnimationSpeed.medium: S.current.medium,
      AnimationSpeed.fast: S.current.fast,
    };

Map<KeepScreenOn, String> get keepScreenOnLabels => <KeepScreenOn, String>{
  KeepScreenOn.never: S.current.never,
  KeepScreenOn.charging: S.current.whileCharging,
  KeepScreenOn.always: S.current.always,
};

Map<StreamQuality, String> get _streamQualityLabels => <StreamQuality, String>{
  StreamQuality.original: S.current.original,
  StreamQuality.kbps320: S.current.kbpsLabel(320),
  StreamQuality.kbps256: S.current.kbpsLabel(256),
  StreamQuality.kbps192: S.current.kbpsLabel(192),
  StreamQuality.kbps128: S.current.kbpsLabel(128),
  StreamQuality.kbps96: S.current.kbpsLabel(96),
  StreamQuality.kbps64: S.current.kbpsLabel(64),
};

ToggleEntry settingToggle(
  Watch watch,
  AppSetting setting,
  String label, {
  VoidCallback? onEnabled,
}) => ToggleEntry(
  label: label,
  value: watch(settingProvider(setting)),
  onChanged: (ref, value) {
    ref.read(appSettingsProvider.notifier).setEnabled(setting, value: value);
    if (value) onEnabled?.call();
  },
);

ChoiceEntry<T> settingChoice<T extends Enum>(
  Watch watch,
  String label,
  AppSetting setting,
  ProviderListenable<T> value,
  Map<T, String> options, {
  ActionEntry? action,
}) => ChoiceEntry<T>(
  label: label,
  value: watch(value),
  options: options,
  action: action,
  onPicked: (ref, picked) =>
      ref.read(appSettingsProvider.notifier).setValue(setting, picked.name),
);

RangeEntry settingRange(
  Watch watch,
  String label,
  AppSetting setting,
  ProviderListenable<double> value, {
  required double min,
  required double max,
  double step = 1,
  String suffix = '',
}) => RangeEntry(
  label: label,
  value: watch(value),
  min: min,
  max: max,
  step: step,
  suffix: suffix,
  onChanged: (ref, value) =>
      ref.read(appSettingsProvider.notifier).setNumber(setting, value),
);

List<SettingEntry> settingsCatalog(
  Watch watch,
  SettingsSection section,
  SettingsScope scope,
) => switch (section) {
  SettingsSection.general => _general(watch),
  SettingsSection.servers => _servers(watch, scope),
  SettingsSection.connection => _connection(watch, scope),
  SettingsSection.home => _home(watch),
  SettingsSection.interface => _interface(watch, scope),
  SettingsSection.player => _player(watch, scope),
  SettingsSection.integrations => _integrations(watch),
  SettingsSection.support => const [CustomEntry(SettingSlot.support)],
  SettingsSection.about => _about(watch),
};

const _languageEndonyms = <String, String>{
  'de': 'Deutsch',
  'en': 'English',
  'fr': 'Français',
};

String _selectedLanguage(Watch watch) {
  final value = watch(appSettingsProvider)[AppSetting.appLanguage];
  final known = {
    'system',
    for (final locale in S.delegate.supportedLocales) locale.toString(),
  };
  return value is String && known.contains(value) ? value : 'system';
}

List<SettingEntry> _general(Watch watch) => [
  ChoiceEntry<String>(
    label: S.current.language,
    value: _selectedLanguage(watch),
    options: {
      'system': S.current.system,
      for (final locale in S.delegate.supportedLocales)
        locale.toString():
            _languageEndonyms[locale.toString()] ?? locale.toString(),
    },
    onPicked: (ref, value) => ref
        .read(appSettingsProvider.notifier)
        .setValue(AppSetting.appLanguage, value),
  ),
  if (CloseBehavior.supported) ...[
    SettingsHeader(S.current.window),
    settingChoice(
      watch,
      S.current.onClose,
      AppSetting.closeAction,
      closeActionProvider,
      {
        CloseAction.close: S.current.close,
        CloseAction.hideToTray: S.current.hideToTray,
        CloseAction.minimize: S.current.minimize,
      },
    ),
  ],
  SettingsHeader(S.current.casting),
  settingToggle(
    watch,
    AppSetting.manualDlnaDevices,
    S.current.manualDlnaDevicesSetting,
  ),
  SettingsNote(
    S.current.manualDlnaDevicesNote,
  ),
];

List<SettingEntry> _servers(Watch watch, SettingsScope scope) => [
  SettingsHeader(S.current.accounts),
  const CustomEntry(SettingSlot.serverAccounts),
  settingToggle(watch, AppSetting.multiUser, S.current.multiUserSetting),
  if (watch(settingProvider(AppSetting.multiUser))) ...[
    settingToggle(
      watch,
      AppSetting.loginToLastProfile,
      S.current.loginToLastProfile,
    ),
    ActionEntry(
      id: SettingAction.whoIsListening,
      label: S.current.whosListening,
      run: (context, ref) async {
        context.go(Routes.profiles.path);
        return null;
      },
    ),
  ],
  SettingsHeader(S.current.addresses),
  const CustomEntry(SettingSlot.serverAddresses),
  SettingsHeader(S.current.libraries),
  settingToggle(
    watch,
    AppSetting.allLibrariesChoice,
    S.current.allLibrariesChoiceSetting,
  ),
  if (watch(serverCapabilitiesProvider.select((c) => c.multiLibrarySelection)))
    settingToggle(
      watch,
      AppSetting.multiLibrarySelection,
      S.current.multiLibrarySelectionSetting,
    ),
  if (!scope.device.isDesktop)
    ActionEntry(
      id: SettingAction.logOut,
      label: watch(accountsProvider).length > 1
          ? S.current.logOutOfAllServers
          : S.current.logOut,
      run: (context, ref) async {
        await ref.read(authProvider.notifier).logout();
        return null;
      },
    ),
];

List<SettingEntry> _connection(Watch watch, SettingsScope scope) => [
  if (watch(cloudAvailableProvider)) ...[
    const SettingsHeader('Jellybox Link'),
    const CustomEntry(SettingSlot.linkAccount),
    const CustomEntry(SettingSlot.deviceName),
    if (watch(cloudProvider).account == null)
      settingToggle(
        watch,
        AppSetting.hideContinuityInCastPicker,
        S.current.hideContinuityInCastPickerSetting,
      ),
    if (!scope.device.isDesktop)
      settingToggle(
        watch,
        AppSetting.carTakesQueue,
        S.current.carTakesQueueSetting,
      ),
  ],
  SettingsHeader(S.current.network),
  settingToggle(
    watch,
    AppSetting.offlineModeToggle,
    S.current.offlineModeToggleSetting,
  ),
  SettingsNote(
    S.current.offlineModeToggleNote,
  ),
  settingChoice(
    watch,
    scope.cellular
        ? S.current.streamingQualityOnWifi
        : S.current.streamingQuality,
    AppSetting.streamQualityWifi,
    streamQualityWifiProvider,
    _streamQualityLabels,
  ),
  if (scope.cellular)
    settingChoice(
      watch,
      S.current.streamingQualityOnCellular,
      AppSetting.streamQualityCellular,
      streamQualityCellularProvider,
      _streamQualityLabels,
    ),
  SettingsNote(
    S.current.streamingQualityLimitNote,
  ),
  settingChoice(
    watch,
    S.current.conversionFormat,
    AppSetting.transcodeCodec,
    transcodeCodecProvider,
    {
      TranscodeCodec.automatic: S.current.automatic,
      TranscodeCodec.opus: 'Opus',
    },
  ),
  SettingsNote(
    Platform.isIOS || Platform.isMacOS
        ? S.current.conversionFormatNoteApple
        : S.current.conversionFormatNote,
  ),
  SettingsHeader(S.current.cache),
  settingChoice(
    watch,
    S.current.cacheLimit,
    AppSetting.forwardCacheLimit,
    forwardCacheLimitProvider,
    {
      ForwardCacheLimit.off: S.current.off,
      ForwardCacheLimit.mb500: S.current.megabytesLabel(500),
      ForwardCacheLimit.gb1: S.current.gigabytesLabel(1),
      ForwardCacheLimit.gb2: S.current.gigabytesLabel(2),
      ForwardCacheLimit.gb4: S.current.gigabytesLabel(4),
      ForwardCacheLimit.gb8: S.current.gigabytesLabel(8),
    },
    action: ActionEntry(
      id: SettingAction.purgeCache,
      label: S.current.emptyCache,
      confirm: (
        title: S.current.emptyCacheQuestion,
        message: S.current.emptyCacheWarning,
      ),
      run: (context, ref) async {
        await ref.read(forwardCacheProvider.notifier).purge();
        return S.current.cacheEmptied;
      },
    ),
  ),
  if (watch(forwardCacheLimitProvider).isEnabled)
    settingChoice(
      watch,
      S.current.cacheAhead,
      AppSetting.forwardCacheWindow,
      forwardCacheWindowProvider,
      {
        ForwardCacheWindow.min10: S.current.minutesAbbreviated(10),
        ForwardCacheWindow.min15: S.current.minutesAbbreviated(15),
        ForwardCacheWindow.min30: S.current.minutesAbbreviated(30),
        ForwardCacheWindow.min45: S.current.minutesAbbreviated(45),
        ForwardCacheWindow.min60: S.current.minutesAbbreviated(60),
      },
    ),
  ActionEntry(
    id: SettingAction.clearImageCache,
    label: S.current.clearImageCache,
    confirm: (
      title: S.current.clearImageCacheQuestion,
      message: S.current.clearImageCacheWarning,
    ),
    run: (context, ref) async {
      await ArtworkCache.instance.emptyCache();
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
      return S.current.imageCacheCleared;
    },
  ),
  SettingsHeader(S.current.downloads),
  if (Platform.isAndroid) const CustomEntry(SettingSlot.downloadLocation),
  settingChoice(
    watch,
    S.current.downloadQuality,
    AppSetting.downloadQuality,
    downloadQualityProvider,
    _streamQualityLabels,
  ),
  SettingsNote(
    S.current.downloadQualityNote,
  ),
  if (scope.cellular) ...[
    settingToggle(
      watch,
      AppSetting.downloadSyncOnCellular,
      S.current.downloadSyncOnCellularSetting,
    ),
    SettingsNote(
      S.current.downloadSyncNote,
    ),
  ],
  SettingsHeader(S.current.sync),
  settingChoice(
    watch,
    S.current.contentUpdateInterval,
    AppSetting.contentUpdateInterval,
    contentUpdateIntervalProvider,
    {
      ContentUpdateInterval.min1: S.current.minutesCount(1),
      ContentUpdateInterval.min5: S.current.minutesCount(5),
      ContentUpdateInterval.min15: S.current.minutesCount(15),
      ContentUpdateInterval.min30: S.current.minutesCount(30),
      ContentUpdateInterval.never: S.current.never,
    },
    action: ActionEntry(
      id: SettingAction.refreshContent,
      label: S.current.refreshNow,
      run: (context, ref) async {
        ref.read(homeActionsProvider).refreshSections();
        return S.current.homePageRefreshed;
      },
    ),
  ),
  SettingsNote(
    S.current.contentUpdateIntervalNote,
  ),
];

List<SettingEntry> _home(Watch watch) => [
  SettingsHeader(S.current.rows),
  settingToggle(
    watch,
    AppSetting.generatedPlaylistsDisabled,
    S.current.disableAutoGeneratedPlaylists,
  ),
  settingToggle(watch, AppSetting.favouritesHidden, S.current.hideFavourites),
  settingToggle(
    watch,
    AppSetting.recentlyPlayedHidden,
    S.current.hideRecentlyPlayed,
  ),
  SettingsHeader(S.current.recentReleases),
  settingToggle(
    watch,
    AppSetting.recentReleasesHidden,
    S.current.hideRecentReleases,
  ),
  SettingsNote(
    S.current.recentReleasesNote,
  ),
  settingToggle(
    watch,
    AppSetting.recentReleasesTinted,
    S.current.recentReleasesTintedSetting,
  ),
  SettingsHeader(S.current.moods),
  SettingsNote(S.current.moodsNote),
  settingToggle(
    watch,
    AppSetting.moodsWithPlaylists,
    S.current.showMoodsUnderPlaylists,
  ),
  settingToggle(
    watch,
    AppSetting.moodCoversAuto,
    S.current.generateMoodCovers,
  ),
  SettingsHeader(S.current.pins),
  settingToggle(watch, AppSetting.pinsEnabled, S.current.enablePins),
  settingChoice(
    watch,
    S.current.pinsLongevity,
    AppSetting.pinLongevity,
    pinLongevityProvider,
    {
      PinLongevity.days7: S.current.daysCount(7),
      PinLongevity.days14: S.current.daysCount(14),
      PinLongevity.days30: S.current.daysCount(30),
      PinLongevity.infinite: S.current.infinite,
    },
  ),
  SettingsNote(S.current.pinsLongevityNote),
];

List<SettingEntry> _interface(Watch watch, SettingsScope scope) {
  final visibleTabs = watch(visibleBrowseTabsProvider);
  final hiddenCovers = watch(hiddenAnimatedCoversProvider).length;
  return [
    SettingsHeader(S.current.navigation),
    settingChoice(
      watch,
      S.current.defaultStartPage,
      AppSetting.defaultStartPage,
      defaultStartPageProvider,
      {StartPage.home: S.current.home, StartPage.browse: S.current.browse},
    ),
    settingChoice(
      watch,
      S.current.defaultBrowseTab,
      AppSetting.defaultBrowseTab,
      defaultBrowseTabProvider,
      {for (final tab in visibleTabs) tab: browseTabLabels[tab]!},
    ),
    settingToggle(
      watch,
      AppSetting.letterRuler,
      S.current.letterRulerSetting,
    ),
    SettingsHeader(S.current.browseTabs),
    for (final tab in ItemList.values)
      ToggleEntry(
        label: S.current.enableBrowseTab(browseTabLabels[tab]!),
        value: visibleTabs.contains(tab),
        onChanged: visibleTabs.contains(tab) && visibleTabs.length == 1
            ? null
            : (ref, value) => ref
                  .read(appSettingsProvider.notifier)
                  .setBrowseTabVisible(tab, visible: value),
        disabledReason: S.current.oneTabMustStayOn,
      ),
    SettingsHeader(S.current.artistPage),
    settingToggle(
      watch,
      AppSetting.artistPopularHidden,
      S.current.artistPopularHiddenSetting,
    ),
    settingChoice(
      watch,
      S.current.showAlbumsAs,
      AppSetting.artistAlbumLayout,
      artistAlbumLayoutProvider,
      {BrowseLayout.cards: S.current.cards, BrowseLayout.rows: S.current.list},
    ),
    SettingsHeader(S.current.look),
    if (scope.skins.length > 1)
      ChoiceEntry<String>(
        label: S.current.skin,
        value: scope.skinId,
        options: scope.skins,
        onPicked: (ref, id) => ref
            .read(appSettingsProvider.notifier)
            .setValue(AppSetting.uiSkin, id),
      ),
    const CustomEntry(SettingSlot.skinLook),
    settingToggle(watch, AppSetting.ratingsHidden, S.current.hideSongRatings),
    settingToggle(
      watch,
      AppSetting.qualityBadgesShown,
      S.current.showQualityBadges,
    ),
    SettingsNote(S.current.showQualityBadgesNote),
    if (scope.device.isDesktop && supportsWindowFullscreen) ...[
      settingChoice(
        watch,
        S.current.progressBarUpdateFrequency,
        AppSetting.progressBarFrequency,
        progressBarFrequencyProvider,
        {
          ProgressBarFrequency.live: S.current.progressBarLive,
          ProgressBarFrequency.medium: S.current.progressBarMedium,
          ProgressBarFrequency.infrequent: S.current.progressBarInfrequent,
        },
      ),
      SettingsNote(S.current.progressBarUpdateFrequencyNote),
    ],
    SettingsHeader(S.current.liveCoverArt),
    settingToggle(
      watch,
      AppSetting.animatedCoversAlbum,
      S.current.showOnAlbumPage,
    ),
    if (!scope.device.isDesktop)
      settingToggle(
        watch,
        AppSetting.animatedCoversNowPlaying,
        S.current.showOnPlayingNow,
      ),
    if (scope.device.isMobile && scope.landscapePlayer)
      settingToggle(
        watch,
        AppSetting.animatedCoversLandscape,
        S.current.showInLandscapeMode,
      ),
    if (hiddenCovers > 0)
      ActionEntry(
        id: SettingAction.showHiddenCovers,
        label: hiddenCovers == 1
            ? S.current.showHiddenLiveCovers(1)
            : S.current.showHiddenLiveCovers(hiddenCovers),
        run: (context, ref) async {
          await ref.read(hiddenAnimatedCoversProvider.notifier).showAll();
          return null;
        },
      ),
    if (TvMode.isChoosable) ...[
      SettingsHeader(S.current.tv),
      settingChoice(
        watch,
        S.current.tvMode,
        AppSetting.tvMode,
        tvModePreferenceProvider,
        {
          TvModePreference.auto: S.current.auto,
          TvModePreference.enabled: S.current.enabled,
          TvModePreference.disabled: S.current.disabled,
        },
      ),
      SettingsNote(
        S.current.tvModeNote,
      ),
    ],
  ];
}

List<SettingEntry> _player(Watch watch, SettingsScope scope) => [
  SettingsHeader(S.current.playback),
  settingToggle(watch, AppSetting.infinitePlayback, S.current.infinitePlayback),
  SettingsNote(
    S.current.infinitePlaybackNote,
  ),
  settingChoice(
    watch,
    S.current.volumeNormalization,
    AppSetting.volumeNormalization,
    volumeNormalizationProvider,
    {
      VolumeNormalization.off: S.current.off,
      VolumeNormalization.track: S.current.perSong,
      VolumeNormalization.album: S.current.perAlbum,
    },
  ),
  SettingsNote(
    S.current.volumeNormalizationNote,
  ),
  settingChoice(
    watch,
    S.current.artistOnAlbums,
    AppSetting.artistDisplay,
    artistDisplayProvider,
    {
      ArtistDisplay.artist: S.current.trackArtists,
      ArtistDisplay.albumArtist: S.current.albumArtistField,
    },
  ),
  if (AudioEngine.isChoosable)
    settingChoice(
      watch,
      S.current.audioPlayer,
      AppSetting.audioEngine,
      audioEngineProvider,
      {
        AudioEngine.system: S.current.system,
        AudioEngine.mpv: 'mpv',
      },
    ),
  const CustomEntry(SettingSlot.skinPlayer),
  SettingsHeader(S.current.lyrics),
  settingChoice(
    watch,
    S.current.lyricsTextAlignment,
    AppSetting.lyricsAlignment,
    lyricsAlignmentProvider,
    {
      LyricsAlignment.left: S.current.left,
      LyricsAlignment.center: S.current.middle,
      LyricsAlignment.right: S.current.right,
    },
  ),
  settingRange(
    watch,
    S.current.lyricsTextSize,
    AppSetting.lyricsTextSize,
    lyricsTextSizeProvider,
    min: lyricsTextSizeMin,
    max: lyricsTextSizeMax,
    step: 10,
    suffix: '%',
  ),
  if (scope.lyricsBlur)
    settingChoice(
      watch,
      S.current.lyricsBlur,
      AppSetting.lyricsBlur,
      lyricsBlurProvider,
      {
        LyricsBlur.off: S.current.disabled,
        LyricsBlur.medium: S.current.medium,
        LyricsBlur.hard: S.current.hard,
      },
    ),
  settingToggle(
    watch,
    AppSetting.lrclibLyrics,
    S.current.lrclibLyricsSetting,
  ),
  SettingsNote(
    S.current.lrclibLyricsNote,
  ),
];

List<SettingEntry> _integrations(Watch watch) {
  final catalog = watch(installedCatalogSourcesProvider).firstOrNull;
  return [
    const SettingsHeader('JellyBox Companion'),
    const CustomEntry(SettingSlot.companion),
    const SettingsHeader('ListenBrainz'),
    const CustomEntry(SettingSlot.listenBrainz),
    const SettingsHeader('Last.fm'),
    const CustomEntry(SettingSlot.lastFm),
    const SettingsHeader('Koito'),
    const CustomEntry(SettingSlot.koito),
    const SettingsHeader('Rocksky'),
    const CustomEntry(SettingSlot.rocksky),
    if (supportsDiscordPresence) ...[
      const SettingsHeader('Discord'),
      settingToggle(
        watch,
        AppSetting.discordRichPresence,
        S.current.discordPresenceSetting,
        onEnabled: () => Telemetry.integrationConnected('discord'),
      ),
      if (watch(settingProvider(AppSetting.discordRichPresence))) ...[
        settingToggle(
          watch,
          AppSetting.discordAlbumArt,
          S.current.discordAlbumArtSetting,
        ),
        SettingsNote(
          S.current.discordAlbumArtNote,
        ),
      ],
    ],
    const SettingsHeader('fanart.tv'),
    settingToggle(
      watch,
      AppSetting.fanartArtistBackgrounds,
      S.current.fanartArtistBackgroundsSetting,
    ),
    if (watch(settingProvider(AppSetting.fanartArtistBackgrounds)))
      const CustomEntry(SettingSlot.fanart),
    if (watch(lidarrAvailableProvider)) ...[
      const SettingsHeader('Lidarr'),
      const CustomEntry(SettingSlot.lidarr),
      settingToggle(
        watch,
        AppSetting.lidarrHideAddButton,
        S.current.lidarrHideAddButtonSetting,
      ),
    ],
    if (catalog != null) ...[
      SettingsHeader(S.current.discover),
      settingToggle(
        watch,
        AppSetting.catalogDiscovery,
        S.current.discoverMusicOn(catalog.brand.name),
      ),
      SettingsNote(catalog.brand.description),
    ],
  ];
}

List<SettingEntry> _about(Watch watch) => [
  SettingsHeader(S.current.privacy),
  settingToggle(
    watch,
    AppSetting.telemetryOptOut,
    S.current.telemetryOptOutSetting,
  ),
  SettingsNote(
    S.current.telemetryNote,
  ),
  SettingsHeader(S.current.app),
  const CustomEntry(SettingSlot.changelog),
  if (kDebugMode) ...[
    ActionEntry(
      id: SettingAction.palette,
      label: 'Palette settings',
      run: (context, ref) async {
        context.open(const PaletteDestination());
        return null;
      },
    ),
    ActionEntry(
      id: SettingAction.queueCache,
      label: S.current.queueCache,
      run: (context, ref) async {
        context.open(const QueueCacheDestination());
        return null;
      },
    ),
  ],
  const CustomEntry(SettingSlot.version),
];

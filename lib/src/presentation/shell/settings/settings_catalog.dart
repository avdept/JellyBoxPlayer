import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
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
  });

  factory SettingsScope.of(
    BuildContext context,
    WidgetRef ref, {
    bool landscapePlayer = false,
  }) => SettingsScope(
    device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
    cellular: deviceHasCellular,
    skins: ref.watch(skinChoicesProvider),
    skinId: ref.watch(activeSkinProvider).id,
    landscapePlayer: landscapePlayer,
  );

  final DeviceType device;
  final bool cellular;
  final Map<String, String> skins;
  final String skinId;
  final bool landscapePlayer;
}

const browseTabLabels = <ItemList, String>{
  ItemList.albums: 'Albums',
  ItemList.artists: 'Artists',
  ItemList.songs: 'Songs',
  ItemList.playlists: 'Playlists',
  ItemList.genres: 'Genres',
};

const animationSpeedLabels = <AnimationSpeed, String>{
  AnimationSpeed.none: 'None',
  AnimationSpeed.slow: 'Slow',
  AnimationSpeed.medium: 'Medium',
  AnimationSpeed.fast: 'Fast',
};

const keepScreenOnLabels = <KeepScreenOn, String>{
  KeepScreenOn.never: 'Never',
  KeepScreenOn.charging: 'While charging',
  KeepScreenOn.always: 'Always',
};

const _streamQualityLabels = <StreamQuality, String>{
  StreamQuality.original: 'Original',
  StreamQuality.kbps320: '320 kbps',
  StreamQuality.kbps256: '256 kbps',
  StreamQuality.kbps192: '192 kbps',
  StreamQuality.kbps128: '128 kbps',
  StreamQuality.kbps96: '96 kbps',
  StreamQuality.kbps64: '64 kbps',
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
  SettingsSection.player => _player(watch),
  SettingsSection.integrations => _integrations(watch),
  SettingsSection.support => const [CustomEntry(SettingSlot.support)],
  SettingsSection.about => _about(watch),
};

List<SettingEntry> _general(Watch watch) => [
  if (CloseBehavior.supported) ...[
    const SettingsHeader('Window'),
    settingChoice(
      watch,
      'On close',
      AppSetting.closeAction,
      closeActionProvider,
      const {
        CloseAction.close: 'Close',
        CloseAction.hideToTray: 'Hide to tray',
        CloseAction.hide: 'Hide',
        CloseAction.minimize: 'Minimize',
      },
    ),
  ],
  const SettingsHeader('Casting'),
  settingToggle(
    watch,
    AppSetting.manualDlnaDevices,
    'Allow adding DLNA devices via direct URL',
  ),
  const SettingsNote(
    'Adds an option to the cast picker to add a DLNA device by its '
    'address, for networks where devices are not found automatically, '
    'such as Tailscale or another VPN.',
  ),
];

List<SettingEntry> _servers(Watch watch, SettingsScope scope) => [
  const SettingsHeader('Accounts'),
  const CustomEntry(SettingSlot.serverAccounts),
  settingToggle(watch, AppSetting.multiUser, 'Enable multi-user usage'),
  if (watch(settingProvider(AppSetting.multiUser))) ...[
    settingToggle(
      watch,
      AppSetting.loginToLastProfile,
      'Login to last profile',
    ),
    ActionEntry(
      id: SettingAction.whoIsListening,
      label: "Who's listening?",
      run: (context, ref) async {
        context.go(Routes.profiles.path);
        return null;
      },
    ),
  ],
  const SettingsHeader('Addresses'),
  const CustomEntry(SettingSlot.serverAddresses),
  const SettingsHeader('Libraries'),
  settingToggle(
    watch,
    AppSetting.allLibrariesChoice,
    'Show "All libraries" in library selector',
  ),
  if (watch(serverCapabilitiesProvider.select((c) => c.multiLibrarySelection)))
    settingToggle(
      watch,
      AppSetting.multiLibrarySelection,
      'Allow multi-library selection',
    ),
  if (!scope.device.isDesktop)
    ActionEntry(
      id: SettingAction.logOut,
      label: watch(accountsProvider).length > 1
          ? 'Log out of all servers'
          : 'Log out',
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
        'Hide continuity from cast selector',
      ),
    if (!scope.device.isDesktop)
      settingToggle(
        watch,
        AppSetting.carTakesQueue,
        "Continue the other device's queue here when the car connects",
      ),
  ],
  const SettingsHeader('Network'),
  settingToggle(
    watch,
    AppSetting.offlineModeToggle,
    'Show offline mode toggle',
  ),
  const SettingsNote(
    'Adds a button on the home page that stops all '
    'streaming, downloads and caching. Only downloaded '
    'songs play while it is on.',
  ),
  settingChoice(
    watch,
    scope.cellular ? 'Streaming quality on Wi-Fi' : 'Streaming quality',
    AppSetting.streamQualityWifi,
    streamQualityWifiProvider,
    _streamQualityLabels,
  ),
  if (scope.cellular)
    settingChoice(
      watch,
      'Streaming quality on cellular',
      AppSetting.streamQualityCellular,
      streamQualityCellularProvider,
      _streamQualityLabels,
    ),
  const SettingsNote(
    'Songs above the limit are converted by your server. '
    'Changes apply from the next song.',
  ),
  settingChoice(
    watch,
    'Conversion format',
    AppSetting.transcodeCodec,
    transcodeCodecProvider,
    const {
      TranscodeCodec.automatic: 'Automatic',
      TranscodeCodec.opus: 'Opus',
    },
  ),
  SettingsNote(
    Platform.isIOS || Platform.isMacOS
        ? 'Format your server converts downloaded and cached songs '
              'to. Opus sounds better than AAC or MP3 at the same '
              'bitrate. Streaming stays AAC on this device, at 1.5x the '
              'bitrate to make up for it.'
        : 'Format your server converts songs to, for streaming and '
              'downloads. Opus sounds better than AAC or MP3 at the '
              'same bitrate. Songs that need to stay lossless are not '
              'affected.',
  ),
  const SettingsHeader('Cache'),
  settingChoice(
    watch,
    'Cache limit',
    AppSetting.forwardCacheLimit,
    forwardCacheLimitProvider,
    const {
      ForwardCacheLimit.off: 'Off',
      ForwardCacheLimit.mb500: '500 MB',
      ForwardCacheLimit.gb1: '1 GB',
      ForwardCacheLimit.gb2: '2 GB',
      ForwardCacheLimit.gb4: '4 GB',
      ForwardCacheLimit.gb8: '8 GB',
    },
    action: ActionEntry(
      id: SettingAction.purgeCache,
      label: 'Empty cache',
      confirm: (
        title: 'Empty the cache?',
        message: 'Tracks cached ahead for offline playback will be deleted.',
      ),
      run: (context, ref) async {
        await ref.read(forwardCacheProvider.notifier).purge();
        return 'Cache emptied';
      },
    ),
  ),
  if (watch(forwardCacheLimitProvider).isEnabled)
    settingChoice(
      watch,
      'Cache ahead',
      AppSetting.forwardCacheWindow,
      forwardCacheWindowProvider,
      const {
        ForwardCacheWindow.min10: '10 min',
        ForwardCacheWindow.min15: '15 min',
        ForwardCacheWindow.min30: '30 min',
        ForwardCacheWindow.min45: '45 min',
        ForwardCacheWindow.min60: '60 min',
      },
    ),
  ActionEntry(
    id: SettingAction.clearImageCache,
    label: 'Clear image cache',
    confirm: (
      title: 'Clear the image cache?',
      message:
          'Artwork will be downloaded again from your server as you browse.',
    ),
    run: (context, ref) async {
      await ArtworkCache.instance.emptyCache();
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
      return 'Image cache cleared';
    },
  ),
  const SettingsHeader('Downloads'),
  if (Platform.isAndroid) const CustomEntry(SettingSlot.downloadLocation),
  settingChoice(
    watch,
    'Download quality',
    AppSetting.downloadQuality,
    downloadQualityProvider,
    _streamQualityLabels,
  ),
  const SettingsNote(
    'Songs above the limit are converted by your server '
    'before they are saved. Applies to new downloads only.',
  ),
  if (scope.cellular) ...[
    settingToggle(
      watch,
      AppSetting.downloadSyncOnCellular,
      'Update downloaded playlists on cellular',
    ),
    const SettingsNote(
      'Downloaded playlists follow your server: new songs '
      'are downloaded and removed songs are deleted. '
      'Otherwise this only happens on Wi-Fi.',
    ),
  ],
  const SettingsHeader('Sync'),
  settingChoice(
    watch,
    'Content update interval',
    AppSetting.contentUpdateInterval,
    contentUpdateIntervalProvider,
    const {
      ContentUpdateInterval.min1: '1 minute',
      ContentUpdateInterval.min5: '5 minutes',
      ContentUpdateInterval.min15: '15 minutes',
      ContentUpdateInterval.min30: '30 minutes',
      ContentUpdateInterval.never: 'Never',
    },
    action: ActionEntry(
      id: SettingAction.refreshContent,
      label: 'Refresh now',
      run: (context, ref) async {
        ref.read(homeActionsProvider).refreshSections();
        return 'Home page refreshed';
      },
    ),
  ),
  const SettingsNote(
    'How often the home page refreshes and downloaded '
    'playlists check your server for changes.',
  ),
];

List<SettingEntry> _home(Watch watch) => [
  const SettingsHeader('Rows'),
  settingToggle(
    watch,
    AppSetting.generatedPlaylistsDisabled,
    'Disable auto-generated playlists',
  ),
  settingToggle(watch, AppSetting.favouritesHidden, 'Hide favourites'),
  settingToggle(
    watch,
    AppSetting.recentlyPlayedHidden,
    'Hide recently played',
  ),
  const SettingsHeader('Recent releases'),
  settingToggle(
    watch,
    AppSetting.recentReleasesHidden,
    'Hide recent releases',
  ),
  const SettingsNote(
    'Albums ordered by release year, so new music stays visible '
    'when older albums are added to the library.',
  ),
  settingToggle(
    watch,
    AppSetting.recentReleasesTinted,
    'Colour cards from cover art',
  ),
  const SettingsHeader('Pins'),
  settingToggle(watch, AppSetting.pinsEnabled, 'Enable pins'),
  settingChoice(
    watch,
    'Pins longevity',
    AppSetting.pinLongevity,
    pinLongevityProvider,
    const {
      PinLongevity.days7: '7 days',
      PinLongevity.days14: '14 days',
      PinLongevity.days30: '30 days',
      PinLongevity.infinite: 'Infinite',
    },
  ),
  const SettingsNote('Auto expire pins to keep it always fresh.'),
];

List<SettingEntry> _interface(Watch watch, SettingsScope scope) {
  final visibleTabs = watch(visibleBrowseTabsProvider);
  final hiddenCovers = watch(hiddenAnimatedCoversProvider).length;
  return [
    const SettingsHeader('Navigation'),
    settingChoice(
      watch,
      'Default start page',
      AppSetting.defaultStartPage,
      defaultStartPageProvider,
      const {StartPage.home: 'Home', StartPage.browse: 'Browse'},
    ),
    settingChoice(
      watch,
      'Default browse tab',
      AppSetting.defaultBrowseTab,
      defaultBrowseTabProvider,
      {for (final tab in visibleTabs) tab: browseTabLabels[tab]!},
    ),
    settingToggle(
      watch,
      AppSetting.letterRuler,
      'Show A–Z index on browse lists sorted by name',
    ),
    const SettingsHeader('Browse tabs'),
    for (final tab in ItemList.values)
      ToggleEntry(
        label: 'Enable ${browseTabLabels[tab]} tab',
        value: visibleTabs.contains(tab),
        onChanged: visibleTabs.contains(tab) && visibleTabs.length == 1
            ? null
            : (ref, value) => ref
                  .read(appSettingsProvider.notifier)
                  .setBrowseTabVisible(tab, visible: value),
      ),
    const SettingsHeader('Artist page'),
    settingToggle(
      watch,
      AppSetting.artistPopularHidden,
      'Hide popular songs and newest release',
    ),
    settingChoice(
      watch,
      'Show albums as',
      AppSetting.artistAlbumLayout,
      artistAlbumLayoutProvider,
      const {BrowseLayout.cards: 'Cards', BrowseLayout.rows: 'List'},
    ),
    const SettingsHeader('Look'),
    if (scope.skins.length > 1)
      ChoiceEntry<String>(
        label: 'Skin',
        value: scope.skinId,
        options: scope.skins,
        onPicked: (ref, id) => ref
            .read(appSettingsProvider.notifier)
            .setValue(AppSetting.uiSkin, id),
      ),
    const CustomEntry(SettingSlot.skinLook),
    settingToggle(watch, AppSetting.ratingsHidden, 'Hide song ratings'),
    const SettingsHeader('Live cover art'),
    settingToggle(
      watch,
      AppSetting.animatedCoversAlbum,
      'Show on album page',
    ),
    if (!scope.device.isDesktop)
      settingToggle(
        watch,
        AppSetting.animatedCoversNowPlaying,
        'Show on Playing now',
      ),
    if (scope.device.isMobile && scope.landscapePlayer)
      settingToggle(
        watch,
        AppSetting.animatedCoversLandscape,
        'Show in landscape mode',
      ),
    if (hiddenCovers > 0)
      ActionEntry(
        id: SettingAction.showHiddenCovers,
        label: hiddenCovers == 1
            ? 'Show 1 hidden live cover'
            : 'Show $hiddenCovers hidden live covers',
        run: (context, ref) async {
          await ref.read(hiddenAnimatedCoversProvider.notifier).showAll();
          return null;
        },
      ),
    if (TvMode.isChoosable) ...[
      const SettingsHeader('TV'),
      settingChoice(
        watch,
        'TV mode',
        AppSetting.tvMode,
        tvModePreferenceProvider,
        const {
          TvModePreference.auto: 'Auto',
          TvModePreference.enabled: 'Enabled',
          TvModePreference.disabled: 'Disabled',
        },
      ),
      const SettingsNote(
        'Auto turns it on in Plasma Bigscreen. Restart JellyBox to apply.',
      ),
    ],
  ];
}

List<SettingEntry> _player(Watch watch) => [
  const SettingsHeader('Playback'),
  settingToggle(watch, AppSetting.infinitePlayback, 'Infinite playback'),
  const SettingsNote(
    'When the queue is about to end, adds songs similar to what '
    'you have been playing. Paused while repeat is on.',
  ),
  settingChoice(
    watch,
    'Volume normalization',
    AppSetting.volumeNormalization,
    volumeNormalizationProvider,
    const {
      VolumeNormalization.off: 'Off',
      VolumeNormalization.track: 'Per song',
      VolumeNormalization.album: 'Per album',
    },
  ),
  const SettingsNote(
    'Turns loud songs down so everything plays at a similar volume. '
    'Uses the loudness your server measured: Jellyfin 10.9 or newer, '
    'or ReplayGain tags on Navidrome. Per album keeps the volume '
    'differences inside an album. This device only, not when casting.',
  ),
  const CustomEntry(SettingSlot.skinPlayer),
  const SettingsHeader('Lyrics'),
  settingChoice(
    watch,
    'Lyrics text alignment',
    AppSetting.lyricsAlignment,
    lyricsAlignmentProvider,
    const {
      LyricsAlignment.left: 'Left',
      LyricsAlignment.center: 'Middle',
      LyricsAlignment.right: 'Right',
    },
  ),
  settingRange(
    watch,
    'Lyrics text size',
    AppSetting.lyricsTextSize,
    lyricsTextSizeProvider,
    min: lyricsTextSizeMin,
    max: lyricsTextSizeMax,
    step: 10,
    suffix: '%',
  ),
  settingChoice(
    watch,
    'Blur of other lines',
    AppSetting.lyricsBlur,
    lyricsBlurProvider,
    const {
      LyricsBlur.off: 'Disabled',
      LyricsBlur.medium: 'Medium',
      LyricsBlur.hard: 'Hard',
    },
  ),
  settingToggle(
    watch,
    AppSetting.lrclibLyrics,
    'Find missing lyrics on LRCLIB',
  ),
  const SettingsNote(
    'When your server has no lyrics for a song, looks '
    'them up on lrclib.net, a free public lyrics library.',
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
        'Share what I am listening to on Discord',
        onEnabled: () => Telemetry.integrationConnected('discord'),
      ),
      if (watch(settingProvider(AppSetting.discordRichPresence))) ...[
        settingToggle(
          watch,
          AppSetting.discordAlbumArt,
          'Show album covers on Discord',
        ),
        const SettingsNote(
          'Covers are looked up on MusicBrainz by album and '
          'artist, so they can differ from the artwork on '
          'your server.',
        ),
      ],
    ],
    const SettingsHeader('fanart.tv'),
    settingToggle(
      watch,
      AppSetting.fanartArtistBackgrounds,
      'Show fanart.tv backgrounds on artist pages',
    ),
    if (watch(settingProvider(AppSetting.fanartArtistBackgrounds)))
      const CustomEntry(SettingSlot.fanart),
    if (watch(lidarrAvailableProvider)) ...[
      const SettingsHeader('Lidarr'),
      const CustomEntry(SettingSlot.lidarr),
      settingToggle(
        watch,
        AppSetting.lidarrHideAddButton,
        'Hide "Add to Lidarr"',
      ),
    ],
    if (catalog != null) ...[
      const SettingsHeader('Discover'),
      settingToggle(
        watch,
        AppSetting.catalogDiscovery,
        'Discover music on ${catalog.brand.name}',
      ),
      SettingsNote(catalog.brand.description),
    ],
  ];
}

List<SettingEntry> _about(Watch watch) => [
  const SettingsHeader('Privacy'),
  settingToggle(
    watch,
    AppSetting.telemetryOptOut,
    'Opt out of analytics and crash reports',
  ),
  const SettingsNote(
    'Jellybox counts app launches and sends crash reports to '
    'help fix bugs. Nothing about your library or listening '
    'is collected.',
  ),
  const SettingsHeader('App'),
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
      label: 'Queue cache',
      run: (context, ref) async {
        context.open(const QueueCacheDestination());
        return null;
      },
    ),
  ],
  const CustomEntry(SettingSlot.version),
];

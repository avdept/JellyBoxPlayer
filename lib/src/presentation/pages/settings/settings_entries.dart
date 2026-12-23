import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_service.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/download_location_setting.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_section.dart';
import 'package:jplayer/src/presentation/pages/settings/support_settings.dart';
import 'package:jplayer/src/presentation/shell/settings/setting_entry.dart';
import 'package:jplayer/src/presentation/shell/settings/settings_catalog.dart';
import 'package:jplayer/src/presentation/shell/settings/support_links.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:updatify_flutter/updatify_flutter.dart';

class SettingsEntries extends ConsumerWidget {
  const SettingsEntries({required this.section, super.key});

  final SettingsSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = SettingsScope.of(
      context,
      ref,
      landscapePlayer: supportsLandscapePlayer,
    );
    final watch = watchOf(ref);
    final width =
        section == SettingsSection.interface ||
            section == SettingsSection.general
        ? 180.0
        : 140.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        for (final entry in settingsCatalog(watch, section, scope))
          ..._widgets(context, ref, entry, scope, width),
      ],
    );
  }

  List<Widget> _widgets(
    BuildContext context,
    WidgetRef ref,
    SettingEntry entry,
    SettingsScope scope,
    double width,
  ) => switch (entry) {
    SettingsHeader(:final title) => [SettingsGroupHeader(title)],
    SettingsNote(:final text) => [SettingNote(text)],
    ToggleEntry() => [
      AppCheckbox(
        padding: const EdgeInsets.fromLTRB(9, 8, 12, 8),
        value: entry.value,
        label: Text(entry.label),
        onChanged: switch (entry.onChanged) {
          null => null,
          final onChanged => (value) => onChanged(ref, value),
        },
      ),
    ],
    ChoiceEntry() => [
      SettingDropdown<Object?>(
        label: entry.label,
        value: entry.value,
        options: entry.options,
        width: width,
        trailing: switch (entry.action) {
          null => null,
          final action => _trailing(context, ref, action),
        },
        onChanged: (picked) => entry.pick(ref, picked),
      ),
    ],
    RangeEntry() => [
      SettingRange(
        label: entry.label,
        value: entry.value,
        min: entry.min,
        max: entry.max,
        step: entry.step,
        suffix: entry.suffix,
        onChanged: (value) => entry.onChanged(ref, value),
      ),
    ],
    ActionEntry() => [
      if (entry.id == SettingAction.logOut) const SizedBox(height: 16),
      TextButton.icon(
        onPressed: () => unawaited(_run(context, ref, entry)),
        style: settingsButtonStyle(),
        icon: Icon(_actionIcon(entry.id)),
        label: Text(entry.label),
      ),
    ],
    CustomEntry(:final slot) => _slot(context, ref, slot, scope, width),
  };

  static IconData _actionIcon(SettingAction id) => switch (id) {
    SettingAction.purgeCache => Icons.delete_outline,
    SettingAction.clearImageCache => Icons.image_not_supported_outlined,
    SettingAction.refreshContent => Icons.refresh,
    SettingAction.showHiddenCovers => Icons.motion_photos_on_outlined,
    SettingAction.whoIsListening => Icons.people_outline,
    SettingAction.logOut => JPlayer.log_out,
    SettingAction.palette => JPlayer.music,
    SettingAction.queueCache => JPlayer.download,
  };

  Widget _trailing(BuildContext context, WidgetRef ref, ActionEntry action) {
    final color = Theme.of(
      context,
    ).colorScheme.onPrimary.withValues(alpha: 0.7);
    void onPressed() => unawaited(_run(context, ref, action));
    if (action.id == SettingAction.refreshContent) {
      return IconButton(
        onPressed: onPressed,
        tooltip: action.label,
        iconSize: 20,
        color: color,
        icon: Icon(_actionIcon(action.id)),
      );
    }
    return IconButton(
      onPressed: onPressed,
      icon: Icon(_actionIcon(action.id), size: 18),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 30, height: 30),
      visualDensity: VisualDensity.compact,
      tooltip: action.label,
      color: color,
    );
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    ActionEntry action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    if (action.confirm case final confirm?) {
      final confirmed = await showAppDialog<bool>(
        context,
        builder: (context) => AlertDialog.adaptive(
          title: Text(confirm.title, textAlign: TextAlign.center),
          content: Text(confirm.message, textAlign: TextAlign.center),
          actions: [
            AdaptiveDialogAction(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.current.no),
            ),
            AdaptiveDialogAction(
              onPressed: () => Navigator.of(context).pop(true),
              isDestructiveAction: true,
              child: Text(S.current.yes),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    final message = await action.run(context, ref);
    if (message == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<Widget> _slot(
    BuildContext context,
    WidgetRef ref,
    SettingSlot slot,
    SettingsScope scope,
    double width,
  ) => switch (slot) {
    SettingSlot.skinLook => [
      for (final entry in _classicLook(context, watchOf(ref), scope))
        ..._widgets(context, ref, entry, scope, width),
    ],
    SettingSlot.skinPlayer => [
      for (final entry in _classicPlayer(watchOf(ref), scope))
        ..._widgets(context, ref, entry, scope, 140),
    ],
    SettingSlot.colorTheme => const [ColorThemePicker()],
    SettingSlot.serverAccounts => const [ServerAccountList()],
    SettingSlot.serverAddresses => const [ServerAddressSettings()],
    SettingSlot.linkAccount => const [JellyboxCloudSettings()],
    SettingSlot.deviceName => const [_DeviceNameRow()],
    SettingSlot.downloadLocation => const [DownloadLocationSetting()],
    SettingSlot.companion => const [CompanionIntro(), CompanionSettings()],
    SettingSlot.listenBrainz => const [ListenBrainzSettings()],
    SettingSlot.koito => const [
      ListenBrainzSettings(service: ListenBrainzService.koito),
    ],
    SettingSlot.rocksky => const [
      ListenBrainzSettings(service: ListenBrainzService.rocksky),
    ],
    SettingSlot.lastFm => const [LastFmSettings()],
    SettingSlot.fanart => const [FanartSettings()],
    SettingSlot.lidarr => const [LidarrSettings()],
    SettingSlot.support => const [SupportSettings()],
    SettingSlot.changelog => [
      TextButton.icon(
        onPressed: () => _openChangelog(context, scope.device),
        style: settingsButtonStyle(),
        icon: const Icon(Icons.history),
        label: Text(S.current.changelog),
      ),
    ],
    SettingSlot.version => [_versionLabel(context)],
  };

  void _openChangelog(BuildContext context, DeviceType device) {
    if (device.isDesktop) {
      unawaited(
        showUpdatifyDialog(
          context,
          projectId: updatifyProjectId,
          audiences: updatifyAudiences,
          backgroundColor: AppColors.from(context).surface,
          borderRadius: BorderRadius.circular(8),
          width: MediaQuery.sizeOf(context).width / 2,
          title: S.of(context).whatsNew,
        ),
      );
    } else {
      unawaited(
        showUpdatifyBottomSheet(
          context,
          projectId: updatifyProjectId,
          audiences: updatifyAudiences,
          backgroundColor: AppColors.from(context).surface,
          borderRadius: BorderRadius.circular(8),
          title: S.of(context).whatsNew,
        ),
      );
    }
  }

  Widget _versionLabel(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 12, top: 20),
    child: Text(
      appVersionLabel(),
      style: TextStyle(
        fontSize: 12,
        height: 1.2,
        color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.5),
      ),
    ),
  );
}

List<SettingEntry> _classicLook(
  BuildContext context,
  Watch watch,
  SettingsScope scope,
) {
  final desktop = scope.device.isDesktop;
  final panelStyle = watch(panelStyleProvider);
  return [
    const CustomEntry(SettingSlot.colorTheme),
    settingChoice(
      watch,
      S.current.appFont,
      AppSetting.appFont,
      appFontProvider,
      const {
        AppFont.gilroy: 'Gilroy',
        AppFont.inter: 'Inter',
        AppFont.onest: 'Onest',
        AppFont.montserrat: 'Montserrat',
        AppFont.archivo: 'Archivo',
      },
    ),
    if (desktop)
      settingChoice(
        watch,
        S.current.sidebarAndPlayer,
        AppSetting.panelStyle,
        panelStyleProvider,
        {
          PanelStyle.hard: S.current.hardEdges,
          PanelStyle.floating: S.current.floating,
          PanelStyle.infiniteFloating: S.current.infiniteFloating,
        },
      ),
    if (desktop && panelStyle.isFloating && FloatingPanels.maxRadius >= 1)
      settingRange(
        watch,
        S.current.cornerRounding,
        AppSetting.panelRadius,
        panelRadiusProvider,
        min: 0,
        max: FloatingPanels.maxRadius.floorToDouble(),
      ),
    if (desktop && panelStyle.isFloating && AppColors.from(context).isLight)
      settingChoice(
        watch,
        S.current.shadow,
        AppSetting.panelShadow,
        panelShadowProvider,
        {
          PanelShadow.none: S.current.none,
          PanelShadow.min: S.current.minimal,
          PanelShadow.normal: S.current.normal,
        },
      ),
    if (desktop && panelStyle == PanelStyle.infiniteFloating)
      settingToggle(
        watch,
        AppSetting.panelTranslucent,
        S.current.panelTranslucentSetting,
      ),
    settingToggle(
      watch,
      AppSetting.artworkAccent,
      S.current.artworkAccentSetting,
    ),
    settingToggle(
      watch,
      AppSetting.nowPlayingHalo,
      S.current.nowPlayingHaloSetting,
    ),
    if (watch(holidaySeasonProvider))
      settingToggle(
        watch,
        AppSetting.seasonalEffects,
        S.current.seasonalEffectsSetting,
      ),
    if (scope.device.isMobile)
      settingToggle(
        watch,
        AppSetting.albumArtTint,
        S.current.albumArtTintSetting,
      ),
  ];
}

List<SettingEntry> _classicPlayer(Watch watch, SettingsScope scope) {
  final keepScreenOn = settingChoice(
    watch,
    S.current.keepTheScreenOn,
    AppSetting.keepScreenOn,
    keepScreenOnProvider,
    keepScreenOnLabels,
  );
  final animationSpeed = settingChoice(
    watch,
    S.current.animationSpeed,
    AppSetting.animationSpeed,
    animationSpeedProvider,
    animationSpeedLabels,
  );
  if (scope.device.isMobile) {
    return [
      SettingsHeader(S.current.playerBar),
      settingToggle(
        watch,
        AppSetting.miniPlayerSeekLocked,
        S.current.lockTheProgressBar,
      ),
      SettingsNote(S.current.lockTheProgressBarNote),
      SettingsHeader(S.current.landscapePlayer),
      keepScreenOn,
      animationSpeed,
    ];
  }
  return [
    SettingsHeader(S.current.studioMode),
    if (supportsWindowFullscreen)
      settingToggle(
        watch,
        AppSetting.studioModeFullscreen,
        S.current.studioModeFullscreenSetting,
      ),
    settingToggle(
      watch,
      AppSetting.studioModeVideoCovers,
      S.current.useVideoCoversSetting,
    ),
    settingToggle(
      watch,
      AppSetting.studioModePinnedControls,
      S.current.alwaysShowControls,
    ),
    settingToggle(
      watch,
      AppSetting.studioModeCoverOverVideo,
      S.current.coverOverVideoSetting,
    ),
    settingToggle(
      watch,
      AppSetting.studioModeRememberLyrics,
      S.current.rememberLyricsMode,
    ),
    settingChoice(
      watch,
      S.current.background,
      AppSetting.studioModeBackground,
      studioBackgroundProvider,
      {
        StudioBackground.aurora: S.current.aurora,
        StudioBackground.fluid: S.current.fluid,
        StudioBackground.mosaic: S.current.mosaic,
      },
    ),
    settingChoice(
      watch,
      S.current.showLyrics,
      AppSetting.studioModeLyricsPlacement,
      studioLyricsPlacementProvider,
      {
        StudioLyricsPlacement.right: S.current.rightSide,
        StudioLyricsPlacement.left: S.current.leftSide,
        StudioLyricsPlacement.separate: S.current.separatePage,
      },
    ),
    animationSpeed,
    if (supportsKeepScreenOn) ...[
      keepScreenOn,
      SettingsNote(S.current.studioModeKeepScreenOnNote),
    ],
  ];
}

class _DeviceNameRow extends ConsumerWidget {
  const _DeviceNameRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(deviceNameProvider);
    final muted = Theme.of(
      context,
    ).colorScheme.onPrimary.withValues(alpha: 0.5);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 8,
            children: [
              const Icon(Icons.devices_outlined, size: 18),
              Flexible(
                child: Text(
                  S.current.deviceNameLabel(name),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: () => unawaited(editDeviceName(context)),
                icon: const Icon(Icons.edit_outlined, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 30,
                  height: 30,
                ),
                visualDensity: VisualDensity.compact,
                tooltip: S.current.renameThisDevice,
                color: Theme.of(
                  context,
                ).colorScheme.onPrimary.withValues(alpha: 0.7),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26),
            child: Text(
              S.current.deviceNameNote,
              style: TextStyle(fontSize: 12, height: 1.3, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

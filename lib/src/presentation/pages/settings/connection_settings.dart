import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/download_location_setting.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

class ConnectionSettings extends ConsumerWidget {
  const ConnectionSettings({super.key});

  static Map<StreamQuality, String> _streamQualityLabels(
    BuildContext context,
  ) => {
    StreamQuality.original: S.of(context).original,
    StreamQuality.kbps320: S.of(context).kbpsLabel(320),
    StreamQuality.kbps256: S.of(context).kbpsLabel(256),
    StreamQuality.kbps192: S.of(context).kbpsLabel(192),
    StreamQuality.kbps128: S.of(context).kbpsLabel(128),
    StreamQuality.kbps96: S.of(context).kbpsLabel(96),
    StreamQuality.kbps64: S.of(context).kbpsLabel(64),
  };

  static const Map<TranscodeCodec, String> _transcodeCodecLabels = {
    TranscodeCodec.automatic: 'Automatic',
    TranscodeCodec.opus: 'Opus',
  };

  static Map<ForwardCacheLimit, String> _forwardCacheLabels(
    BuildContext context,
  ) => {
    ForwardCacheLimit.off: S.of(context).off,
    ForwardCacheLimit.mb500: S.of(context).megabytesLabel(500),
    ForwardCacheLimit.gb1: S.of(context).gigabytesLabel(1),
    ForwardCacheLimit.gb2: S.of(context).gigabytesLabel(2),
    ForwardCacheLimit.gb4: S.of(context).gigabytesLabel(4),
    ForwardCacheLimit.gb8: S.of(context).gigabytesLabel(8),
  };

  static Map<ForwardCacheWindow, String> _forwardCacheWindowLabels(
    BuildContext context,
  ) => {
    ForwardCacheWindow.min10: S.of(context).minutesAbbreviated(10),
    ForwardCacheWindow.min15: S.of(context).minutesAbbreviated(15),
    ForwardCacheWindow.min30: S.of(context).minutesAbbreviated(30),
    ForwardCacheWindow.min45: S.of(context).minutesAbbreviated(45),
    ForwardCacheWindow.min60: S.of(context).minutesAbbreviated(60),
  };

  static Map<ContentUpdateInterval, String> _contentUpdateLabels(
    BuildContext context,
  ) => {
    ContentUpdateInterval.min1: S.of(context).minutesCount(1),
    ContentUpdateInterval.min5: S.of(context).minutesCount(5),
    ContentUpdateInterval.min15: S.of(context).minutesCount(15),
    ContentUpdateInterval.min30: S.of(context).minutesCount(30),
    ContentUpdateInterval.never: S.of(context).never,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        if (ref.watch(cloudAvailableProvider)) ...[
          const SettingsGroupHeader('Jellybox Link'),
          const JellyboxCloudSettings(),
          const _DeviceNameRow(),
          if (ref.watch(cloudProvider).account == null)
            SettingCheckbox(
              setting: AppSetting.hideContinuityInCastPicker,
              label: S.of(context).hideContinuityInCastPickerSetting,
            ),
          if (!device.isDesktop)
            SettingCheckbox(
              setting: AppSetting.carTakesQueue,
              label: S.of(context).carTakesQueueSetting,
            ),
        ],
        SettingsGroupHeader(S.of(context).network),
        SettingCheckbox(
          setting: AppSetting.offlineModeToggle,
          label: S.of(context).offlineModeToggleSetting,
        ),
        SettingNote(S.of(context).offlineModeToggleNote),
        SettingsEnumDropdown<StreamQuality>(
          label: deviceHasCellular
              ? S.of(context).streamingQualityOnWifi
              : S.of(context).streamingQuality,
          setting: AppSetting.streamQualityWifi,
          value: streamQualityWifiProvider,
          options: _streamQualityLabels(context),
        ),
        if (deviceHasCellular)
          SettingsEnumDropdown<StreamQuality>(
            label: S.of(context).streamingQualityOnCellular,
            setting: AppSetting.streamQualityCellular,
            value: streamQualityCellularProvider,
            options: _streamQualityLabels(context),
          ),
        SettingNote(S.of(context).streamingQualityLimitNote),
        SettingsEnumDropdown<TranscodeCodec>(
          label: 'Conversion format',
          setting: AppSetting.transcodeCodec,
          value: transcodeCodecProvider,
          options: _transcodeCodecLabels,
        ),
        SettingNote(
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
        SettingsGroupHeader(S.of(context).cache),
        SettingsEnumDropdown<ForwardCacheLimit>(
          label: S.of(context).cacheLimit,
          setting: AppSetting.forwardCacheLimit,
          value: forwardCacheLimitProvider,
          options: _forwardCacheLabels(context),
          trailing: _purgeCacheButton(context, ref),
        ),
        if (ref.watch(forwardCacheLimitProvider).isEnabled)
          SettingsEnumDropdown<ForwardCacheWindow>(
            label: S.of(context).cacheAhead,
            setting: AppSetting.forwardCacheWindow,
            value: forwardCacheWindowProvider,
            options: _forwardCacheWindowLabels(context),
          ),
        TextButton.icon(
          onPressed: () => _onClearImageCachePressed(context),
          style: settingsButtonStyle(),
          icon: const Icon(Icons.image_not_supported_outlined),
          label: Text(S.of(context).clearImageCache),
        ),
        SettingsGroupHeader(S.of(context).downloads),
        if (Platform.isAndroid) const DownloadLocationSetting(),
        SettingsEnumDropdown<StreamQuality>(
          label: S.of(context).downloadQuality,
          setting: AppSetting.downloadQuality,
          value: downloadQualityProvider,
          options: _streamQualityLabels(context),
        ),
        SettingNote(S.of(context).downloadQualityNote),
        if (deviceHasCellular) ...[
          SettingCheckbox(
            setting: AppSetting.downloadSyncOnCellular,
            label: S.of(context).downloadSyncOnCellularSetting,
          ),
          SettingNote(S.of(context).downloadSyncNote),
        ],
        SettingsGroupHeader(S.of(context).sync),
        SettingsEnumDropdown<ContentUpdateInterval>(
          label: S.of(context).contentUpdateInterval,
          setting: AppSetting.contentUpdateInterval,
          value: contentUpdateIntervalProvider,
          options: _contentUpdateLabels(context),
          trailing: _refreshContentButton(context, ref),
        ),
        SettingNote(S.of(context).contentUpdateIntervalNote),
      ],
    );
  }

  Widget _purgeCacheButton(BuildContext context, WidgetRef ref) => IconButton(
    onPressed: () => _onPurgeCachePressed(context, ref),
    icon: const Icon(Icons.delete_outline, size: 18),
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 30, height: 30),
    visualDensity: VisualDensity.compact,
    tooltip: S.of(context).emptyCache,
    color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.7),
  );

  Future<void> _onPurgeCachePressed(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppDialog<bool>(
      context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(
          S.of(context).emptyCacheQuestion,
          textAlign: TextAlign.center,
        ),
        content: Text(
          S.of(context).emptyCacheWarning,
          textAlign: TextAlign.center,
        ),
        actions: [
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(S.of(context).no),
          ),
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(true),
            isDestructiveAction: true,
            child: Text(S.of(context).yes),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final message = S.of(context).cacheEmptied;
    await ref.read(forwardCacheProvider.notifier).purge();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onClearImageCachePressed(BuildContext context) async {
    final confirmed = await showAppDialog<bool>(
      context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(
          S.of(context).clearImageCacheQuestion,
          textAlign: TextAlign.center,
        ),
        content: Text(
          S.of(context).clearImageCacheWarning,
          textAlign: TextAlign.center,
        ),
        actions: [
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(S.of(context).no),
          ),
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(true),
            isDestructiveAction: true,
            child: Text(S.of(context).yes),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final message = S.of(context).imageCacheCleared;
    await ArtworkCache.instance.emptyCache();
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _refreshContentButton(BuildContext context, WidgetRef ref) =>
      IconButton(
        onPressed: () {
          ref.read(homeActionsProvider).refreshSections();
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(S.of(context).homePageRefreshed)),
            );
        },
        tooltip: S.of(context).refreshNow,
        iconSize: 20,
        color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.7),
        icon: const Icon(Icons.refresh),
      );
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
                  S.of(context).deviceNameLabel(name),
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
                tooltip: S.of(context).renameThisDevice,
                color: Theme.of(
                  context,
                ).colorScheme.onPrimary.withValues(alpha: 0.7),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26),
            child: Text(
              S.of(context).deviceNameNote,
              style: TextStyle(fontSize: 12, height: 1.3, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

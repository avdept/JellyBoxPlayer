import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/discord/discord_presence_handler.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_service.dart';
import 'package:jplayer/src/core/telemetry/telemetry.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

class IntegrationsSettings extends ConsumerWidget {
  const IntegrationsSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      const SettingsGroupHeader('JellyBox Companion'),
      const CompanionIntro(),
      const CompanionSettings(),
      const SettingsGroupHeader('ListenBrainz'),
      const ListenBrainzSettings(),
      const SettingsGroupHeader('Last.fm'),
      const LastFmSettings(),
      const SettingsGroupHeader('Koito'),
      const ListenBrainzSettings(service: ListenBrainzService.koito),
      const SettingsGroupHeader('Rocksky'),
      const ListenBrainzSettings(service: ListenBrainzService.rocksky),
      if (supportsDiscordPresence) ...[
        const SettingsGroupHeader('Discord'),
        SettingCheckbox(
          setting: AppSetting.discordRichPresence,
          label: S.of(context).discordPresenceSetting,
          onEnabled: () => Telemetry.integrationConnected('discord'),
        ),
        if (ref.watch(settingProvider(AppSetting.discordRichPresence))) ...[
          SettingCheckbox(
            setting: AppSetting.discordAlbumArt,
            label: S.of(context).discordAlbumArtSetting,
          ),
          SettingNote(S.of(context).discordAlbumArtNote),
        ],
      ],
      const SettingsGroupHeader('fanart.tv'),
      SettingCheckbox(
        setting: AppSetting.fanartArtistBackgrounds,
        label: S.of(context).fanartArtistBackgroundsSetting,
      ),
      if (ref.watch(settingProvider(AppSetting.fanartArtistBackgrounds)))
        const FanartSettings(),
      if (ref.watch(lidarrAvailableProvider)) ...[
        const SettingsGroupHeader('Lidarr'),
        const LidarrSettings(),
        SettingCheckbox(
          setting: AppSetting.lidarrHideAddButton,
          label: S.of(context).lidarrHideAddButtonSetting,
        ),
      ],
      if (ref.watch(installedCatalogSourcesProvider).firstOrNull
          case final catalog?) ...[
        SettingsGroupHeader(S.of(context).discover),
        SettingCheckbox(
          setting: AppSetting.catalogDiscovery,
          label: S.of(context).discoverMusicOn(catalog.brand.name),
        ),
        SettingNote(catalog.brand.description),
      ],
    ],
  );
}

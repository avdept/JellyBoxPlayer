import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:updatify_flutter/updatify_flutter.dart';

class AboutSettings extends ConsumerWidget {
  const AboutSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        SettingsGroupHeader(S.of(context).privacy),
        SettingCheckbox(
          setting: AppSetting.telemetryOptOut,
          label: S.of(context).telemetryOptOutSetting,
        ),
        SettingNote(S.of(context).telemetryNote),
        SettingsGroupHeader(S.of(context).app),
        TextButton.icon(
          onPressed: () => _onChangelogPressed(context, device),
          style: settingsButtonStyle(),
          icon: const Icon(Icons.history),
          label: Text(S.of(context).changelog),
        ),
        if (kDebugMode) ...[
          TextButton.icon(
            onPressed: () => context.open(const PaletteDestination()),
            style: settingsButtonStyle(),
            icon: const Icon(JPlayer.music),
            label: const Text('Palette settings'),
          ),
          TextButton.icon(
            onPressed: () => context.open(const QueueCacheDestination()),
            style: settingsButtonStyle(),
            icon: const Icon(JPlayer.download),
            label: const Text('Queue cache'),
          ),
        ],
        _versionLabel(context),
      ],
    );
  }

  void _onChangelogPressed(BuildContext context, DeviceType device) {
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

  Widget _versionLabel(BuildContext context) {
    final build = appInfo.buildNumber;
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 20),
      child: Text(
        build.isEmpty
            ? S.of(context).versionLabel(appInfo.version)
            : S.of(context).versionBuildLabel(appInfo.version, build),
        style: TextStyle(
          fontSize: 12,
          height: 1.2,
          color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

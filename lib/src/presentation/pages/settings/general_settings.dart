import 'package:flutter/material.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/window/close_behavior.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';

class GeneralSettings extends StatelessWidget {
  const GeneralSettings({super.key});

  static const Map<CloseAction, String> _closeActionLabels = {
    CloseAction.close: 'Close',
    CloseAction.hideToTray: 'Hide to tray',
    CloseAction.hide: 'Hide',
    CloseAction.minimize: 'Minimize',
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      if (CloseBehavior.supported) ...[
        const SettingsGroupHeader('Window'),
        SettingsEnumDropdown<CloseAction>(
          width: 180,
          label: 'On close',
          setting: AppSetting.closeAction,
          value: closeActionProvider,
          options: _closeActionLabels,
        ),
      ],
      const SettingsGroupHeader('Casting'),
      const SettingCheckbox(
        setting: AppSetting.manualDlnaDevices,
        label: 'Allow adding DLNA devices via direct URL',
      ),
      const SettingNote(
        'Adds an option to the cast picker to add a DLNA device by its '
        'address, for networks where devices are not found automatically, '
        'such as Tailscale or another VPN.',
      ),
    ],
  );
}

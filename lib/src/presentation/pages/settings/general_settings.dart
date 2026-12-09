import 'package:flutter/material.dart';
import 'package:jplayer/src/core/enums/enums.dart';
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
      const SettingsGroupHeader('Window'),
      SettingsEnumDropdown<CloseAction>(
        width: 180,
        label: 'On close',
        setting: AppSetting.closeAction,
        value: closeActionProvider,
        options: _closeActionLabels,
      ),
    ],
  );
}

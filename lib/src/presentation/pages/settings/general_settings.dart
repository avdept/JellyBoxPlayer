import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/window/close_behavior.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';

class GeneralSettings extends StatelessWidget {
  const GeneralSettings({super.key});

  static Map<CloseAction, String> _closeActionLabels(BuildContext context) => {
    CloseAction.close: S.of(context).close,
    CloseAction.hideToTray: S.of(context).hideToTray,
    CloseAction.hide: S.of(context).hide,
    CloseAction.minimize: S.of(context).minimize,
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      if (CloseBehavior.supported) ...[
        SettingsGroupHeader(S.of(context).window),
        SettingsEnumDropdown<CloseAction>(
          width: 180,
          label: S.of(context).onClose,
          setting: AppSetting.closeAction,
          value: closeActionProvider,
          options: _closeActionLabels(context),
        ),
      ],
      SettingsGroupHeader(S.of(context).casting),
      SettingCheckbox(
        setting: AppSetting.manualDlnaDevices,
        label: S.of(context).manualDlnaDevicesSetting,
      ),
      SettingNote(S.of(context).manualDlnaDevicesNote),
    ],
  );
}

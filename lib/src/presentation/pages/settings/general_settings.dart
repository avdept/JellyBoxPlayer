import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/window/close_behavior.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';

class GeneralSettings extends ConsumerWidget {
  const GeneralSettings({super.key});

  static const Map<String, String> _languageEndonyms = {
    'de': 'Deutsch',
    'en': 'English',
    'fr': 'Français',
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

  static Map<CloseAction, String> _closeActionLabels(BuildContext context) => {
    CloseAction.close: S.of(context).close,
    CloseAction.hideToTray: S.of(context).hideToTray,
    CloseAction.hide: S.of(context).hide,
    CloseAction.minimize: S.of(context).minimize,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      SettingDropdown<String>(
        width: 180,
        label: S.of(context).language,
        value: _selectedLanguage(ref),
        options: _languageLabels(context),
        onChanged: (value) => ref
            .read(appSettingsProvider.notifier)
            .setValue(AppSetting.appLanguage, value),
      ),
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

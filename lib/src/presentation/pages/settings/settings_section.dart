import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/shell/settings/settings_section.dart';

export 'package:jplayer/src/presentation/shell/settings/settings_section.dart';

extension SettingsSectionIcon on SettingsSection {
  IconData get icon => switch (this) {
    SettingsSection.general => Icons.settings_outlined,
    SettingsSection.servers => Icons.dns_outlined,
    SettingsSection.connection => Icons.wifi,
    SettingsSection.home => Icons.home_outlined,
    SettingsSection.interface => Icons.tune,
    SettingsSection.player => Icons.play_circle_outline,
    SettingsSection.integrations => Icons.extension_outlined,
    SettingsSection.support => Icons.help_outline,
    SettingsSection.about => Icons.info_outline,
  };
}

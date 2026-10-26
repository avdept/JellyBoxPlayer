import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/window/close_behavior.dart';

enum SettingsSection {
  general(Icons.settings_outlined),
  servers(Icons.dns_outlined),
  connection(Icons.wifi),
  home(Icons.home_outlined),
  interface(Icons.tune),
  player(Icons.play_circle_outline),
  integrations(Icons.extension_outlined),
  support(Icons.help_outline),
  about(Icons.info_outline);

  const SettingsSection(this.icon);

  final IconData icon;

  String get title => switch (this) {
    general => S.current.general,
    servers => S.current.servers,
    connection => S.current.connection,
    home => S.current.home,
    interface => S.current.interfaceTitle,
    player => S.current.player,
    integrations => S.current.integrations,
    support => S.current.support,
    about => S.current.about,
  };

  static List<SettingsSection> get visible => values;

  String summary({required bool mobile}) => switch (this) {
    general =>
      CloseBehavior.supported
          ? S.current.generalSettingsSummaryWithWindow
          : S.current.generalSettingsSummary,
    servers => S.current.serversSettingsSummary,
    connection => S.current.connectionSettingsSummary,
    home => S.current.homeSettingsSummary,
    interface => S.current.interfaceSettingsSummary,
    player =>
      mobile
          ? S.current.playerSettingsSummaryMobile
          : S.current.playerSettingsSummaryDesktop,
    integrations => S.current.integrationsSettingsSummary,
    support => S.current.supportSettingsSummary,
    about => S.current.aboutSettingsSummary,
  };

  static SettingsSection? byName(String? name) =>
      name == null ? null : visible.asNameMap()[name];
}

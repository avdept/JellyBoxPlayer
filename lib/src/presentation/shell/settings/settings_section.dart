import 'package:jplayer/src/core/window/close_behavior.dart';

enum SettingsSection {
  general('General'),
  servers('Servers'),
  connection('Connection'),
  home('Home'),
  interface('Interface'),
  player('Player'),
  integrations('Integrations'),
  support('Support'),
  about('About');

  const SettingsSection(this.title);

  final String title;

  static List<SettingsSection> get visible => values;

  String summary({required bool mobile}) => switch (this) {
    general =>
      CloseBehavior.supported
          ? 'Closing the window, DLNA devices'
          : 'DLNA devices',
    servers => 'Accounts and addresses',
    connection => 'Jellybox Link, streaming quality, cache, downloads',
    home => 'Rows and pins on the home page',
    interface => 'Start page, browse lists, colours',
    player => mobile ? 'Landscape player and lyrics' : 'Studio Mode and lyrics',
    integrations => 'Scrobbling, artwork, Lidarr, Companion',
    support => 'Email, app log, Discord, GitHub',
    about => 'Privacy, changelog, version',
  };

  static SettingsSection? byName(String? name) =>
      name == null ? null : visible.asNameMap()[name];
}

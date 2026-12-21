import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/shell/settings/setting_entry.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';
import 'package:optional_features/jellybox_cloud.dart';

const linkPrivacySections = <(String, List<String>)>[
  (
    'Continuity and remote control',
    [
      'The playing session is shared between your devices: item ids from your server, the queue position, the play position, playing or paused, shuffle, repeat and volume.',
      'Item ids mean nothing outside your server. Song titles, artists, covers and audio never go through Link. Each device looks the ids up on your own server.',
      'Link keeps the latest session so a device that reconnects can pick it up.',
    ],
  ),
  (
    'Remote access through the relay',
    [
      'The connection is encrypted end to end between this app and the JellyBox Relay plugin on your server. The relay forwards encrypted bytes and cannot read requests, logins, song names or audio.',
      'This is why you need to be on the same network as your server for the first connection: the app and your server exchange encryption keys there, and the relay never learns anything about them. Sorry for the inconvenience, but I care a lot about security and privacy.',
      'The server owner can switch on diagnostics in the plugin to get help with a problem. That shares request counts, status codes, timings and bytes per stream. It never shares content, item ids, user names, tokens or listener IP addresses, and it is off by default.',
    ],
  ),
  (
    'Artwork lookups',
    [
      "fanart.tv artist backgrounds are fetched through Link with the artist's MusicBrainz id only.",
    ],
  ),
];

typedef ServerConnectionInfo = ({
  ServerConnection connection,
  String label,
  String detail,
  Uri? setupPlugin,
});

ServerConnectionInfo serverConnectionInfo(Watch watch) {
  final connection = watch(serverConnectionProvider);
  final addresses = watch(serverAddressesProvider);
  final hasTunnel = addresses?.relay != null;
  final tunnelUp = watch(relayReachableProvider);
  final notSetUp =
      !hasTunnel &&
      addresses?.relayDenied == null &&
      watch(currentServerTypeProvider) == ServerType.jellyfin;
  return (
    connection: connection,
    label: switch (connection) {
      ServerConnection.direct => 'Direct',
      ServerConnection.remote => 'Remote address',
      ServerConnection.tunnel => 'Tunnel',
      ServerConnection.offline => 'Offline',
    },
    detail: switch ((hasTunnel, tunnelUp)) {
      (false, _) => switch (addresses?.relayDenied) {
        'plan_full' =>
          "This server's Jellybox Cloud plan has no free seat for "
              'your user. Ask the owner to make room.',
        'no_password' =>
          'Remote access needs a password on your Jellyfin user.',
        'not_assigned' =>
          'Your Jellyfin user has no remote access seat. Ask the '
              "server's owner to give you one.",
        _ => 'No remote access address for this server yet.',
      },
      (true, false) =>
        "Remote access isn't working right now. The server "
            'may be off, or remote access was turned off for '
            "you. The server's owner can see why in Jellyfin "
            'under Dashboard → Plugins → JellyBox Remote Access.',
      _ => 'Remote access is set up and the tunnel is ready.',
    },
    setupPlugin: notSetUp ? Uri.parse(jellyfinRelayPluginUrl) : null,
  );
}

String? linkConnectionError(Watch watch) {
  final link = watch(cloudProvider);
  if (link.status != ConductorStatus.error) return null;
  return link.error ?? 'Connection problem';
}

typedef LinkProfile = ({String email, Future<void> Function() continueAs});

Future<List<LinkProfile>> otherLinkProfiles(CloudNotifier link) async => [
  for (final profile in await link.otherProfileLinks())
    (
      email: profile.account.email,
      continueAs: () => link.continueAs(profile),
    ),
];

int linkOnlineDevices(Watch watch) =>
    watch(cloudProvider).devices.where((device) => device.isOnline).length;

const _continuityWhat =
    'Thanks for trying the continuity feature. This feature allows you to '
    'transfer playback between your connected devices - phones, desktops, '
    'etc.';
const _continuityRemote =
    'This feature also allows you to remotely control your other connected '
    'devices - playback, position, queue, volume.';
const _continuityPrivacy =
    'NO data is shared with 3rd parties. Your content stays on your '
    'devices, and this tool just orchestrates which device plays now and '
    'sends Item IDs between devices.';
const _continuityExperimental =
    'This feature is currently experimental, so there might be bugs, '
    'issues, delays.';
const _continuityNotYet =
    "What's not working currently - you can't wake up a sleeping phone. If "
    'your phone plays music - you can control it even if the phone is in '
    "locked mode, but if you paused playback or the app wasn't running at "
    "all - currently there's no way to turn it on and start playback. This "
    'will be added in upcoming releases.';
const _continuityReport =
    'Please report any issues in Discord or via GitHub issues.';

const List<String> continuityIntroParagraphs = [
  _continuityWhat,
  _continuityRemote,
  _continuityPrivacy,
  _continuityExperimental,
  _continuityNotYet,
  _continuityReport,
];

final Uri continuityDiscordUri = Uri.parse('https://discord.gg/vttezPMvKh');
final Uri continuityIssuesUri = Uri.parse(
  'https://github.com/avdept/JellyBoxPlayer/issues',
);

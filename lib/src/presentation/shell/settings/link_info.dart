import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/shell/settings/setting_entry.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';
import 'package:optional_features/jellybox_cloud.dart';

List<(String, List<String>)> get linkPrivacySections => [
  (
    S.current.linkPrivacyContinuityTitle,
    [
      'The playing session is shared between your devices: item ids from your server, the queue position, the play position, playing or paused, shuffle, repeat and volume.',
      S.current.linkPrivacyContinuityIds,
      S.current.linkPrivacyContinuityLatest,
    ],
  ),
  (
    S.current.linkPrivacyRelayTitle,
    [
      'The connection is encrypted end to end between this app and the JellyBox Relay plugin on your server. The relay forwards encrypted bytes and cannot read requests, logins, song names or audio.',
      S.current.linkPrivacyRelaySameNetwork,
      S.current.linkPrivacyRelayDiagnostics,
    ],
  ),
  (
    S.current.linkPrivacyArtworkTitle,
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
      ServerConnection.direct => S.current.direct,
      ServerConnection.remote => S.current.remoteAddress,
      ServerConnection.tunnel => S.current.tunnel,
      ServerConnection.offline => S.current.offline,
    },
    detail: switch ((hasTunnel, tunnelUp)) {
      (false, _) => switch (addresses?.relayDenied) {
        'plan_full' => S.current.relayPlanFull,
        'no_password' => S.current.relayNoPassword,
        'not_assigned' => S.current.relayNotAssigned,
        _ => S.current.relayNotSetUp,
      },
      (true, false) => S.current.remoteAccessNotWorking,
      _ => S.current.tunnelReady,
    },
    setupPlugin: notSetUp ? Uri.parse(jellyfinRelayPluginUrl) : null,
  );
}

String? linkConnectionError(Watch watch) {
  final link = watch(cloudProvider);
  if (link.status != ConductorStatus.error) return null;
  return link.error ?? S.current.connectionProblem;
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

String get _continuityWhat => S.current.continuityWhatItDoes;
String get _continuityRemote => S.current.continuityRemoteControl;
String get _continuityPrivacy => S.current.continuityPrivacy;
String get _continuityExperimental => S.current.continuityExperimental;
String get _continuityNotYet => S.current.continuityNotYet;
String get _continuityReport => S.current.continuityReport;

List<String> get continuityIntroParagraphs => [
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

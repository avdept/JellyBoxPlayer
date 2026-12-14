import 'dart:io';

/// Limit for building a mobile or tablet UI
const int kTabletBreakpoint = 600;

const String updatifyProjectId = '0ebf56de-26b5-4107-bc87-1aa89b328924';

const String changelogTitle = "What's new";

/// True for the direct-download (Developer ID / notarized DMG) build, set via
/// `--dart-define=JELLYBOX_DIRECT_DOWNLOAD=true` in the macOS DMG workflow.
/// Those builds are not sandboxed; the App Store build leaves this false.
const bool kDirectDownloadBuild = bool.fromEnvironment(
  'JELLYBOX_DIRECT_DOWNLOAD',
);

const bool kSideloadBuild = bool.fromEnvironment('JELLYBOX_SIDELOAD');

final List<String> updatifyAudiences = [
  if (Platform.isAndroid && kSideloadBuild) 'android-apk',
  if (Platform.isAndroid && !kSideloadBuild) 'android-google-play',
  if (Platform.isIOS) 'ios',
  if (Platform.isMacOS && kDirectDownloadBuild) 'macos-dmg',
  if (Platform.isMacOS && !kDirectDownloadBuild) 'macos',
  if (Platform.isWindows) 'windows',
  if (Platform.isLinux) 'linux',
];

const String discordApplicationId = '1547587702344388712';

const String jellyboxCloudUrl = 'https://cloud.jellybox.app';
const String jellyfinRelayPluginUrl =
    'https://github.com/JellyBoxPlayer/jellyfin-relay';

const String jellyboxTunnelDomain = 'tunnel.jellybox.app';

const int connectionsPerHost = 6;

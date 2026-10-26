// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(count) =>
      "${Intl.plural(count, one: '${count} album', other: '${count} albums')}";

  static String m1(name) => "${name} API";

  static String m2(version) => "App version: ${version}";

  static String m3(name) => "Based on ${name}";

  static String m4(deviceName) =>
      "Unable to cast to ${deviceName} — switched back to this device.";

  static String m5(deviceName) =>
      "${deviceName} is now playing something else — switched back to this device.";

  static String m6(deviceName) =>
      "${deviceName} did not take the whole queue, so this device sends it one song at a time. Playback may stop when the phone locks.";

  static String m7(service) => "Connect ${service}";

  static String m8(name) => "Connected as ${name}";

  static String m9(status) => "Connection: ${status}";

  static String m10(name) => "Could not open ${name}";

  static String m11(name) => "Could not queue ${name}";

  static String m12(name) => "Could not start an instant mix for \"${name}\"";

  static String m13(name) => "Could not start a mix for \"${name}\"";

  static String m14(name) => "Could not start playing \"${name}\"";

  static String m15(count) => "Current online devices: ${count}";

  static String m16(count) =>
      "${Intl.plural(count, one: '${count} day', other: '${count} days')}";

  static String m17(name) => "Delete downloaded \"${name}\"?";

  static String m18(name) => "Delete \"${name}\"?";

  static String m19(name) => "Device name: ${name}";

  static String m20(number) => "Disc ${number}";

  static String m21(name) => "Discover music on ${name}";

  static String m22(count, size) =>
      "Its ${Intl.plural(count, one: '${count} downloaded song', other: '${count} downloaded songs')} (${size}) will be deleted from this device.";

  static String m23(name) => "Enable ${name} tab";

  static String m24(error) => "Error: ${error}";

  static String m25(count) => "${count} GB";

  static String m26(kbps) => "${kbps} kbps";

  static String m27(name) => "Log out of ${name}?";

  static String m28(name) => "Log out of ${name}";

  static String m29(count) => "${count} MB";

  static String m30(count) => "${count} min";

  static String m31(count) =>
      "${Intl.plural(count, one: '1 minute', other: '${count} minutes')}";

  static String m32(minutes) => "${minutes} min";

  static String m33(name) => "More from ${name}";

  static String m34(name) => "${name} Mix";

  static String m35(name) => "New downloads are saved to ${name}";

  static String m36(name) => "No mix available for \"${name}\"";

  static String m37(query) => "No results for “${query}”";

  static String m38(name) => "No songs found for \"${name}\"";

  static String m39(name) => "Nothing to play in \"${name}\"";

  static String m40(name) => "Nothing to queue in \"${name}\"";

  static String m41(name) => "Playing on ${name}";

  static String m42(name) => "Playing on ${name}. Choose a device";

  static String m43(count) =>
      "${Intl.plural(count, one: '${count} playlist', other: '${count} playlists')}";

  static String m44(name) =>
      "Downloads can be saved to ${name} only when there are no downloads on this device, including downloads from your other servers and accounts. Remove them, then change this setting.";

  static String m45(name) => "Removed \"${name}\" from downloads";

  static String m46(host) =>
      "${host} uses a self-signed certificate, so its identity cannot be verified automatically.";

  static String m47(count) =>
      "${Intl.plural(count, one: 'Send the details of the DLNA device on your network? It stays private and is only used to build proper support for different manufacturers.', other: 'Send the details of the ${count} DLNA devices on your network? It stays private and is only used to build proper support for different manufacturers.')}";

  static String m48(count) => "Show all ${count} songs";

  static String m49(count) =>
      "${Intl.plural(count, one: 'Show 1 hidden live cover', other: 'Show ${count} hidden live covers')}";

  static String m50(artist) => "Song • ${artist}";

  static String m51(count) =>
      "${Intl.plural(count, one: '${count} song', other: '${count} songs')}";

  static String m52(free, total) => "${free} free of ${total}.";

  static String m53(host) =>
      "JellyBox will trust ${host} from now on, even if its certificate changes. Only continue if this is your server.";

  static String m54(host) =>
      "${host} uses a certificate that cannot be verified automatically.";

  static String m55(version) => "JellyBox ${version} is available";

  static String m56(userName, serverName) => "${userName} on ${serverName}";

  static String m57(version, build) => "Version ${version} (${build})";

  static String m58(version) => "Version ${version}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "aboutSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Privacy, changelog, version",
    ),
    "accounts": MessageLookupByLibrary.simpleMessage("Accounts"),
    "addRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Add remote address",
    ),
    "addServer": MessageLookupByLibrary.simpleMessage("Add server"),
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Add to favourites",
    ),
    "addToPlaylist": MessageLookupByLibrary.simpleMessage("Add to playlist"),
    "addToQueue": MessageLookupByLibrary.simpleMessage("Add to queue"),
    "addedToQueue": MessageLookupByLibrary.simpleMessage("Added to queue"),
    "addressDidNotAnswer": MessageLookupByLibrary.simpleMessage(
      "That address did not answer.",
    ),
    "addressDifferentServer": MessageLookupByLibrary.simpleMessage(
      "That address answers as a different server.",
    ),
    "addresses": MessageLookupByLibrary.simpleMessage("Addresses"),
    "airplayAndBluetooth": MessageLookupByLibrary.simpleMessage(
      "AirPlay & Bluetooth",
    ),
    "album": MessageLookupByLibrary.simpleMessage("Album"),
    "albumArtTintSetting": MessageLookupByLibrary.simpleMessage(
      "Tint album pages with cover art colours",
    ),
    "albumArtist": MessageLookupByLibrary.simpleMessage("Album Artist"),
    "albumArtists": MessageLookupByLibrary.simpleMessage("Album Artists"),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "albumsCount": m0,
    "allLibrariesChoiceSetting": MessageLookupByLibrary.simpleMessage(
      "Show \"All libraries\" in library selector",
    ),
    "always": MessageLookupByLibrary.simpleMessage("Always"),
    "alwaysShowControls": MessageLookupByLibrary.simpleMessage(
      "Always show controls",
    ),
    "animatedAlbumCovers": MessageLookupByLibrary.simpleMessage(
      "Animated album covers",
    ),
    "animatedCoversNote": MessageLookupByLibrary.simpleMessage(
      "Looks up for animated covers and plays them on Wi-Fi only.",
    ),
    "animationSpeed": MessageLookupByLibrary.simpleMessage("Animation speed"),
    "animationSpeedNote": MessageLookupByLibrary.simpleMessage(
      "Affects Studio Mode and Landscape Mode.",
    ),
    "apiKey": MessageLookupByLibrary.simpleMessage("API key"),
    "apiKeyUnsupported": MessageLookupByLibrary.simpleMessage(
      "This server does not support API keys. Sign in with your password.",
    ),
    "apiUrl": MessageLookupByLibrary.simpleMessage("API URL"),
    "apiWithName": m1,
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appFont": MessageLookupByLibrary.simpleMessage("App font"),
    "appLogSubtitle": MessageLookupByLibrary.simpleMessage(
      "A record of playback, connections and errors from the last days. Attach it when reporting a problem. It contains your server addresses and song titles.",
    ),
    "appVersionLabel": m2,
    "appearsOn": MessageLookupByLibrary.simpleMessage("Appears On"),
    "artist": MessageLookupByLibrary.simpleMessage("Artist"),
    "artistNoInformation": MessageLookupByLibrary.simpleMessage(
      "This artist does not have any information.",
    ),
    "artistPage": MessageLookupByLibrary.simpleMessage("Artist page"),
    "artistPopularHiddenSetting": MessageLookupByLibrary.simpleMessage(
      "Hide popular songs and newest release",
    ),
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "artworkAccentSetting": MessageLookupByLibrary.simpleMessage(
      "Match button colours to the current track",
    ),
    "asleep": MessageLookupByLibrary.simpleMessage("Asleep"),
    "aurora": MessageLookupByLibrary.simpleMessage("Aurora"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoDiscovering": MessageLookupByLibrary.simpleMessage(
      "Auto discovering...",
    ),
    "background": MessageLookupByLibrary.simpleMessage("Background"),
    "basedOn": m3,
    "broadcasts": MessageLookupByLibrary.simpleMessage("Broadcasts"),
    "browse": MessageLookupByLibrary.simpleMessage("Browse"),
    "browseTabs": MessageLookupByLibrary.simpleMessage("Browse tabs"),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAhead": MessageLookupByLibrary.simpleMessage("Cache ahead"),
    "cacheEmptied": MessageLookupByLibrary.simpleMessage("Cache emptied"),
    "cacheLimit": MessageLookupByLibrary.simpleMessage("Cache limit"),
    "cachedTrack": MessageLookupByLibrary.simpleMessage("Cached track"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "carTakesQueueSetting": MessageLookupByLibrary.simpleMessage(
      "Continue the other device\'s queue here when the car connects",
    ),
    "cards": MessageLookupByLibrary.simpleMessage("Cards"),
    "castFailed": m4,
    "castFailureReported": MessageLookupByLibrary.simpleMessage(
      "An error report was submitted and Alex will look into whether this device can be supported.",
    ),
    "castTakenOver": m5,
    "castTrackByTrack": m6,
    "casting": MessageLookupByLibrary.simpleMessage("Casting"),
    "cellular": MessageLookupByLibrary.simpleMessage("Cellular"),
    "certificateNotTrusted": MessageLookupByLibrary.simpleMessage(
      "The server\'s security certificate is not trusted.",
    ),
    "changeHomeAddress": MessageLookupByLibrary.simpleMessage(
      "Change home address",
    ),
    "changeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Change remote address",
    ),
    "changelog": MessageLookupByLibrary.simpleMessage("Changelog"),
    "chooseWhichArtistsToBrowse": MessageLookupByLibrary.simpleMessage(
      "Choose which artists to browse",
    ),
    "clearImageCache": MessageLookupByLibrary.simpleMessage(
      "Clear image cache",
    ),
    "clearImageCacheQuestion": MessageLookupByLibrary.simpleMessage(
      "Clear the image cache?",
    ),
    "clearImageCacheWarning": MessageLookupByLibrary.simpleMessage(
      "Artwork will be downloaded again from your server as you browse.",
    ),
    "clearQueue": MessageLookupByLibrary.simpleMessage("Clear queue"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeLyrics": MessageLookupByLibrary.simpleMessage("Close lyrics"),
    "cloudConnectNote": MessageLookupByLibrary.simpleMessage(
      "Hitting connect will either create new account or sign in to existing account.",
    ),
    "cloudSignInIntro": MessageLookupByLibrary.simpleMessage(
      "Sign in to play across your devices - start on one, carry on with another.",
    ),
    "collapseSidebar": MessageLookupByLibrary.simpleMessage("Collapse sidebar"),
    "colorTheme": MessageLookupByLibrary.simpleMessage("Colour theme"),
    "connect": MessageLookupByLibrary.simpleMessage("Connect"),
    "connectListenBrainz": MessageLookupByLibrary.simpleMessage(
      "Connect ListenBrainz",
    ),
    "connectService": m7,
    "connectedAs": m8,
    "connectedToADifferentServer": MessageLookupByLibrary.simpleMessage(
      "Connected to a different server",
    ),
    "connecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "connection": MessageLookupByLibrary.simpleMessage("Connection"),
    "connectionProblem": MessageLookupByLibrary.simpleMessage(
      "Connection problem",
    ),
    "connectionSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Jellybox Link, streaming quality, cache, downloads",
    ),
    "connectionStatus": m9,
    "contentUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Content update interval",
    ),
    "contentUpdateIntervalNote": MessageLookupByLibrary.simpleMessage(
      "How often the home page refreshes and downloaded playlists check your server for changes.",
    ),
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continue"),
    "continuityExperimental": MessageLookupByLibrary.simpleMessage(
      "This feature is currently experimental, so there might be bugs, issues, delays.",
    ),
    "continuityNotAvailable": MessageLookupByLibrary.simpleMessage(
      "Continuity not available",
    ),
    "continuityNotYet": MessageLookupByLibrary.simpleMessage(
      "What\'s not working currently - you can\'t wake up a sleeping phone. If your phone plays music - you can control it even if the phone is in locked mode, but if you paused playback or the app wasn\'t running at all - currently there\'s no way to turn it on and start playback. This will be added in upcoming releases.",
    ),
    "continuityPrivacy": MessageLookupByLibrary.simpleMessage(
      "NO data is shared with 3rd parties. Your content stays on your devices, and this tool just orchestrates which device plays now and sends Item IDs between devices.",
    ),
    "continuityRemoteControl": MessageLookupByLibrary.simpleMessage(
      "This feature also allows you to remotely control your other connected devices - playback, position, queue, volume.",
    ),
    "continuityReport": MessageLookupByLibrary.simpleMessage(
      "Please report any issues in Discord or via GitHub issues.",
    ),
    "continuityWhatItDoes": MessageLookupByLibrary.simpleMessage(
      "Thanks for trying the continuity feature. This feature allows you to transfer playback between your connected devices - phones, desktops, etc.",
    ),
    "copied": MessageLookupByLibrary.simpleMessage("Copied"),
    "cornerRounding": MessageLookupByLibrary.simpleMessage("Corner rounding"),
    "couldNotCreatePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not create the playlist",
    ),
    "couldNotLoadLyrics": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load lyrics",
    ),
    "couldNotLoadSection": MessageLookupByLibrary.simpleMessage(
      "Could not load this section.",
    ),
    "couldNotLoadThisAlbum": MessageLookupByLibrary.simpleMessage(
      "Could not load this album.",
    ),
    "couldNotOpen": m10,
    "couldNotQueue": m11,
    "couldNotStartInstantMixFor": m12,
    "couldNotStartMixFor": m13,
    "couldNotStartPlaying": m14,
    "couldNotTakeOver": MessageLookupByLibrary.simpleMessage(
      "Could not take over",
    ),
    "coverOverVideoSetting": MessageLookupByLibrary.simpleMessage(
      "Show cover art over video background",
    ),
    "createGithubIssue": MessageLookupByLibrary.simpleMessage(
      "Create a GitHub issue",
    ),
    "createGithubIssueSubtitle": MessageLookupByLibrary.simpleMessage(
      "Report a bug or request a feature",
    ),
    "createKeyOnRocksky": MessageLookupByLibrary.simpleMessage(
      "Create a key on rocksky.app",
    ),
    "createPlaylist": MessageLookupByLibrary.simpleMessage("Create playlist"),
    "currentOnlineDevices": m15,
    "dateAdded": MessageLookupByLibrary.simpleMessage("Date Added"),
    "dateLiked": MessageLookupByLibrary.simpleMessage("Date Liked"),
    "daysCount": m16,
    "defaultBrowseTab": MessageLookupByLibrary.simpleMessage(
      "Default browse tab",
    ),
    "defaultStartPage": MessageLookupByLibrary.simpleMessage(
      "Default start page",
    ),
    "deleteDownloadedNameQuestion": m17,
    "deleteNameQuestion": m18,
    "deletePlaylist": MessageLookupByLibrary.simpleMessage("Delete playlist"),
    "deviceListSentThankYou": MessageLookupByLibrary.simpleMessage(
      "Device list sent. Thank you!",
    ),
    "deviceNameLabel": m19,
    "deviceNameNote": MessageLookupByLibrary.simpleMessage(
      "Name of this device in the continuity device picker.",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disableAutoGeneratedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Disable auto-generated playlists",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "discNumber": m20,
    "discogsArtist": MessageLookupByLibrary.simpleMessage("Discogs artist"),
    "discogsMaster": MessageLookupByLibrary.simpleMessage("Discogs master"),
    "discogsRelease": MessageLookupByLibrary.simpleMessage("Discogs release"),
    "disconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "discordAlbumArtNote": MessageLookupByLibrary.simpleMessage(
      "Covers are looked up on MusicBrainz by album and artist, so they can differ from the artwork on your server.",
    ),
    "discordAlbumArtSetting": MessageLookupByLibrary.simpleMessage(
      "Show album covers on Discord",
    ),
    "discordPresenceSetting": MessageLookupByLibrary.simpleMessage(
      "Share what I am listening to on Discord",
    ),
    "discover": MessageLookupByLibrary.simpleMessage("Discover"),
    "discoverMusicOn": m21,
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "donate": MessageLookupByLibrary.simpleMessage("Donate"),
    "donateSubtitle": MessageLookupByLibrary.simpleMessage(
      "This will help me to buy new devices to develop for and test on",
    ),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadLocationNote": MessageLookupByLibrary.simpleMessage(
      "You can change this only when you have no downloads.",
    ),
    "downloadQuality": MessageLookupByLibrary.simpleMessage("Download quality"),
    "downloadQualityNote": MessageLookupByLibrary.simpleMessage(
      "Songs above the limit are converted by your server before they are saved. Applies to new downloads only.",
    ),
    "downloadSyncNote": MessageLookupByLibrary.simpleMessage(
      "Downloaded playlists follow your server: new songs are downloaded and removed songs are deleted. Otherwise this only happens on Wi-Fi.",
    ),
    "downloadSyncOnCellularSetting": MessageLookupByLibrary.simpleMessage(
      "Update downloaded playlists on cellular",
    ),
    "downloadTo": MessageLookupByLibrary.simpleMessage("Download to"),
    "downloads": MessageLookupByLibrary.simpleMessage("Downloads"),
    "downloadsDeletedNote": m22,
    "downloadsStillAvailable": MessageLookupByLibrary.simpleMessage(
      "Downloads are still available",
    ),
    "editCover": MessageLookupByLibrary.simpleMessage("Edit cover"),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "emailMe": MessageLookupByLibrary.simpleMessage("Email me"),
    "emptyCache": MessageLookupByLibrary.simpleMessage("Empty cache"),
    "emptyCacheQuestion": MessageLookupByLibrary.simpleMessage(
      "Empty the cache?",
    ),
    "emptyCacheWarning": MessageLookupByLibrary.simpleMessage(
      "Tracks cached ahead for offline playback will be deleted.",
    ),
    "enableBrowseTab": m23,
    "enablePins": MessageLookupByLibrary.simpleMessage("Enable pins"),
    "enabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "enterAServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "enterTheServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter the server address.",
    ),
    "eps": MessageLookupByLibrary.simpleMessage("EPs"),
    "errorWithDetails": m24,
    "exitStudioMode": MessageLookupByLibrary.simpleMessage("Exit studio mode"),
    "expandSidebar": MessageLookupByLibrary.simpleMessage("Expand sidebar"),
    "experimental": MessageLookupByLibrary.simpleMessage("experimental"),
    "expired": MessageLookupByLibrary.simpleMessage("Expired"),
    "expires": MessageLookupByLibrary.simpleMessage("Expires"),
    "fanartArtistBackgroundsSetting": MessageLookupByLibrary.simpleMessage(
      "Show fanart.tv backgrounds on artist pages",
    ),
    "fast": MessageLookupByLibrary.simpleMessage("Fast"),
    "favourites": MessageLookupByLibrary.simpleMessage("Favourites"),
    "floating": MessageLookupByLibrary.simpleMessage("Floating"),
    "flowTuning": MessageLookupByLibrary.simpleMessage("Flow tuning"),
    "fluid": MessageLookupByLibrary.simpleMessage("Fluid"),
    "forgetMixesDebug": MessageLookupByLibrary.simpleMessage(
      "Forget mixes, restart to re-sync (debug)",
    ),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Forgot password?"),
    "frequentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Frequently played",
    ),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "generalSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "DLNA devices",
    ),
    "generalSettingsSummaryWithWindow": MessageLookupByLibrary.simpleMessage(
      "Closing the window, DLNA devices",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getTokenFromListenBrainz": MessageLookupByLibrary.simpleMessage(
      "Get your token from listenbrainz.org",
    ),
    "gigabytesLabel": m25,
    "goToAlbum": MessageLookupByLibrary.simpleMessage("Go to album"),
    "goToArtist": MessageLookupByLibrary.simpleMessage("Go to artist"),
    "gotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "hard": MessageLookupByLibrary.simpleMessage("Hard"),
    "hardEdges": MessageLookupByLibrary.simpleMessage("Hard edges"),
    "hide": MessageLookupByLibrary.simpleMessage("Hide"),
    "hideContinuityInCastPickerSetting": MessageLookupByLibrary.simpleMessage(
      "Hide continuity from cast selector",
    ),
    "hideFavourites": MessageLookupByLibrary.simpleMessage("Hide favourites"),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "hideQueue": MessageLookupByLibrary.simpleMessage("Hide queue"),
    "hideRecentReleases": MessageLookupByLibrary.simpleMessage(
      "Hide recent releases",
    ),
    "hideRecentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Hide recently played",
    ),
    "hideSongRatings": MessageLookupByLibrary.simpleMessage(
      "Hide song ratings",
    ),
    "hideToTray": MessageLookupByLibrary.simpleMessage("Hide to tray"),
    "home": MessageLookupByLibrary.simpleMessage("Home"),
    "homeAddress": MessageLookupByLibrary.simpleMessage("Home address"),
    "homeAddressDescription": MessageLookupByLibrary.simpleMessage(
      "The main address of this server. Change it when the server moved to a new IP or domain; you stay signed in.",
    ),
    "homePage": MessageLookupByLibrary.simpleMessage("Home Page"),
    "homePageRefreshed": MessageLookupByLibrary.simpleMessage(
      "Home page refreshed",
    ),
    "homeSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Rows and pins on the home page",
    ),
    "imageCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Image cache cleared",
    ),
    "infinite": MessageLookupByLibrary.simpleMessage("Infinite"),
    "infiniteFloating": MessageLookupByLibrary.simpleMessage(
      "Infinite floating",
    ),
    "infinitePlayback": MessageLookupByLibrary.simpleMessage(
      "Infinite playback",
    ),
    "infinitePlaybackNote": MessageLookupByLibrary.simpleMessage(
      "When the queue is about to end, adds songs similar to what you have been playing. Paused while repeat is on.",
    ),
    "integrations": MessageLookupByLibrary.simpleMessage("Integrations"),
    "integrationsSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Scrobbling, artwork, Lidarr, Companion",
    ),
    "interfaceSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Start page, browse lists, colours",
    ),
    "interfaceTitle": MessageLookupByLibrary.simpleMessage("Interface"),
    "internalStorage": MessageLookupByLibrary.simpleMessage("Internal storage"),
    "invalidApiKey": MessageLookupByLibrary.simpleMessage(
      "The server did not accept this API key.",
    ),
    "invalidCredentials": MessageLookupByLibrary.simpleMessage(
      "Incorrect login or password",
    ),
    "isPublic": MessageLookupByLibrary.simpleMessage("Is public"),
    "issuedBy": MessageLookupByLibrary.simpleMessage("Issued by"),
    "issuedTo": MessageLookupByLibrary.simpleMessage("Issued to"),
    "jellyboxCantConnect": MessageLookupByLibrary.simpleMessage(
      "JellyBox can\'t connect to your server",
    ),
    "joinDiscord": MessageLookupByLibrary.simpleMessage("Join Discord"),
    "joinDiscordSubtitle": MessageLookupByLibrary.simpleMessage(
      "Chat with the me (Alex, the developer) and other users",
    ),
    "kbpsLabel": m26,
    "keepTheScreenOn": MessageLookupByLibrary.simpleMessage(
      "Keep the screen on",
    ),
    "koitoApiKeyIntro": MessageLookupByLibrary.simpleMessage(
      "Create an API key in Koito under Settings → API Keys and paste it here.",
    ),
    "landscapePlayer": MessageLookupByLibrary.simpleMessage("Landscape player"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "left": MessageLookupByLibrary.simpleMessage("Left"),
    "leftSide": MessageLookupByLibrary.simpleMessage("Left side"),
    "letterRulerSetting": MessageLookupByLibrary.simpleMessage(
      "Show A–Z index on browse lists sorted by name",
    ),
    "libraries": MessageLookupByLibrary.simpleMessage("Libraries"),
    "librariesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load your libraries.",
    ),
    "librariesOfflineMessage": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so your libraries can\'t be loaded.",
    ),
    "library": MessageLookupByLibrary.simpleMessage("Library"),
    "lidarrHideAddButtonSetting": MessageLookupByLibrary.simpleMessage(
      "Hide \"Add to Lidarr\"",
    ),
    "like": MessageLookupByLibrary.simpleMessage("Like"),
    "liked": MessageLookupByLibrary.simpleMessage("Liked"),
    "likedSongs": MessageLookupByLibrary.simpleMessage("Liked songs"),
    "likedSongsNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Liked songs are not downloaded.",
    ),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "liveCoverArt": MessageLookupByLibrary.simpleMessage("Live cover art"),
    "loadMore": MessageLookupByLibrary.simpleMessage("Load more…"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "logOut": MessageLookupByLibrary.simpleMessage("Log out"),
    "logOutOfAllServers": MessageLookupByLibrary.simpleMessage(
      "Log out of all servers",
    ),
    "logOutOfName": m27,
    "logOutOfServer": m28,
    "logOutOfThisServer": MessageLookupByLibrary.simpleMessage(
      "Log out of this server",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "loginToLastProfile": MessageLookupByLibrary.simpleMessage(
      "Login to last profile",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "look": MessageLookupByLibrary.simpleMessage("Look"),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lrclibLyricsNote": MessageLookupByLibrary.simpleMessage(
      "When your server has no lyrics for a song, looks them up on lrclib.net, a free public lyrics library.",
    ),
    "lrclibLyricsSetting": MessageLookupByLibrary.simpleMessage(
      "Find missing lyrics on LRCLIB",
    ),
    "lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "lyricsBlur": MessageLookupByLibrary.simpleMessage("Blur of other lines"),
    "lyricsTextAlignment": MessageLookupByLibrary.simpleMessage(
      "Lyrics text alignment",
    ),
    "lyricsTextSize": MessageLookupByLibrary.simpleMessage("Lyrics text size"),
    "madeForYou": MessageLookupByLibrary.simpleMessage("Made for you"),
    "manualDlnaDevicesNote": MessageLookupByLibrary.simpleMessage(
      "Adds an option to the cast picker to add a DLNA device by its address, for networks where devices are not found automatically, such as Tailscale or another VPN.",
    ),
    "manualDlnaDevicesSetting": MessageLookupByLibrary.simpleMessage(
      "Allow adding DLNA devices via direct URL",
    ),
    "medium": MessageLookupByLibrary.simpleMessage("Medium"),
    "megabytesLabel": m29,
    "middle": MessageLookupByLibrary.simpleMessage("Middle"),
    "minimal": MessageLookupByLibrary.simpleMessage("Minimal"),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimize"),
    "minutesAbbreviated": m30,
    "minutesCount": m31,
    "minutesShort": m32,
    "mixNoLongerAvailable": MessageLookupByLibrary.simpleMessage(
      "This mix is no longer available",
    ),
    "mixOrder": MessageLookupByLibrary.simpleMessage("Mix order"),
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "moreFrom": m33,
    "mostPlayedLast30Days": MessageLookupByLibrary.simpleMessage(
      "Most played in the last 30 days",
    ),
    "multiLibrarySelectionSetting": MessageLookupByLibrary.simpleMessage(
      "Allow multi-library selection",
    ),
    "multiUserSetting": MessageLookupByLibrary.simpleMessage(
      "Enable multi-user usage",
    ),
    "musicBrainzArtist": MessageLookupByLibrary.simpleMessage(
      "MusicBrainz artist",
    ),
    "musicBrainzRecording": MessageLookupByLibrary.simpleMessage(
      "MusicBrainz recording",
    ),
    "musicBrainzRelease": MessageLookupByLibrary.simpleMessage(
      "MusicBrainz release",
    ),
    "musicBrainzReleaseGroup": MessageLookupByLibrary.simpleMessage(
      "MusicBrainz release group",
    ),
    "musicBrainzTrack": MessageLookupByLibrary.simpleMessage(
      "MusicBrainz track",
    ),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "myNewPlaylist": MessageLookupByLibrary.simpleMessage("My new playlist"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameMix": m34,
    "navigation": MessageLookupByLibrary.simpleMessage("Navigation"),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "newDownloadsSavedTo": m35,
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newSmartPlaylist": MessageLookupByLibrary.simpleMessage(
      "New smart playlist",
    ),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noCastOrDlnaDevicesFound": MessageLookupByLibrary.simpleMessage(
      "No Cast or DLNA devices found on this network.",
    ),
    "noDlnaDevicesFound": MessageLookupByLibrary.simpleMessage(
      "No DLNA devices found on this network.",
    ),
    "noDownloads": MessageLookupByLibrary.simpleMessage("No downloads"),
    "noDownloadsYet": MessageLookupByLibrary.simpleMessage("No downloads yet"),
    "noFavouritesYet": MessageLookupByLibrary.simpleMessage(
      "You haven\'t favourited anything yet.",
    ),
    "noLibrariesFound": MessageLookupByLibrary.simpleMessage(
      "No libraries found :(",
    ),
    "noLogYet": MessageLookupByLibrary.simpleMessage("There is no log yet"),
    "noLyricsForThisTrack": MessageLookupByLibrary.simpleMessage(
      "No lyrics for this track",
    ),
    "noMixAvailableFor": m36,
    "noResults": MessageLookupByLibrary.simpleMessage("No results"),
    "noResultsFor": m37,
    "noSongsFoundFor": m38,
    "noSongsInThisAlbum": MessageLookupByLibrary.simpleMessage(
      "No songs in this album",
    ),
    "noSongsMatch": MessageLookupByLibrary.simpleMessage("No songs match."),
    "noSongsYet": MessageLookupByLibrary.simpleMessage(
      "There\'s no songs yet.",
    ),
    "none": MessageLookupByLibrary.simpleMessage("None"),
    "normal": MessageLookupByLibrary.simpleMessage("Normal"),
    "notAvailableOffline": MessageLookupByLibrary.simpleMessage(
      "Not available offline",
    ),
    "notNow": MessageLookupByLibrary.simpleMessage("Not now"),
    "nothingFound": MessageLookupByLibrary.simpleMessage("Nothing found"),
    "nothingHereYet": MessageLookupByLibrary.simpleMessage("Nothing here yet."),
    "nothingInQueue": MessageLookupByLibrary.simpleMessage("Nothing in queue"),
    "nothingPlayedLast30Days": MessageLookupByLibrary.simpleMessage(
      "Nothing played in the last 30 days.",
    ),
    "nothingPlaying": MessageLookupByLibrary.simpleMessage("Nothing playing"),
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to download",
    ),
    "nothingToPlayIn": m39,
    "nothingToQueueIn": m40,
    "nowPlayingHaloSetting": MessageLookupByLibrary.simpleMessage(
      "Enable halo effect for currently playing media",
    ),
    "off": MessageLookupByLibrary.simpleMessage("Off"),
    "offline": MessageLookupByLibrary.simpleMessage("Offline"),
    "offlineAlbumNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "You\'re offline and this album isn\'t downloaded.",
    ),
    "offlineFavouritesNotice": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. Your favourites will be back once the server is reachable.",
    ),
    "offlineGenreNotice": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This genre needs a connection.",
    ),
    "offlineLibraryNotice": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. Your library will be back once the server is reachable.",
    ),
    "offlineModeToggleNote": MessageLookupByLibrary.simpleMessage(
      "Adds a button on the home page that stops all streaming, downloads and caching. Only downloaded songs play while it is on.",
    ),
    "offlineModeToggleSetting": MessageLookupByLibrary.simpleMessage(
      "Show offline mode toggle",
    ),
    "offlineOnlyDownloads": MessageLookupByLibrary.simpleMessage(
      "Offline — only downloads are available",
    ),
    "offlinePlaylistsNotice": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so playlists need a connection.",
    ),
    "offlineSearchNotice": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so search needs a connection.",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("OK"),
    "onClose": MessageLookupByLibrary.simpleMessage("On close"),
    "onRepeat": MessageLookupByLibrary.simpleMessage("On repeat"),
    "open": MessageLookupByLibrary.simpleMessage("Open"),
    "openDownloads": MessageLookupByLibrary.simpleMessage("Open downloads"),
    "openJellyboxToConnect": MessageLookupByLibrary.simpleMessage(
      "Open JellyBox to connect to your server",
    ),
    "openOnIphoneToStart": MessageLookupByLibrary.simpleMessage(
      "Open JellyBox on your iPhone to get started",
    ),
    "original": MessageLookupByLibrary.simpleMessage("Original"),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "paletteSettings": MessageLookupByLibrary.simpleMessage("Palette settings"),
    "panelTranslucentSetting": MessageLookupByLibrary.simpleMessage(
      "Make panels semi-transparent",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pasteListenBrainzToken": MessageLookupByLibrary.simpleMessage(
      "Paste the user token from your ListenBrainz settings.",
    ),
    "perAlbum": MessageLookupByLibrary.simpleMessage("Per album"),
    "perSong": MessageLookupByLibrary.simpleMessage("Per song"),
    "pins": MessageLookupByLibrary.simpleMessage("Pins"),
    "pinsLongevity": MessageLookupByLibrary.simpleMessage("Pins longevity"),
    "pinsLongevityNote": MessageLookupByLibrary.simpleMessage(
      "Auto expire pins to keep it always fresh.",
    ),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAlbum": MessageLookupByLibrary.simpleMessage("Play album"),
    "playAll": MessageLookupByLibrary.simpleMessage("Play all"),
    "playArtist": MessageLookupByLibrary.simpleMessage("Play artist"),
    "playDisc": MessageLookupByLibrary.simpleMessage("Play disc"),
    "playGenre": MessageLookupByLibrary.simpleMessage("Play genre"),
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnADevice": MessageLookupByLibrary.simpleMessage("Play on a device"),
    "playPlaylist": MessageLookupByLibrary.simpleMessage("Play playlist"),
    "playShuffle": MessageLookupByLibrary.simpleMessage("Play shuffle"),
    "playback": MessageLookupByLibrary.simpleMessage("Playback"),
    "player": MessageLookupByLibrary.simpleMessage("Player"),
    "playerSettingsSummaryDesktop": MessageLookupByLibrary.simpleMessage(
      "Studio Mode and lyrics",
    ),
    "playerSettingsSummaryMobile": MessageLookupByLibrary.simpleMessage(
      "Landscape player and lyrics",
    ),
    "playing": MessageLookupByLibrary.simpleMessage("Playing"),
    "playingNext": MessageLookupByLibrary.simpleMessage("Playing next"),
    "playingOn": m41,
    "playingOnADifferentServer": MessageLookupByLibrary.simpleMessage(
      "Playing on a different server",
    ),
    "playingOnChooseDevice": m42,
    "playlist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "playlistName": MessageLookupByLibrary.simpleMessage("Playlist name"),
    "playlistNoSongsYet": MessageLookupByLibrary.simpleMessage(
      "This playlist has no songs yet.",
    ),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playlistsCount": m43,
    "pluginOutOfDateNotice": MessageLookupByLibrary.simpleMessage(
      "The JellyBox Relay plugin on this server is out of date. A server admin can update it under Dashboard → Plugins.",
    ),
    "privacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "queueCache": MessageLookupByLibrary.simpleMessage("Queue cache"),
    "queueIsEmpty": MessageLookupByLibrary.simpleMessage("Queue is empty"),
    "quickConnectExpired": MessageLookupByLibrary.simpleMessage(
      "The Quick Connect code expired. Try again.",
    ),
    "quickConnectInstructions": MessageLookupByLibrary.simpleMessage(
      "On a device where you are already signed in, open Quick Connect in your user settings and enter this code.",
    ),
    "quickConnectUnavailable": MessageLookupByLibrary.simpleMessage(
      "Quick Connect is not available on this server.",
    ),
    "random": MessageLookupByLibrary.simpleMessage("Random"),
    "rating": MessageLookupByLibrary.simpleMessage("Rating"),
    "readMore": MessageLookupByLibrary.simpleMessage("Read more"),
    "rebuildMixesDebug": MessageLookupByLibrary.simpleMessage(
      "Rebuild mixes (debug)",
    ),
    "recentReleases": MessageLookupByLibrary.simpleMessage("Recent releases"),
    "recentReleasesNote": MessageLookupByLibrary.simpleMessage(
      "Albums ordered by release year, so new music stays visible when older albums are added to the library.",
    ),
    "recentReleasesTintedSetting": MessageLookupByLibrary.simpleMessage(
      "Colour cards from cover art",
    ),
    "recentlyAdded": MessageLookupByLibrary.simpleMessage("Recently added"),
    "recentlyPlayed": MessageLookupByLibrary.simpleMessage("Recently played"),
    "refreshNow": MessageLookupByLibrary.simpleMessage("Refresh now"),
    "relayNoPassword": MessageLookupByLibrary.simpleMessage(
      "Remote access needs a password on your Jellyfin user.",
    ),
    "relayNotAssigned": MessageLookupByLibrary.simpleMessage(
      "Your Jellyfin user has no remote access seat. Ask the server\'s owner to give you one.",
    ),
    "relayNotSetUp": MessageLookupByLibrary.simpleMessage(
      "No remote access address for this server yet.",
    ),
    "relayPlanFull": MessageLookupByLibrary.simpleMessage(
      "This server\'s Jellybox Cloud plan has no free seat for your user. Ask the owner to make room.",
    ),
    "rememberLyricsMode": MessageLookupByLibrary.simpleMessage(
      "Remember lyrics mode",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteAccessNotWorking": MessageLookupByLibrary.simpleMessage(
      "Remote access isn\'t working right now. The server may be off, or remote access was turned off for you. The server\'s owner can see why in Jellyfin under Dashboard → Plugins → JellyBox Remote Access.",
    ),
    "remoteAddress": MessageLookupByLibrary.simpleMessage("Remote address"),
    "remoteAddressDescription": MessageLookupByLibrary.simpleMessage(
      "A second address for the same server, such as a Tailscale, WireGuard or reverse proxy URL. Jellybox uses the home address when it answers and switches to this one when it does not.",
    ),
    "removeDownload": MessageLookupByLibrary.simpleMessage("Remove download"),
    "removeDownloadNotUpdated": MessageLookupByLibrary.simpleMessage(
      "Remove download (it isn\'t updated)",
    ),
    "removeDownloadsFirst": MessageLookupByLibrary.simpleMessage(
      "Remove your downloads first",
    ),
    "removeDownloadsFirstBody": m44,
    "removeFromFavourites": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Remove from playlist",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "removeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Remove remote address",
    ),
    "removedFromDownloads": m45,
    "removedFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Successfully removed item from playlist",
    ),
    "renameThisDevice": MessageLookupByLibrary.simpleMessage(
      "Rename this device",
    ),
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "repeatAll": MessageLookupByLibrary.simpleMessage("Repeat all"),
    "repeatOne": MessageLookupByLibrary.simpleMessage("Repeat one"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "right": MessageLookupByLibrary.simpleMessage("Right"),
    "rightSide": MessageLookupByLibrary.simpleMessage("Right side"),
    "rockskyApiKeyIntro": MessageLookupByLibrary.simpleMessage(
      "Create an API key on rocksky.app under API Applications and paste it here.",
    ),
    "rows": MessageLookupByLibrary.simpleMessage("Rows"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "sdCard": MessageLookupByLibrary.simpleMessage("SD card"),
    "sdCardMissing": MessageLookupByLibrary.simpleMessage("SD card (missing)"),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "searchFailedTryAgain": MessageLookupByLibrary.simpleMessage(
      "Search failed. Try again.",
    ),
    "seasonalEffectsSetting": MessageLookupByLibrary.simpleMessage(
      "Holiday touches (snow, Santa hat, snowman, greetings)",
    ),
    "selectAPlaylist": MessageLookupByLibrary.simpleMessage(
      "Select a playlist",
    ),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "selfSignedCertificate": m46,
    "sendAppLog": MessageLookupByLibrary.simpleMessage("Send the app log"),
    "separatePage": MessageLookupByLibrary.simpleMessage("Separate page"),
    "serverAlreadyAdded": MessageLookupByLibrary.simpleMessage(
      "This server is already added.",
    ),
    "serverSpeaksMultipleApis": MessageLookupByLibrary.simpleMessage(
      "This server speaks more than one API",
    ),
    "serverUrl": MessageLookupByLibrary.simpleMessage("Server URL"),
    "serverUrlAndLoginRequired": MessageLookupByLibrary.simpleMessage(
      "Server URL and login are required",
    ),
    "serverUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "Server URL is invalid. Try something like 192.168.1.10:8096 or jellyfin.example.com",
    ),
    "serverUrlRequired": MessageLookupByLibrary.simpleMessage(
      "Server URL is required",
    ),
    "servers": MessageLookupByLibrary.simpleMessage("Servers"),
    "serversSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Accounts and addresses",
    ),
    "setUpRelayPlugin": MessageLookupByLibrary.simpleMessage(
      "Set up the JellyBox Relay plugin",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "shadow": MessageLookupByLibrary.simpleMessage("Shadow"),
    "share": MessageLookupByLibrary.simpleMessage("Share"),
    "shareDeviceListWithDeveloper": MessageLookupByLibrary.simpleMessage(
      "Share this device list with the developer",
    ),
    "shareDevicesDialogBody": m47,
    "shareWhatJellyboxFound": MessageLookupByLibrary.simpleMessage(
      "Share what JellyBox found?",
    ),
    "showAlbumsAs": MessageLookupByLibrary.simpleMessage("Show albums as"),
    "showAllSongs": m48,
    "showAppLog": MessageLookupByLibrary.simpleMessage("Show the app log"),
    "showHiddenLiveCovers": m49,
    "showInLandscapeMode": MessageLookupByLibrary.simpleMessage(
      "Show in landscape mode",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("Show less"),
    "showLyrics": MessageLookupByLibrary.simpleMessage("Show lyrics"),
    "showOnAlbumPage": MessageLookupByLibrary.simpleMessage(
      "Show on album page",
    ),
    "showOnPlayingNow": MessageLookupByLibrary.simpleMessage(
      "Show on Playing now",
    ),
    "shuffle": MessageLookupByLibrary.simpleMessage("Shuffle"),
    "shuffleOn": MessageLookupByLibrary.simpleMessage("Shuffle on"),
    "shufflePlay": MessageLookupByLibrary.simpleMessage("Shuffle play"),
    "sidebarAndPlayer": MessageLookupByLibrary.simpleMessage(
      "Sidebar and player",
    ),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInAgain": MessageLookupByLibrary.simpleMessage("Sign in again"),
    "signInOnYourPhone": MessageLookupByLibrary.simpleMessage(
      "Sign in on your phone",
    ),
    "signInToStartListening": MessageLookupByLibrary.simpleMessage(
      "Sign in to start listening",
    ),
    "signedOutOfThisServer": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of this server.",
    ),
    "singles": MessageLookupByLibrary.simpleMessage("Singles"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTimerAt": MessageLookupByLibrary.simpleMessage("at"),
    "sleepTimerStopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "sleepTimerTracks": MessageLookupByLibrary.simpleMessage("tracks"),
    "slow": MessageLookupByLibrary.simpleMessage("Slow"),
    "smartPlaylists": MessageLookupByLibrary.simpleMessage("Smart playlists"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Uff! Something went wrong...",
    ),
    "song": MessageLookupByLibrary.simpleMessage("Song"),
    "songWithArtist": m50,
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsCount": m51,
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "sortBy": MessageLookupByLibrary.simpleMessage("Sort by"),
    "soundsLike": MessageLookupByLibrary.simpleMessage("Sounds like"),
    "startAlbumMix": MessageLookupByLibrary.simpleMessage("Start album mix"),
    "startArtistMix": MessageLookupByLibrary.simpleMessage("Start artist mix"),
    "startGenreMix": MessageLookupByLibrary.simpleMessage("Start genre mix"),
    "startGenreRadio": MessageLookupByLibrary.simpleMessage(
      "Start genre radio",
    ),
    "startSongMix": MessageLookupByLibrary.simpleMessage("Start song mix"),
    "stopDownload": MessageLookupByLibrary.simpleMessage("Stop download"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "storageFreeOfTotal": m52,
    "streaming": MessageLookupByLibrary.simpleMessage("Streaming"),
    "streamingQuality": MessageLookupByLibrary.simpleMessage(
      "Streaming quality",
    ),
    "streamingQualityLimitNote": MessageLookupByLibrary.simpleMessage(
      "Songs above the limit are converted by your server. Changes apply from the next song.",
    ),
    "streamingQualityNote": MessageLookupByLibrary.simpleMessage(
      "Songs above the limit are converted by your server. Changes apply from the next song. Downloads always keep the original quality.",
    ),
    "streamingQualityOnCellular": MessageLookupByLibrary.simpleMessage(
      "Streaming quality on cellular",
    ),
    "streamingQualityOnWifi": MessageLookupByLibrary.simpleMessage(
      "Streaming quality on Wi-Fi",
    ),
    "studioMode": MessageLookupByLibrary.simpleMessage("Studio Mode"),
    "studioModeFullscreenSetting": MessageLookupByLibrary.simpleMessage(
      "Make player full screen when Studio Mode enabled",
    ),
    "studioModeKeepScreenOnNote": MessageLookupByLibrary.simpleMessage(
      "Applies while Studio Mode is open.",
    ),
    "studioModeTooltip": MessageLookupByLibrary.simpleMessage("Studio mode"),
    "successfullyAddedToPlaylist": MessageLookupByLibrary.simpleMessage(
      "Successfully added to playlist",
    ),
    "successfullyDeletedAlbum": MessageLookupByLibrary.simpleMessage(
      "Successfully deleted album",
    ),
    "successfullyDeletedPlaylist": MessageLookupByLibrary.simpleMessage(
      "Successfully deleted playlist",
    ),
    "support": MessageLookupByLibrary.simpleMessage("Support"),
    "supportEmailSubject": MessageLookupByLibrary.simpleMessage(
      "JellyBox support",
    ),
    "supportIntro": MessageLookupByLibrary.simpleMessage(
      "Questions, problems or ideas? Get in touch. Please try to report as much details as possible - that will help me to identify issue and help you with resolving it.",
    ),
    "supportSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Email, app log, Discord, GitHub",
    ),
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "system": MessageLookupByLibrary.simpleMessage("System"),
    "tapCodeToCopy": MessageLookupByLibrary.simpleMessage(
      "Tap the code to copy it",
    ),
    "tapToConnect": MessageLookupByLibrary.simpleMessage("Tap to connect"),
    "telemetryNote": MessageLookupByLibrary.simpleMessage(
      "Jellybox counts app launches and sends crash reports to help fix bugs. Nothing about your library or listening is collected.",
    ),
    "telemetryOptOutSetting": MessageLookupByLibrary.simpleMessage(
      "Opt out of analytics and crash reports",
    ),
    "theAudioDbAlbum": MessageLookupByLibrary.simpleMessage("TheAudioDB album"),
    "theAudioDbArtist": MessageLookupByLibrary.simpleMessage(
      "TheAudioDB artist",
    ),
    "thisActionNeedsAConnection": MessageLookupByLibrary.simpleMessage(
      "This action needs a connection",
    ),
    "thisDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "title": MessageLookupByLibrary.simpleMessage("Title"),
    "trust": MessageLookupByLibrary.simpleMessage("Trust"),
    "trustFromNowOn": m53,
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelNotAnswering": MessageLookupByLibrary.simpleMessage(
      "Remote access is set up, but the tunnel is not answering.",
    ),
    "tunnelReady": MessageLookupByLibrary.simpleMessage(
      "Remote access is set up and the tunnel is ready.",
    ),
    "tv": MessageLookupByLibrary.simpleMessage("TV"),
    "tvMode": MessageLookupByLibrary.simpleMessage("TV mode"),
    "tvModeNote": MessageLookupByLibrary.simpleMessage(
      "Auto turns it on in Plasma Bigscreen. Restart JellyBox to apply.",
    ),
    "ui": MessageLookupByLibrary.simpleMessage("UI"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "untrustedCertificate": MessageLookupByLibrary.simpleMessage(
      "Untrusted certificate",
    ),
    "unverifiableCertificate": m54,
    "updateAvailable": m55,
    "useVideoCoversSetting": MessageLookupByLibrary.simpleMessage(
      "Use video covers when available",
    ),
    "userOnServer": m56,
    "userToken": MessageLookupByLibrary.simpleMessage("User token"),
    "versionBuildLabel": m57,
    "versionLabel": m58,
    "viewOn": MessageLookupByLibrary.simpleMessage("View on"),
    "volumeNormalization": MessageLookupByLibrary.simpleMessage(
      "Volume normalization",
    ),
    "volumeNormalizationNote": MessageLookupByLibrary.simpleMessage(
      "Turns loud songs down so everything plays at a similar volume. Uses the loudness your server measured: Jellyfin 10.9 or newer, or ReplayGain tags on Navidrome. Per album keeps the volume differences inside an album. This device only, not when casting.",
    ),
    "waitForDownloadsToFinish": MessageLookupByLibrary.simpleMessage(
      "Wait for the current downloads to finish first",
    ),
    "waitingForApproval": MessageLookupByLibrary.simpleMessage(
      "Waiting for approval",
    ),
    "wakingUp": MessageLookupByLibrary.simpleMessage("Waking up…"),
    "whatsNew": MessageLookupByLibrary.simpleMessage("What\'s new"),
    "whileCharging": MessageLookupByLibrary.simpleMessage("While charging"),
    "whosListening": MessageLookupByLibrary.simpleMessage("Who\'s listening?"),
    "wifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "window": MessageLookupByLibrary.simpleMessage("Window"),
    "yes": MessageLookupByLibrary.simpleMessage("Yes"),
    "youMayAlsoLike": MessageLookupByLibrary.simpleMessage("You may also like"),
    "yourDevice": MessageLookupByLibrary.simpleMessage("Your device"),
  };
}

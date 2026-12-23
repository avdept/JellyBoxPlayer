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

  static String m0(names) => "Added ${names}. Pick it from the cast menu.";

  static String m1(count) =>
      "${Intl.plural(count, one: 'Added 1 song to playlist', other: 'Added ${count} songs to playlist')}";

  static String m2(name) => "Added \"${name}\" to Lidarr";

  static String m3(address, service) => "${address} is not a ${service} server";

  static String m4(count) =>
      "${Intl.plural(count, one: '${count} album', other: '${count} albums')}";

  static String m5(name) => "${name} API";

  static String m6(version) => "App version: ${version}";

  static String m7(title) => "Ask Lidarr to search for ${title} again?";

  static String m8(name) => "Based on ${name}";

  static String m9(deviceName) =>
      "Unable to cast to ${deviceName} — switched back to this device.";

  static String m10(deviceName) =>
      "${deviceName} is now playing something else — switched back to this device.";

  static String m11(deviceName) =>
      "${deviceName} did not take the whole queue, so this device sends it one song at a time. Playback may stop when the phone locks.";

  static String m12(count) =>
      "${Intl.plural(count, one: 'Checked 1 song…', other: 'Checked ${count} songs…')}";

  static String m13(status) =>
      "The companion answered with an error (${status}).";

  static String m14(service) => "Connect ${service}";

  static String m15(name) => "Connected as ${name}";

  static String m16(url) => "Connected to ${url}";

  static String m17(url, version) => "Connected to ${url} (v${version})";

  static String m18(error) => "Connecting failed: ${error}";

  static String m19(status) => "Connection: ${status}";

  static String m20(email) => "Continue as ${email}";

  static String m21(name) => "Could not add \"${name}\" to playlist";

  static String m22(name) => "Could not open ${name}";

  static String m23(name) => "Could not open \"${name}\"";

  static String m24(name) => "Could not queue ${name}";

  static String m25(service, error) => "Could not reach ${service}: ${error}";

  static String m26(error) => "Could not read Lidarr settings: ${error}";

  static String m27(error) => "Could not save the cover: ${error}";

  static String m28(error) => "Couldn\'t save: ${error}";

  static String m29(name) => "Could not start an instant mix for \"${name}\"";

  static String m30(name) => "Could not start a mix for \"${name}\"";

  static String m31(name) => "Could not start playing \"${name}\"";

  static String m32(count) => "Current online devices: ${count}";

  static String m33(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m34(count) =>
      "${Intl.plural(count, one: '${count} day', other: '${count} days')}";

  static String m35(name) => "Delete downloaded \"${name}\"?";

  static String m36(name) => "Delete \"${name}\"?";

  static String m37(name) => "Device name: ${name}";

  static String m38(number) => "Disc ${number}";

  static String m39(name) => "Discover music on ${name}";

  static String m40(count, size) =>
      "Its ${Intl.plural(count, one: '${count} downloaded song', other: '${count} downloaded songs')} (${size}) will be deleted from this device.";

  static String m41(name) => "Enable ${name} tab";

  static String m42(service) => "Enter the address of your ${service} server";

  static String m43(kind, service) =>
      "Enter your ${service} ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}";

  static String m44(service) => "Enter a valid ${service} API URL";

  static String m45(error) => "Error: ${error}";

  static String m46(fans) => "${fans} fans";

  static String m47(count) =>
      "${Intl.plural(count, one: '${count} file', other: '${count} files')}";

  static String m48(count) =>
      "${Intl.plural(count, one: '1 file was not used.', other: '${count} files were not used.')}";

  static String m49(source) => "From ${source}";

  static String m50(count) => "${count} GB";

  static String m51(count) => "${count} h ago";

  static String m52(hours, minutes) => "${hours} h ${minutes} min";

  static String m53(hours) => "${hours} h";

  static String m54(count) =>
      "${Intl.plural(count, one: '${count} item', other: '${count} items')}";

  static String m55(kbps) => "${kbps} kbps";

  static String m56(name) =>
      "\"On opening\" playlists change on every open, so their downloads can\'t be updated. You can keep the songs of \"${name}\" that are on this device now, or remove them.";

  static String m57(year) => "Last day of ${year}";

  static String m58(error) => "Last.fm refused the connection: ${error}";

  static String m59(error) => "Last.fm refused the request: ${error}";

  static String m60(title) => "Lidarr added \"${title}\"";

  static String m61(percent) => "Adding ${percent}%";

  static String m62(title, percent) =>
      "Lidarr adds \"${title}\" at ${percent}%";

  static String m63(title) => "Lidarr could not find \"${title}\".";

  static String m64(title) => "Lidarr has \"${title}\" but does not monitor it";

  static String m65(title) => "Lidarr is searching for \"${title}\"";

  static String m66(profile) => "Metadata: ${profile}";

  static String m67(title) => "Lidarr monitors \"${title}\"";

  static String m68(title) => "Lidarr now monitors \"${title}\"";

  static String m69(profile) => "Quality: ${profile}";

  static String m70(error) => "Lidarr request failed: ${error}";

  static String m71(folder) => "Root folder: ${folder}";

  static String m72(name) => "Log out of ${name}?";

  static String m73(name) => "Log out of ${name}";

  static String m74(host) => "Looking for it at ${host}…";

  static String m75(title) => "Looking up \"${title}\" in Lidarr…";

  static String m76(count) => "${count} MB";

  static String m77(count) => "${count} min";

  static String m78(count) => "${count} min ago";

  static String m79(count) =>
      "${Intl.plural(count, one: '1 minute', other: '${count} minutes')}";

  static String m80(minutes) => "${minutes} min";

  static String m81(artist) =>
      "Monitoring the artist tells Lidarr to monitor every album by ${artist}, not only this one. Lidarr will also keep adding new releases as they come out.";

  static String m82(name) => "More from ${name}";

  static String m83(name) => "\"${name}\" is already in Lidarr";

  static String m84(name) => "${name} Mix";

  static String m85(name) => "${name} Radio";

  static String m86(name) => "${name}\'s mix";

  static String m87(name) => "New downloads are saved to ${name}";

  static String m88(host) =>
      "No DLNA device answered at ${host}. Check the address, or enter the full URL of its description file.";

  static String m89(name) => "No mix available for \"${name}\"";

  static String m90(query) => "No results for “${query}”";

  static String m91(name) => "No songs found for \"${name}\"";

  static String m92(host) => "Not reachable at ${host}";

  static String m93(url) => "Nothing answers at ${url}.";

  static String m94(name) => "Nothing to add from \"${name}\"";

  static String m95(name) => "Nothing to play for \"${name}\"";

  static String m96(name) => "Nothing to play in \"${name}\"";

  static String m97(name) => "Nothing to queue in \"${name}\"";

  static String m98(name) => "Nothing to resume in \"${name}\"";

  static String m99(date) =>
      "Downloaded songs aren\'t updated for \"On opening\" playlists. Last updated ${date}.";

  static String m100(name) => "Paired with ${name}";

  static String m101(name, url) => "Paired with ${name} (${url})";

  static String m102(name) => "Playing on ${name}";

  static String m103(name) => "Playing on ${name}. Choose a device";

  static String m104(count) =>
      "${Intl.plural(count, one: '${count} playlist', other: '${count} playlists')}";

  static String m105(name) =>
      "Downloads can be saved to ${name} only when there are no downloads on this device, including downloads from your other servers and accounts. Remove them, then change this setting.";

  static String m106(name) => "Remove ${name}?";

  static String m107(name) => "Removed \"${name}\" from downloads";

  static String m108(name) => "Removed \"${name}\"";

  static String m109(song) => "Resume · ${song}";

  static String m110(name) => "Saved \"${name}\" to your server";

  static String m111(host) =>
      "${host} uses a self-signed certificate, so its identity cannot be verified automatically.";

  static String m112(kind, service) =>
      "${service} rejected the saved ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}. Connect again with a new one.";

  static String m113(kind, service) =>
      "${service} did not accept this ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}";

  static String m114(count) =>
      "${Intl.plural(count, one: 'Send the details of the DLNA device on your network? It stays private and is only used to build proper support for different manufacturers.', other: 'Send the details of the ${count} DLNA devices on your network? It stays private and is only used to build proper support for different manufacturers.')}";

  static String m115(count) => "Show all ${count} songs";

  static String m116(count) =>
      "${Intl.plural(count, one: 'Show 1 hidden live cover', other: 'Show ${count} hidden live covers')}";

  static String m117(count) =>
      "${Intl.plural(count, one: 'At least 1 song matches', other: 'At least ${count} songs match')}";

  static String m118(count, kept) =>
      "${Intl.plural(count, one: 'At least 1 song matches, ${kept} kept', other: 'At least ${count} songs match, ${kept} kept')}";

  static String m119(count) =>
      "${Intl.plural(count, one: '1 song matches', other: '${count} songs match')}";

  static String m120(count, kept) =>
      "${Intl.plural(count, one: '1 song matches, ${kept} kept', other: '${count} songs match, ${kept} kept')}";

  static String m121(mode) => "Updates: ${mode}";

  static String m122(artist) => "Song • ${artist}";

  static String m123(count) =>
      "${Intl.plural(count, one: '${count} song', other: '${count} songs')}";

  static String m124(free, total) => "${free} free of ${total}.";

  static String m125(count) =>
      "${Intl.plural(count, one: '1 track', other: '${count} tracks')}";

  static String m126(host) =>
      "JellyBox will trust ${host} from now on, even if its certificate changes. Only continue if this is your server.";

  static String m127(defaultName) =>
      "Other devices see this name in the continuity device picker. Leave it empty to use \"${defaultName}\".";

  static String m128(name) => "${name} is now connected to your account.";

  static String m129(host) =>
      "${host} uses a certificate that cannot be verified automatically.";

  static String m130(version) => "JellyBox ${version} is available";

  static String m131(sent, total) => "Uploading ${sent} of ${total}";

  static String m132(userName, serverName) => "${userName} on ${serverName}";

  static String m133(version, build) => "Version ${version} (${build})";

  static String m134(version) => "Version ${version}";

  static String m135(source) => "View on ${source}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "aboutSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Privacy, changelog, version",
    ),
    "accounts": MessageLookupByLibrary.simpleMessage("Accounts"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addAnotherCopy": MessageLookupByLibrary.simpleMessage("Add another copy"),
    "addDlnaDevice": MessageLookupByLibrary.simpleMessage("Add DLNA device"),
    "addDlnaDeviceByAddress": MessageLookupByLibrary.simpleMessage(
      "Add DLNA device by address",
    ),
    "addDlnaDeviceNote": MessageLookupByLibrary.simpleMessage(
      "Enter the IP address of the device. If it is not found, enter the full URL of its description file instead.",
    ),
    "addFiles": MessageLookupByLibrary.simpleMessage("Add files"),
    "addFolder": MessageLookupByLibrary.simpleMessage("Add folder"),
    "addNew": MessageLookupByLibrary.simpleMessage("Add new"),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "addProfileFrom": MessageLookupByLibrary.simpleMessage(
      "Add a profile from",
    ),
    "addRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Add remote address",
    ),
    "addServer": MessageLookupByLibrary.simpleMessage("Add server"),
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Add to favourites",
    ),
    "addToLidarr": MessageLookupByLibrary.simpleMessage("Add to Lidarr"),
    "addToPlaylist": MessageLookupByLibrary.simpleMessage("Add to playlist"),
    "addToQueue": MessageLookupByLibrary.simpleMessage("Add to queue"),
    "added": MessageLookupByLibrary.simpleMessage("Added"),
    "addedRenderersSnack": m0,
    "addedSongsToPlaylist": m1,
    "addedToLidarr": m2,
    "addedToQueue": MessageLookupByLibrary.simpleMessage("Added to queue"),
    "addedToYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Added to your library",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressDidNotAnswer": MessageLookupByLibrary.simpleMessage(
      "That address did not answer.",
    ),
    "addressDifferentServer": MessageLookupByLibrary.simpleMessage(
      "That address answers as a different server.",
    ),
    "addressIsNotServiceServer": m3,
    "addresses": MessageLookupByLibrary.simpleMessage("Addresses"),
    "airplayAndBluetooth": MessageLookupByLibrary.simpleMessage(
      "AirPlay & Bluetooth",
    ),
    "album": MessageLookupByLibrary.simpleMessage("Album"),
    "albumAlreadyInLibrary": MessageLookupByLibrary.simpleMessage(
      "This album is already in your library.",
    ),
    "albumArtTintSetting": MessageLookupByLibrary.simpleMessage(
      "Tint album pages with cover art colours",
    ),
    "albumArtist": MessageLookupByLibrary.simpleMessage("Album Artist"),
    "albumArtistField": MessageLookupByLibrary.simpleMessage("Album artist"),
    "albumArtists": MessageLookupByLibrary.simpleMessage("Album Artists"),
    "albumRating": MessageLookupByLibrary.simpleMessage("Album rating"),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "albumsCount": m4,
    "allAlbumsWillBeMonitored": MessageLookupByLibrary.simpleMessage(
      "All albums will be monitored",
    ),
    "allLibraries": MessageLookupByLibrary.simpleMessage("All libraries"),
    "allLibrariesChoiceSetting": MessageLookupByLibrary.simpleMessage(
      "Show \"All libraries\" in library selector",
    ),
    "allMusic": MessageLookupByLibrary.simpleMessage("All music"),
    "allSongs": MessageLookupByLibrary.simpleMessage("All songs"),
    "alreadyInLidarr": MessageLookupByLibrary.simpleMessage(
      "Already in Lidarr",
    ),
    "alreadyInLidarrLower": MessageLookupByLibrary.simpleMessage(
      "already in Lidarr",
    ),
    "always": MessageLookupByLibrary.simpleMessage("Always"),
    "alwaysShowControls": MessageLookupByLibrary.simpleMessage(
      "Always show controls",
    ),
    "animationSpeed": MessageLookupByLibrary.simpleMessage("Animation speed"),
    "anotherServer": MessageLookupByLibrary.simpleMessage("Another server"),
    "apiKey": MessageLookupByLibrary.simpleMessage("API key"),
    "apiKeyUnsupported": MessageLookupByLibrary.simpleMessage(
      "This server does not support API keys. Sign in with your password.",
    ),
    "apiUrl": MessageLookupByLibrary.simpleMessage("API URL"),
    "apiWithName": m5,
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appFont": MessageLookupByLibrary.simpleMessage("App font"),
    "appLogSubtitle": MessageLookupByLibrary.simpleMessage(
      "A record of playback, connections and errors from the last days. Attach it when reporting a problem. It contains your server addresses and song titles.",
    ),
    "appVersionLabel": m6,
    "appearsOn": MessageLookupByLibrary.simpleMessage("Appears On"),
    "approveOnCompanion": MessageLookupByLibrary.simpleMessage(
      "Approve on companion",
    ),
    "artist": MessageLookupByLibrary.simpleMessage("Artist"),
    "artistOnAlbums": MessageLookupByLibrary.simpleMessage(
      "Artist shown on albums",
    ),
    "artistPage": MessageLookupByLibrary.simpleMessage("Artist page"),
    "artistPopularHiddenSetting": MessageLookupByLibrary.simpleMessage(
      "Hide popular songs and newest release",
    ),
    "artistRating": MessageLookupByLibrary.simpleMessage("Artist rating"),
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "artistsYouDontTrack": MessageLookupByLibrary.simpleMessage(
      "Artists you don\'t track",
    ),
    "artworkAccentSetting": MessageLookupByLibrary.simpleMessage(
      "Match button colours to the current track",
    ),
    "askLidarrSearchAgain": m7,
    "asleep": MessageLookupByLibrary.simpleMessage("Asleep"),
    "aurora": MessageLookupByLibrary.simpleMessage("Aurora"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoDiscovering": MessageLookupByLibrary.simpleMessage(
      "Auto discovering...",
    ),
    "automatic": MessageLookupByLibrary.simpleMessage("Automatic"),
    "availableToConnect": MessageLookupByLibrary.simpleMessage(
      "Available to connect",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "background": MessageLookupByLibrary.simpleMessage("Background"),
    "basedOn": m8,
    "betaBadge": MessageLookupByLibrary.simpleMessage("BETA"),
    "broadcasts": MessageLookupByLibrary.simpleMessage("Broadcasts"),
    "browse": MessageLookupByLibrary.simpleMessage("Browse"),
    "browseTabs": MessageLookupByLibrary.simpleMessage("Browse tabs"),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAhead": MessageLookupByLibrary.simpleMessage("Cache ahead"),
    "cacheEmptied": MessageLookupByLibrary.simpleMessage("Cache emptied"),
    "cacheLimit": MessageLookupByLibrary.simpleMessage("Cache limit"),
    "cachedTrack": MessageLookupByLibrary.simpleMessage("Cached track"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "carTakesQueueSetting": MessageLookupByLibrary.simpleMessage(
      "Continue the other device\'s queue here when the car connects",
    ),
    "cards": MessageLookupByLibrary.simpleMessage("Cards"),
    "castFailed": m9,
    "castFailureReported": MessageLookupByLibrary.simpleMessage(
      "An error report was submitted and Alex will look into whether this device can be supported.",
    ),
    "castTakenOver": m10,
    "castTrackByTrack": m11,
    "casting": MessageLookupByLibrary.simpleMessage("Casting"),
    "cellular": MessageLookupByLibrary.simpleMessage("Cellular"),
    "certificateNotTrusted": MessageLookupByLibrary.simpleMessage(
      "The server\'s security certificate is not trusted.",
    ),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "changeHomeAddress": MessageLookupByLibrary.simpleMessage(
      "Change home address",
    ),
    "changeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Change remote address",
    ),
    "changeServer": MessageLookupByLibrary.simpleMessage("Change server"),
    "changelog": MessageLookupByLibrary.simpleMessage("Changelog"),
    "checkedSongs": m12,
    "checking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "checkingYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Checking your library…",
    ),
    "choose": MessageLookupByLibrary.simpleMessage("Choose"),
    "chooseALibrary": MessageLookupByLibrary.simpleMessage("Choose a library"),
    "chooseLidarrRootFolderFirst": MessageLookupByLibrary.simpleMessage(
      "Choose a root folder for Lidarr in Settings first.",
    ),
    "chooseWhichArtistsToBrowse": MessageLookupByLibrary.simpleMessage(
      "Choose which artists to browse",
    ),
    "christmasEveGreeting": MessageLookupByLibrary.simpleMessage(
      "Hi, it\'s Alex, the developer of JellyBox. I hope tonight is calm, warm and full of good music. Thank you for having JellyBox with you.",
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
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "cloudConnectNote": MessageLookupByLibrary.simpleMessage(
      "Hitting connect will either create new account or sign in to existing account.",
    ),
    "cloudSignInIntro": MessageLookupByLibrary.simpleMessage(
      "Sign in to play across your devices - start on one, carry on with another.",
    ),
    "code": MessageLookupByLibrary.simpleMessage("Code"),
    "codeExpiredStartAgain": MessageLookupByLibrary.simpleMessage(
      "The code expired. Start again.",
    ),
    "codeWorksFor10Minutes": MessageLookupByLibrary.simpleMessage(
      "The code works for 10 minutes.",
    ),
    "collapseSidebar": MessageLookupByLibrary.simpleMessage("Collapse sidebar"),
    "colorTheme": MessageLookupByLibrary.simpleMessage("Colour theme"),
    "companionAnsweredWithError": m13,
    "companionForgotDevice": MessageLookupByLibrary.simpleMessage(
      "The companion no longer knows this device. Pair it again.",
    ),
    "companionIntro": MessageLookupByLibrary.simpleMessage(
      "JellyBox companion is a plugin that allows you to upload music to your server directly through the app by drag & dropping it. Also splits cue images into separate files.",
    ),
    "companionNotSetUp": MessageLookupByLibrary.simpleMessage(
      "JellyBox Companion integration is not set up.",
    ),
    "companionPairingCodeNote": MessageLookupByLibrary.simpleMessage(
      "On the companion page, open Settings > Devices and enter this code:",
    ),
    "companionRejectedUpload": MessageLookupByLibrary.simpleMessage(
      "The companion did not accept the upload.",
    ),
    "companionUnreachable": MessageLookupByLibrary.simpleMessage(
      "Can\'t reach the companion. Check that it is running and the address is right.",
    ),
    "compilations": MessageLookupByLibrary.simpleMessage("Compilations"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "connect": MessageLookupByLibrary.simpleMessage("Connect"),
    "connectLidarrFirst": MessageLookupByLibrary.simpleMessage(
      "Connect your Lidarr server first.",
    ),
    "connectService": m14,
    "connectToJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "Connect to Jellybox Link",
    ),
    "connectToPlayOnOtherDevices": MessageLookupByLibrary.simpleMessage(
      "Connect to play on your other devices",
    ),
    "connectedAs": m15,
    "connectedTo": m16,
    "connectedToADifferentServer": MessageLookupByLibrary.simpleMessage(
      "Connected to a different server",
    ),
    "connectedToJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "Connected to Jellybox Link",
    ),
    "connectedToVersion": m17,
    "connecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "connectingFailed": m18,
    "connection": MessageLookupByLibrary.simpleMessage("Connection"),
    "connectionProblem": MessageLookupByLibrary.simpleMessage(
      "Connection problem",
    ),
    "connectionSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Jellybox Link, streaming quality, cache, downloads",
    ),
    "connectionStatus": m19,
    "contentUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Content update interval",
    ),
    "contentUpdateIntervalNote": MessageLookupByLibrary.simpleMessage(
      "How often the home page refreshes and downloaded playlists check your server for changes.",
    ),
    "continueAs": m20,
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
    "conversionFormat": MessageLookupByLibrary.simpleMessage(
      "Conversion format",
    ),
    "conversionFormatNote": MessageLookupByLibrary.simpleMessage(
      "Format your server converts songs to, for streaming and downloads. Opus sounds better than AAC or MP3 at the same bitrate. Songs that need to stay lossless are not affected.",
    ),
    "conversionFormatNoteApple": MessageLookupByLibrary.simpleMessage(
      "Format your server converts downloaded and cached songs to. Opus sounds better than AAC or MP3 at the same bitrate. Streaming stays AAC on this device, at 1.5x the bitrate to make up for it.",
    ),
    "converting": MessageLookupByLibrary.simpleMessage("Converting…"),
    "copied": MessageLookupByLibrary.simpleMessage("Copied"),
    "copyCode": MessageLookupByLibrary.simpleMessage("Copy code"),
    "copyingIntoLibrary": MessageLookupByLibrary.simpleMessage(
      "Copying into your library…",
    ),
    "cornerRounding": MessageLookupByLibrary.simpleMessage("Corner rounding"),
    "couldNotAddToPlaylist": m21,
    "couldNotCreatePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not create the playlist",
    ),
    "couldNotGetACode": MessageLookupByLibrary.simpleMessage(
      "Could not get a code.",
    ),
    "couldNotLoadAlbums": MessageLookupByLibrary.simpleMessage(
      "Could not load albums.",
    ),
    "couldNotLoadList": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the list.",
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
    "couldNotLoadThisList": MessageLookupByLibrary.simpleMessage(
      "Could not load this list",
    ),
    "couldNotLoadThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not load this playlist.",
    ),
    "couldNotLoadThisSection": MessageLookupByLibrary.simpleMessage(
      "Could not load this section",
    ),
    "couldNotOpen": m22,
    "couldNotOpenQuoted": m23,
    "couldNotQueue": m24,
    "couldNotReachService": m25,
    "couldNotReadLidarrRootFolders": MessageLookupByLibrary.simpleMessage(
      "Could not read the Lidarr root folders.",
    ),
    "couldNotReadLidarrSettings": m26,
    "couldNotRefreshShowingLastResult": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh. Showing the last result.",
    ),
    "couldNotSaveCover": m27,
    "couldNotSaveError": m28,
    "couldNotSavePlaylistToServer": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the playlist to your server.",
    ),
    "couldNotShuffleYourSongs": MessageLookupByLibrary.simpleMessage(
      "Could not shuffle your songs",
    ),
    "couldNotStartInstantMixFor": m29,
    "couldNotStartMixFor": m30,
    "couldNotStartPlaying": m31,
    "couldNotTakeOver": MessageLookupByLibrary.simpleMessage(
      "Could not take over",
    ),
    "coverColours": MessageLookupByLibrary.simpleMessage("Colours"),
    "coverFont": MessageLookupByLibrary.simpleMessage("Font"),
    "coverFontSize": MessageLookupByLibrary.simpleMessage("Font size"),
    "coverIcon": MessageLookupByLibrary.simpleMessage("Icon"),
    "coverOverVideoSetting": MessageLookupByLibrary.simpleMessage(
      "Show cover art over video background",
    ),
    "coverShape": MessageLookupByLibrary.simpleMessage("Shape"),
    "coverTitleBottom": MessageLookupByLibrary.simpleMessage("Bottom"),
    "coverTitleCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "coverTitleHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "coverTitlePosition": MessageLookupByLibrary.simpleMessage("Position"),
    "coverTitleTop": MessageLookupByLibrary.simpleMessage("Top"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "createGithubIssue": MessageLookupByLibrary.simpleMessage(
      "Create a GitHub issue",
    ),
    "createGithubIssueSubtitle": MessageLookupByLibrary.simpleMessage(
      "Report a bug or request a feature",
    ),
    "createKeyOnRocksky": MessageLookupByLibrary.simpleMessage(
      "Create a key on rocksky.app",
    ),
    "createLastFmApiAccount": MessageLookupByLibrary.simpleMessage(
      "Create an API account on last.fm",
    ),
    "createPlaylist": MessageLookupByLibrary.simpleMessage("Create playlist"),
    "currentOnlineDevices": m32,
    "dateAdded": MessageLookupByLibrary.simpleMessage("Date Added"),
    "dateAddedField": MessageLookupByLibrary.simpleMessage("Date added"),
    "dateLiked": MessageLookupByLibrary.simpleMessage("Date Liked"),
    "daysAgo": m33,
    "daysCount": m34,
    "defaultBrowseTab": MessageLookupByLibrary.simpleMessage(
      "Default browse tab",
    ),
    "defaultStartPage": MessageLookupByLibrary.simpleMessage(
      "Default start page",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteDownloadedNameQuestion": m35,
    "deleteNameQuestion": m36,
    "deletePlaylist": MessageLookupByLibrary.simpleMessage("Delete playlist"),
    "deleteSmartPlaylist": MessageLookupByLibrary.simpleMessage(
      "Delete smart playlist",
    ),
    "deleteSmartPlaylistDownloadedNote": MessageLookupByLibrary.simpleMessage(
      "Its rules and its downloads on this device are deleted. The songs stay in your library.",
    ),
    "deleteSmartPlaylistNote": MessageLookupByLibrary.simpleMessage(
      "Its rules are deleted. The songs stay in your library.",
    ),
    "deviceListSentThankYou": MessageLookupByLibrary.simpleMessage(
      "Device list sent. Thank you!",
    ),
    "deviceName": MessageLookupByLibrary.simpleMessage("Device name"),
    "deviceNameFormNote": MessageLookupByLibrary.simpleMessage(
      "Other devices see this name in the continuity device picker. Leave it empty to use the default.",
    ),
    "deviceNameLabel": m37,
    "deviceNameNote": MessageLookupByLibrary.simpleMessage(
      "Name of this device in the continuity device picker.",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disableAutoGeneratedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Disable auto-generated playlists",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "discNumber": m38,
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
    "discoverMusicOn": m39,
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "donate": MessageLookupByLibrary.simpleMessage("Donate"),
    "donateSubtitle": MessageLookupByLibrary.simpleMessage(
      "This will help me to buy new devices to develop for and test on",
    ),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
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
    "downloadsDeletedNote": m40,
    "downloadsStillAvailable": MessageLookupByLibrary.simpleMessage(
      "Downloads are still available",
    ),
    "dragAndDropFilesAndFolders": MessageLookupByLibrary.simpleMessage(
      "Drag & drop your files and folders",
    ),
    "dropToAddToLibrary": MessageLookupByLibrary.simpleMessage(
      "Drop to add to your library",
    ),
    "duckForOtherSounds": MessageLookupByLibrary.simpleMessage(
      "Lower volume for other sounds",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editCover": MessageLookupByLibrary.simpleMessage("Edit cover"),
    "editRules": MessageLookupByLibrary.simpleMessage("Edit rules"),
    "editSmartPlaylist": MessageLookupByLibrary.simpleMessage(
      "Edit smart playlist",
    ),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "emailMe": MessageLookupByLibrary.simpleMessage("Email me"),
    "emptyCache": MessageLookupByLibrary.simpleMessage("Empty cache"),
    "emptyCacheQuestion": MessageLookupByLibrary.simpleMessage(
      "Empty the cache?",
    ),
    "emptyCacheWarning": MessageLookupByLibrary.simpleMessage(
      "Tracks cached ahead for offline playback will be deleted.",
    ),
    "enableBrowseTab": m41,
    "enablePins": MessageLookupByLibrary.simpleMessage("Enable pins"),
    "enabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "enterAServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "enterCompanionAddress": MessageLookupByLibrary.simpleMessage(
      "Enter the address of the companion",
    ),
    "enterIpOrUrl": MessageLookupByLibrary.simpleMessage(
      "Enter an IP address or a URL.",
    ),
    "enterLastFmKeyAndSecret": MessageLookupByLibrary.simpleMessage(
      "Enter your Last.fm API key and shared secret",
    ),
    "enterLidarrAddress": MessageLookupByLibrary.simpleMessage(
      "Enter the address of your Lidarr server",
    ),
    "enterLidarrApiKey": MessageLookupByLibrary.simpleMessage(
      "Enter the Lidarr API key",
    ),
    "enterServiceServerAddress": m42,
    "enterServiceToken": m43,
    "enterTheServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter the server address.",
    ),
    "enterValidServiceApiUrl": m44,
    "enterYourServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter your server address",
    ),
    "eps": MessageLookupByLibrary.simpleMessage("EPs"),
    "errorWithDetails": m45,
    "exitStudioMode": MessageLookupByLibrary.simpleMessage("Exit studio mode"),
    "expandSidebar": MessageLookupByLibrary.simpleMessage("Expand sidebar"),
    "experimental": MessageLookupByLibrary.simpleMessage("experimental"),
    "expired": MessageLookupByLibrary.simpleMessage("Expired"),
    "expires": MessageLookupByLibrary.simpleMessage("Expires"),
    "fanartArtistBackgroundsSetting": MessageLookupByLibrary.simpleMessage(
      "Show fanart.tv backgrounds on artist pages",
    ),
    "fanartKeysNote": MessageLookupByLibrary.simpleMessage(
      "Both are optional. With a project key JellyBox talks to fanart.tv directly instead of going through Jellybox Link. A personal key from your fanart.tv profile shows new images sooner. Leave both empty to go back to Jellybox Link.",
    ),
    "fanartRejectedKeys": MessageLookupByLibrary.simpleMessage(
      "fanart.tv rejected these keys",
    ),
    "fansCount": m46,
    "fast": MessageLookupByLibrary.simpleMessage("Fast"),
    "favourites": MessageLookupByLibrary.simpleMessage("Favourites"),
    "filesCount": m47,
    "filesNotUsed": m48,
    "finishedListening": MessageLookupByLibrary.simpleMessage(
      "Finished listening",
    ),
    "floating": MessageLookupByLibrary.simpleMessage("Floating"),
    "flowTuning": MessageLookupByLibrary.simpleMessage("Flow tuning"),
    "fluid": MessageLookupByLibrary.simpleMessage("Fluid"),
    "forgetMixesDebug": MessageLookupByLibrary.simpleMessage(
      "Forget mixes, restart to re-sync (debug)",
    ),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Forgot password?"),
    "format": MessageLookupByLibrary.simpleMessage("Format"),
    "foundOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Found on MusicBrainz",
    ),
    "frequentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Frequently played",
    ),
    "fromSource": m49,
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "generalSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Language, DLNA devices",
    ),
    "generalSettingsSummaryWithWindow": MessageLookupByLibrary.simpleMessage(
      "Language, closing the window, DLNA devices",
    ),
    "generateMoodCovers": MessageLookupByLibrary.simpleMessage(
      "Generate mood covers",
    ),
    "genre": MessageLookupByLibrary.simpleMessage("Genre"),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getACode": MessageLookupByLibrary.simpleMessage("Get a code"),
    "getKeysOnFanart": MessageLookupByLibrary.simpleMessage(
      "Get keys on fanart.tv",
    ),
    "getTokenFromListenBrainz": MessageLookupByLibrary.simpleMessage(
      "Get your token from listenbrainz.org",
    ),
    "gigabytesLabel": m50,
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goToAlbum": MessageLookupByLibrary.simpleMessage("Go to album"),
    "goToArtist": MessageLookupByLibrary.simpleMessage("Go to artist"),
    "gotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "groupVolume": MessageLookupByLibrary.simpleMessage("Group volume"),
    "hard": MessageLookupByLibrary.simpleMessage("Hard"),
    "hardEdges": MessageLookupByLibrary.simpleMessage("Hard edges"),
    "hide": MessageLookupByLibrary.simpleMessage("Hide"),
    "hideContinuityInCastPickerSetting": MessageLookupByLibrary.simpleMessage(
      "Hide continuity from cast selector",
    ),
    "hideFavourites": MessageLookupByLibrary.simpleMessage("Hide favourites"),
    "hideLiveCover": MessageLookupByLibrary.simpleMessage("Hide live cover"),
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
    "highestFirst": MessageLookupByLibrary.simpleMessage("Highest first"),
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
    "hoursAgo": m51,
    "hoursMinutesShort": m52,
    "hoursShort": m53,
    "imageCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Image cache cleared",
    ),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importStartsAfterPairing": MessageLookupByLibrary.simpleMessage(
      "Import will start after you link to companion plugin",
    ),
    "imports": MessageLookupByLibrary.simpleMessage("Imports"),
    "inLidarrNotMonitored": MessageLookupByLibrary.simpleMessage(
      "In Lidarr, not monitored",
    ),
    "inYourLibrary": MessageLookupByLibrary.simpleMessage("In your library"),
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
    "instantMix": MessageLookupByLibrary.simpleMessage("Instant mix"),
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
    "itemsCount": m54,
    "jellyboxCantConnect": MessageLookupByLibrary.simpleMessage(
      "JellyBox can\'t connect to your server",
    ),
    "jellyboxLinkNotConnected": MessageLookupByLibrary.simpleMessage(
      "Jellybox Link not connected",
    ),
    "jellyboxLogSubject": MessageLookupByLibrary.simpleMessage("JellyBox log"),
    "jellyboxWillReconnect": MessageLookupByLibrary.simpleMessage(
      "JellyBox will reconnect when your server is reachable.",
    ),
    "joinDiscord": MessageLookupByLibrary.simpleMessage("Join Discord"),
    "joinDiscordSubtitle": MessageLookupByLibrary.simpleMessage(
      "Chat with the me (Alex, the developer) and other users",
    ),
    "joinGroup": MessageLookupByLibrary.simpleMessage("Join group"),
    "jumpBackIn": MessageLookupByLibrary.simpleMessage("Jump back in"),
    "kbpsLabel": m55,
    "keepDownload": MessageLookupByLibrary.simpleMessage("Keep download"),
    "keepOnOpeningDownloadNote": m56,
    "keepTheDownloadQuestion": MessageLookupByLibrary.simpleMessage(
      "Keep the download?",
    ),
    "keepTheScreenOn": MessageLookupByLibrary.simpleMessage(
      "Keep the screen on",
    ),
    "koitoApiKeyIntro": MessageLookupByLibrary.simpleMessage(
      "Create an API key in Koito under Settings → API Keys and paste it here.",
    ),
    "landscapePlayer": MessageLookupByLibrary.simpleMessage("Landscape player"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "lastDayOfYear": m57,
    "lastFmAuthorizationExpired": MessageLookupByLibrary.simpleMessage(
      "The Last.fm authorization expired. Start again.",
    ),
    "lastFmAuthorizingNote": MessageLookupByLibrary.simpleMessage(
      "Allow JellyBox on the Last.fm page that opened, then come back and press Done.",
    ),
    "lastFmConnectNote": MessageLookupByLibrary.simpleMessage(
      "Enter the API key and shared secret of your Last.fm API account. When creating it, leave the callback URL and application homepage empty. JellyBox then opens last.fm so you can allow it to scrobble.",
    ),
    "lastFmNotAllowedYet": MessageLookupByLibrary.simpleMessage(
      "Last.fm has not allowed access yet. Finish in your browser, then press Done again.",
    ),
    "lastFmRefusedConnection": m58,
    "lastFmRefusedRequest": m59,
    "lastFmRejectedKeyAndSecret": MessageLookupByLibrary.simpleMessage(
      "Last.fm did not accept this API key and secret",
    ),
    "lastFmRejectedSession": MessageLookupByLibrary.simpleMessage(
      "Last.fm rejected the saved session. Connect again.",
    ),
    "lastPlayed": MessageLookupByLibrary.simpleMessage("Last played"),
    "leaveGroup": MessageLookupByLibrary.simpleMessage("Leave group"),
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "left": MessageLookupByLibrary.simpleMessage("Left"),
    "leftSide": MessageLookupByLibrary.simpleMessage("Left side"),
    "length": MessageLookupByLibrary.simpleMessage("Length"),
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
    "lidarrAddedTitle": m60,
    "lidarrAddingPercent": m61,
    "lidarrAddsTitleAt": m62,
    "lidarrApiKeyNote": MessageLookupByLibrary.simpleMessage(
      "The API key is under Settings > General in Lidarr.",
    ),
    "lidarrCouldNotFind": m63,
    "lidarrFoundPickOne": MessageLookupByLibrary.simpleMessage(
      "Lidarr found these, pick the right one:",
    ),
    "lidarrHasTitleNotMonitored": m64,
    "lidarrHideAddButtonSetting": MessageLookupByLibrary.simpleMessage(
      "Hide \"Add to Lidarr\"",
    ),
    "lidarrIsSearchingFor": m65,
    "lidarrMetadataValue": m66,
    "lidarrMonitored": MessageLookupByLibrary.simpleMessage("Monitored"),
    "lidarrMonitorsTitle": m67,
    "lidarrNotConnected": MessageLookupByLibrary.simpleMessage(
      "Lidarr is not connected",
    ),
    "lidarrNowMonitors": m68,
    "lidarrQualityValue": m69,
    "lidarrRequestFailed": m70,
    "lidarrRootFolderValue": m71,
    "lidarrSearchOnAddSetting": MessageLookupByLibrary.simpleMessage(
      "Let Lidarr search for new additions",
    ),
    "lidarrWillAdd": MessageLookupByLibrary.simpleMessage("Lidarr will add:"),
    "like": MessageLookupByLibrary.simpleMessage("Like"),
    "liked": MessageLookupByLibrary.simpleMessage("Liked"),
    "likedSongs": MessageLookupByLibrary.simpleMessage("Liked songs"),
    "likedSongsNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Liked songs are not downloaded.",
    ),
    "link": MessageLookupByLibrary.simpleMessage("Link"),
    "linkATv": MessageLookupByLibrary.simpleMessage("Link a TV"),
    "linkPrivacyArtworkFanart": MessageLookupByLibrary.simpleMessage(
      "fanart.tv artist backgrounds are fetched through Link with the artist\'s MusicBrainz id only.",
    ),
    "linkPrivacyArtworkTitle": MessageLookupByLibrary.simpleMessage(
      "Artwork lookups",
    ),
    "linkPrivacyContinuityIds": MessageLookupByLibrary.simpleMessage(
      "Item ids mean nothing outside your server. Song titles, artists, covers and audio never go through Link. Each device looks the ids up on your own server.",
    ),
    "linkPrivacyContinuityLatest": MessageLookupByLibrary.simpleMessage(
      "Link keeps the latest session so a device that reconnects can pick it up.",
    ),
    "linkPrivacyContinuitySession": MessageLookupByLibrary.simpleMessage(
      "The playing session is shared between your devices: item ids from your server, the queue position, the play position, playing or paused, shuffle, repeat and volume.",
    ),
    "linkPrivacyContinuityTitle": MessageLookupByLibrary.simpleMessage(
      "Continuity and remote control",
    ),
    "linkPrivacyRelayDiagnostics": MessageLookupByLibrary.simpleMessage(
      "The server owner can switch on diagnostics in the plugin to get help with a problem. That shares request counts, status codes, timings and bytes per stream. It never shares content, item ids, user names, tokens or listener IP addresses, and it is off by default.",
    ),
    "linkPrivacyRelayEncrypted": MessageLookupByLibrary.simpleMessage(
      "The connection is encrypted end to end between this app and the JellyBox Relay plugin on your server. The relay forwards encrypted bytes and cannot read requests, logins, song names or audio.",
    ),
    "linkPrivacyRelaySameNetwork": MessageLookupByLibrary.simpleMessage(
      "This is why you need to be on the same network as your server for the first connection: the app and your server exchange encryption keys there, and the relay never learns anything about them. Sorry for the inconvenience, but I care a lot about security and privacy.",
    ),
    "linkPrivacyRelayTitle": MessageLookupByLibrary.simpleMessage(
      "Remote access through the relay",
    ),
    "linkSyncSetting": MessageLookupByLibrary.simpleMessage(
      "Sync listening history, resume points, pins and browsing settings with my other devices",
    ),
    "linkTvNote": MessageLookupByLibrary.simpleMessage(
      "On the TV, open Settings and choose Connect under Jellybox Link. Type the code it shows here.",
    ),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "liveCoverArt": MessageLookupByLibrary.simpleMessage("Live cover art"),
    "loadMore": MessageLookupByLibrary.simpleMessage("Load more…"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "lockTheProgressBar": MessageLookupByLibrary.simpleMessage(
      "Lock the progress bar",
    ),
    "lockTheProgressBarNote": MessageLookupByLibrary.simpleMessage(
      "Touching the progress bar on the collapsed player opens Now Playing instead of changing the position. You can still seek in Now Playing.",
    ),
    "logOut": MessageLookupByLibrary.simpleMessage("Log out"),
    "logOutOfAllServers": MessageLookupByLibrary.simpleMessage(
      "Log out of all servers",
    ),
    "logOutOfName": m72,
    "logOutOfServer": m73,
    "logOutOfThisServer": MessageLookupByLibrary.simpleMessage(
      "Log out of this server",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "loginToLastProfile": MessageLookupByLibrary.simpleMessage(
      "Login to last profile",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "look": MessageLookupByLibrary.simpleMessage("Look"),
    "lookingForItAt": m74,
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lookingItUpOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Looking it up on MusicBrainz…",
    ),
    "lookingOnYourNetwork": MessageLookupByLibrary.simpleMessage(
      "Looking on your network…",
    ),
    "lookingUpInLidarr": m75,
    "lookingUpOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Looking up on MusicBrainz",
    ),
    "lowestFirst": MessageLookupByLibrary.simpleMessage("Lowest first"),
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
    "manualOfflineBanner": MessageLookupByLibrary.simpleMessage(
      "You\'re in manual offline mode",
    ),
    "medium": MessageLookupByLibrary.simpleMessage("Medium"),
    "megabytesLabel": m76,
    "merryChristmasEve": MessageLookupByLibrary.simpleMessage(
      "Merry Christmas Eve",
    ),
    "metadataProfile": MessageLookupByLibrary.simpleMessage("Metadata profile"),
    "middle": MessageLookupByLibrary.simpleMessage("Middle"),
    "minimal": MessageLookupByLibrary.simpleMessage("Minimal"),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimize"),
    "minutes": MessageLookupByLibrary.simpleMessage("Minutes"),
    "minutesAbbreviated": m77,
    "minutesAgo": m78,
    "minutesCount": m79,
    "minutesShort": m80,
    "mixNoLongerAvailable": MessageLookupByLibrary.simpleMessage(
      "This mix is no longer available",
    ),
    "mixOrder": MessageLookupByLibrary.simpleMessage("Mix order"),
    "monitor": MessageLookupByLibrary.simpleMessage("Monitor"),
    "monitorArtist": MessageLookupByLibrary.simpleMessage("Monitor artist"),
    "monitorArtistNote": m81,
    "monitorArtistSubtitle": MessageLookupByLibrary.simpleMessage(
      "Lidarr will also monitor artist for new releases",
    ),
    "monitorArtistUncheckNote": MessageLookupByLibrary.simpleMessage(
      "Uncheck \"Monitor artist\" to add only this album. This notice is shown once.",
    ),
    "monitorThisArtistNote": MessageLookupByLibrary.simpleMessage(
      "Monitoring the artist tells Lidarr to monitor every album by this artist, not only this one. Lidarr will also keep adding new releases as they come out.",
    ),
    "moods": MessageLookupByLibrary.simpleMessage("Moods"),
    "moodsNote": MessageLookupByLibrary.simpleMessage(
      "Moods are AudioMuse-AI playlists whose names end in _automatic. They appear here when your server has at least one.",
    ),
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "moreFrom": m82,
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
    "nameAlreadyInLidarr": m83,
    "nameMix": m84,
    "nameRadio": m85,
    "namesMix": m86,
    "navigation": MessageLookupByLibrary.simpleMessage("Navigation"),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "newDownloadsSavedTo": m87,
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newSmartPlaylist": MessageLookupByLibrary.simpleMessage(
      "New smart playlist",
    ),
    "newYearsEveGreeting": MessageLookupByLibrary.simpleMessage(
      "Hi, it\'s Alex, the developer of JellyBox. Pick a good song for midnight, and thank you for being part of this year with me.",
    ),
    "newestRelease": MessageLookupByLibrary.simpleMessage("Newest release"),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noAlbums": MessageLookupByLibrary.simpleMessage("No albums"),
    "noAlbumsFoundInFiles": MessageLookupByLibrary.simpleMessage(
      "No albums found in these files.",
    ),
    "noCastOrDlnaDevicesFound": MessageLookupByLibrary.simpleMessage(
      "No Cast or DLNA devices found on this network.",
    ),
    "noCompanionFound": MessageLookupByLibrary.simpleMessage(
      "No companion found on your network.",
    ),
    "noDlnaDeviceAnswered": m88,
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
    "noLimit": MessageLookupByLibrary.simpleMessage("No limit"),
    "noLogYet": MessageLookupByLibrary.simpleMessage("There is no log yet"),
    "noLyricsForThisTrack": MessageLookupByLibrary.simpleMessage(
      "No lyrics for this track",
    ),
    "noMixAvailableFor": m89,
    "noMusicLibrariesFound": MessageLookupByLibrary.simpleMessage(
      "No music libraries found on this server",
    ),
    "noOtherDevicesOnJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "No other devices are signed in to Jellybox Link.",
    ),
    "noResults": MessageLookupByLibrary.simpleMessage("No results"),
    "noResultsFor": m90,
    "noServerAnsweredAtAddress": MessageLookupByLibrary.simpleMessage(
      "No Jellyfin, Emby or Subsonic server answered at this address.",
    ),
    "noSongsFoundFor": m91,
    "noSongsInThisAlbum": MessageLookupByLibrary.simpleMessage(
      "No songs in this album",
    ),
    "noSongsMatch": MessageLookupByLibrary.simpleMessage("No songs match."),
    "noSongsToShuffle": MessageLookupByLibrary.simpleMessage(
      "No songs to shuffle",
    ),
    "noSongsYet": MessageLookupByLibrary.simpleMessage(
      "There\'s no songs yet.",
    ),
    "none": MessageLookupByLibrary.simpleMessage("None"),
    "normal": MessageLookupByLibrary.simpleMessage("Normal"),
    "notACompanionAddress": MessageLookupByLibrary.simpleMessage(
      "This address does not answer like a JellyBox Companion.",
    ),
    "notAValidAddress": MessageLookupByLibrary.simpleMessage(
      "This is not a valid address.",
    ),
    "notAvailableOffline": MessageLookupByLibrary.simpleMessage(
      "Not available offline",
    ),
    "notFoundOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Not found on MusicBrainz, tags from the files",
    ),
    "notInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "notNow": MessageLookupByLibrary.simpleMessage("Not now"),
    "notReachableAt": m92,
    "nothingAnswersAt": m93,
    "nothingFound": MessageLookupByLibrary.simpleMessage("Nothing found"),
    "nothingFoundDot": MessageLookupByLibrary.simpleMessage("Nothing found."),
    "nothingHereYet": MessageLookupByLibrary.simpleMessage("Nothing here yet."),
    "nothingHereYetShort": MessageLookupByLibrary.simpleMessage(
      "Nothing here yet",
    ),
    "nothingInQueue": MessageLookupByLibrary.simpleMessage("Nothing in queue"),
    "nothingIsPlaying": MessageLookupByLibrary.simpleMessage(
      "Nothing is playing",
    ),
    "nothingPinnedHome": MessageLookupByLibrary.simpleMessage(
      "Nothing pinned yet. Choose \"Pin to home\" in the menu of an album, artist, playlist or song.",
    ),
    "nothingPinnedSidebar": MessageLookupByLibrary.simpleMessage(
      "Nothing pinned yet. Choose \"Pin to sidebar\" in the menu of an album, artist, playlist or song.",
    ),
    "nothingPlayedLast30Days": MessageLookupByLibrary.simpleMessage(
      "Nothing played in the last 30 days.",
    ),
    "nothingPlaying": MessageLookupByLibrary.simpleMessage("Nothing playing"),
    "nothingSentYet": MessageLookupByLibrary.simpleMessage("Nothing sent yet."),
    "nothingToAddFrom": m94,
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to download",
    ),
    "nothingToPlayFor": m95,
    "nothingToPlayIn": m96,
    "nothingToQueueIn": m97,
    "nothingToResumeIn": m98,
    "nowPlaying": MessageLookupByLibrary.simpleMessage("Now playing"),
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
    "offlinePlaylistNotLoaded": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so this playlist can\'t be loaded.",
    ),
    "offlinePlaylistsNotice": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so playlists need a connection.",
    ),
    "offlineSearchNotice": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so search needs a connection.",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("OK"),
    "onClose": MessageLookupByLibrary.simpleMessage("On close"),
    "onOpeningDownloadFrozenNote": m99,
    "onRepeat": MessageLookupByLibrary.simpleMessage("On repeat"),
    "onlyThisAlbumWillBeMonitored": MessageLookupByLibrary.simpleMessage(
      "Only this album will be monitored",
    ),
    "open": MessageLookupByLibrary.simpleMessage("Open"),
    "openCompanionPage": MessageLookupByLibrary.simpleMessage(
      "Open companion page",
    ),
    "openDownloads": MessageLookupByLibrary.simpleMessage("Open downloads"),
    "openJellyboxToConnect": MessageLookupByLibrary.simpleMessage(
      "Open JellyBox to connect to your server",
    ),
    "openLastFm": MessageLookupByLibrary.simpleMessage("Open last.fm"),
    "openLastFmAgain": MessageLookupByLibrary.simpleMessage(
      "Open last.fm again",
    ),
    "openLastFmFirst": MessageLookupByLibrary.simpleMessage(
      "Open Last.fm first to allow access",
    ),
    "openOnIphoneToStart": MessageLookupByLibrary.simpleMessage(
      "Open JellyBox on your iPhone to get started",
    ),
    "orUseAccountOnThisTv": MessageLookupByLibrary.simpleMessage(
      "Or use an account already on this TV:",
    ),
    "original": MessageLookupByLibrary.simpleMessage("Original"),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "pair": MessageLookupByLibrary.simpleMessage("Pair"),
    "pairCompanionFirst": MessageLookupByLibrary.simpleMessage(
      "Pair with the companion in Settings > Integrations first.",
    ),
    "pairWithCompanion": MessageLookupByLibrary.simpleMessage(
      "Pair with the companion",
    ),
    "pairedWith": m100,
    "pairedWithNamed": m101,
    "panelTranslucentSetting": MessageLookupByLibrary.simpleMessage(
      "Make panels semi-transparent",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pasteListenBrainzToken": MessageLookupByLibrary.simpleMessage(
      "Paste the user token from your ListenBrainz settings.",
    ),
    "perAlbum": MessageLookupByLibrary.simpleMessage("Per album"),
    "perSong": MessageLookupByLibrary.simpleMessage("Per song"),
    "periodDays": MessageLookupByLibrary.simpleMessage("days"),
    "periodMonths": MessageLookupByLibrary.simpleMessage("months"),
    "periodWeeks": MessageLookupByLibrary.simpleMessage("weeks"),
    "personalKey": MessageLookupByLibrary.simpleMessage("Personal key"),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pinToHome": MessageLookupByLibrary.simpleMessage("Pin to home"),
    "pinToSidebar": MessageLookupByLibrary.simpleMessage("Pin to sidebar"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "pins": MessageLookupByLibrary.simpleMessage("Pins"),
    "pinsLongevity": MessageLookupByLibrary.simpleMessage("Pins longevity"),
    "pinsLongevityNote": MessageLookupByLibrary.simpleMessage(
      "Auto expire pins to keep it always fresh.",
    ),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAlbum": MessageLookupByLibrary.simpleMessage("Play album"),
    "playAll": MessageLookupByLibrary.simpleMessage("Play all"),
    "playArtist": MessageLookupByLibrary.simpleMessage("Play artist"),
    "playCount": MessageLookupByLibrary.simpleMessage("Play count"),
    "playDisc": MessageLookupByLibrary.simpleMessage("Play disc"),
    "playGenre": MessageLookupByLibrary.simpleMessage("Play genre"),
    "playMix": MessageLookupByLibrary.simpleMessage("Play mix"),
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnADevice": MessageLookupByLibrary.simpleMessage("Play on a device"),
    "playPlaylist": MessageLookupByLibrary.simpleMessage("Play playlist"),
    "playShuffle": MessageLookupByLibrary.simpleMessage("Play shuffle"),
    "playback": MessageLookupByLibrary.simpleMessage("Playback"),
    "player": MessageLookupByLibrary.simpleMessage("Player"),
    "playerBar": MessageLookupByLibrary.simpleMessage("Player bar"),
    "playerSettingsSummaryDesktop": MessageLookupByLibrary.simpleMessage(
      "Studio Mode and lyrics",
    ),
    "playerSettingsSummaryMobile": MessageLookupByLibrary.simpleMessage(
      "Landscape player and lyrics",
    ),
    "playing": MessageLookupByLibrary.simpleMessage("Playing"),
    "playingNext": MessageLookupByLibrary.simpleMessage("Playing next"),
    "playingOn": m102,
    "playingOnADifferentServer": MessageLookupByLibrary.simpleMessage(
      "Playing on a different server",
    ),
    "playingOnChooseDevice": m103,
    "playlist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "playlistCover": MessageLookupByLibrary.simpleMessage("Playlist cover"),
    "playlistName": MessageLookupByLibrary.simpleMessage("Playlist name"),
    "playlistNoSongsYet": MessageLookupByLibrary.simpleMessage(
      "This playlist has no songs yet.",
    ),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playlistsCount": m104,
    "playsInJellybox": MessageLookupByLibrary.simpleMessage(
      "Plays in JellyBox",
    ),
    "playsOnThisDevice": MessageLookupByLibrary.simpleMessage(
      "Plays on this device",
    ),
    "pluginOutOfDateNotice": MessageLookupByLibrary.simpleMessage(
      "The JellyBox Relay plugin on this server is out of date. A server admin can update it under Dashboard → Plugins.",
    ),
    "popular": MessageLookupByLibrary.simpleMessage("Popular"),
    "possibleMusicBrainzMatch": MessageLookupByLibrary.simpleMessage(
      "Possible MusicBrainz match, check it on the companion page",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "privacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "projectApiKey": MessageLookupByLibrary.simpleMessage("Project API key"),
    "qualityProfile": MessageLookupByLibrary.simpleMessage("Quality profile"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "queueCache": MessageLookupByLibrary.simpleMessage("Queue cache"),
    "queueIsEmpty": MessageLookupByLibrary.simpleMessage("Queue is empty"),
    "quickConnectCodeHint": MessageLookupByLibrary.simpleMessage(
      "You will get a code to approve in an app where you are already signed in to this server.",
    ),
    "quickConnectExpired": MessageLookupByLibrary.simpleMessage(
      "The Quick Connect code expired. Try again.",
    ),
    "quickConnectInstructions": MessageLookupByLibrary.simpleMessage(
      "On a device where you are already signed in, open Quick Connect in your user settings and enter this code.",
    ),
    "quickConnectUnavailable": MessageLookupByLibrary.simpleMessage(
      "Quick Connect is not available on this server.",
    ),
    "quitJellybox": MessageLookupByLibrary.simpleMessage("Quit JellyBox"),
    "random": MessageLookupByLibrary.simpleMessage("Random"),
    "rating": MessageLookupByLibrary.simpleMessage("Rating"),
    "ratingOfAlbum": MessageLookupByLibrary.simpleMessage("of album"),
    "ratingOfArtist": MessageLookupByLibrary.simpleMessage("of artist"),
    "ratingOfSong": MessageLookupByLibrary.simpleMessage("of song"),
    "readLess": MessageLookupByLibrary.simpleMessage("Read less"),
    "readMore": MessageLookupByLibrary.simpleMessage("Read more"),
    "readMoreOnGitHub": MessageLookupByLibrary.simpleMessage(
      "Read more on GitHub",
    ),
    "readingLidarrSettings": MessageLookupByLibrary.simpleMessage(
      "Reading Lidarr settings…",
    ),
    "readingTheFiles": MessageLookupByLibrary.simpleMessage(
      "Reading the files…",
    ),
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
    "recentlyUpdated": MessageLookupByLibrary.simpleMessage("Recently Updated"),
    "refreshDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "refreshManually": MessageLookupByLibrary.simpleMessage("Manually"),
    "refreshNow": MessageLookupByLibrary.simpleMessage("Refresh now"),
    "refreshOnOpening": MessageLookupByLibrary.simpleMessage("On opening"),
    "refreshWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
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
    "releaseTypeCompilation": MessageLookupByLibrary.simpleMessage(
      "Compilation",
    ),
    "releaseTypeSingle": MessageLookupByLibrary.simpleMessage("Single"),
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
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeDevice": MessageLookupByLibrary.simpleMessage("Remove device"),
    "removeDownload": MessageLookupByLibrary.simpleMessage("Remove download"),
    "removeDownloadNotUpdated": MessageLookupByLibrary.simpleMessage(
      "Remove download (it isn\'t updated)",
    ),
    "removeDownloadsFirst": MessageLookupByLibrary.simpleMessage(
      "Remove your downloads first",
    ),
    "removeDownloadsFirstBody": m105,
    "removeFromFavourites": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Remove from playlist",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "removeGroup": MessageLookupByLibrary.simpleMessage("Remove group"),
    "removeKeys": MessageLookupByLibrary.simpleMessage("Remove keys"),
    "removeMix": MessageLookupByLibrary.simpleMessage("Remove mix"),
    "removeProfileMessage": MessageLookupByLibrary.simpleMessage(
      "Their servers are signed out on this device and their downloads are deleted.",
    ),
    "removeProfileQuestion": m106,
    "removeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Remove remote address",
    ),
    "removeRule": MessageLookupByLibrary.simpleMessage("Remove rule"),
    "removedFromDownloads": m107,
    "removedFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Successfully removed item from playlist",
    ),
    "removedName": m108,
    "renameThisDevice": MessageLookupByLibrary.simpleMessage(
      "Rename this device",
    ),
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "repeatAll": MessageLookupByLibrary.simpleMessage("Repeat all"),
    "repeatOne": MessageLookupByLibrary.simpleMessage("Repeat one"),
    "replace": MessageLookupByLibrary.simpleMessage("Replace"),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "restartJellyboxToApply": MessageLookupByLibrary.simpleMessage(
      "Restart JellyBox to apply",
    ),
    "resume": MessageLookupByLibrary.simpleMessage("Resume"),
    "resumeAtSong": m109,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "right": MessageLookupByLibrary.simpleMessage("Right"),
    "rightSide": MessageLookupByLibrary.simpleMessage("Right side"),
    "rockskyApiKeyIntro": MessageLookupByLibrary.simpleMessage(
      "Create an API key on rocksky.app under API Applications and paste it here.",
    ),
    "rootFolder": MessageLookupByLibrary.simpleMessage("Root folder"),
    "rows": MessageLookupByLibrary.simpleMessage("Rows"),
    "ruleBeforeTheLast": MessageLookupByLibrary.simpleMessage(
      "before the last",
    ),
    "ruleBetween": MessageLookupByLibrary.simpleMessage("between"),
    "ruleContains": MessageLookupByLibrary.simpleMessage("contains"),
    "ruleDoesNotContain": MessageLookupByLibrary.simpleMessage(
      "doesn\'t contain",
    ),
    "ruleEver": MessageLookupByLibrary.simpleMessage("ever"),
    "ruleInTheLast": MessageLookupByLibrary.simpleMessage("in the last"),
    "ruleIs": MessageLookupByLibrary.simpleMessage("is"),
    "ruleIsEmpty": MessageLookupByLibrary.simpleMessage("is empty"),
    "ruleIsIn": MessageLookupByLibrary.simpleMessage("is in"),
    "ruleIsLiked": MessageLookupByLibrary.simpleMessage("is liked"),
    "ruleIsNot": MessageLookupByLibrary.simpleMessage("is not"),
    "ruleIsNotIn": MessageLookupByLibrary.simpleMessage("is not in"),
    "ruleIsNotLiked": MessageLookupByLibrary.simpleMessage("is not liked"),
    "ruleIsSet": MessageLookupByLibrary.simpleMessage("is set"),
    "ruleLessThan": MessageLookupByLibrary.simpleMessage("less than"),
    "ruleLongerThan": MessageLookupByLibrary.simpleMessage("longer than"),
    "ruleMoreThan": MessageLookupByLibrary.simpleMessage("more than"),
    "ruleNever": MessageLookupByLibrary.simpleMessage("never"),
    "ruleNo": MessageLookupByLibrary.simpleMessage("no"),
    "ruleNotInTheLast": MessageLookupByLibrary.simpleMessage("not in the last"),
    "ruleShorterThan": MessageLookupByLibrary.simpleMessage("shorter than"),
    "ruleYes": MessageLookupByLibrary.simpleMessage("yes"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAsPlaylist": MessageLookupByLibrary.simpleMessage("Save as playlist"),
    "saveAsPlaylistNote": MessageLookupByLibrary.simpleMessage(
      "Saves the current songs as a normal playlist on your server. It does not change when this smart playlist updates.",
    ),
    "saveLyricsState": MessageLookupByLibrary.simpleMessage(
      "Save lyrics state",
    ),
    "savedNameToServer": m110,
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "sdCard": MessageLookupByLibrary.simpleMessage("SD card"),
    "sdCardMissing": MessageLookupByLibrary.simpleMessage("SD card (missing)"),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "searchAgain": MessageLookupByLibrary.simpleMessage("Search again"),
    "searchFailedTryAgain": MessageLookupByLibrary.simpleMessage(
      "Search failed. Try again.",
    ),
    "seasonalEffectsSetting": MessageLookupByLibrary.simpleMessage(
      "Holiday touches (snow, Santa hat, snowman, greetings)",
    ),
    "seeLess": MessageLookupByLibrary.simpleMessage("See less"),
    "seeMore": MessageLookupByLibrary.simpleMessage("See more"),
    "selectAPlaylist": MessageLookupByLibrary.simpleMessage(
      "Select a playlist",
    ),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "selfSignedCertificate": m111,
    "sendAppLog": MessageLookupByLibrary.simpleMessage("Send the app log"),
    "sendFiles": MessageLookupByLibrary.simpleMessage("Send files…"),
    "sendMusic": MessageLookupByLibrary.simpleMessage("Send music…"),
    "separatePage": MessageLookupByLibrary.simpleMessage("Separate page"),
    "server": MessageLookupByLibrary.simpleMessage("Server"),
    "serverAddress": MessageLookupByLibrary.simpleMessage("Server address"),
    "serverAlreadyAdded": MessageLookupByLibrary.simpleMessage(
      "This server is already added.",
    ),
    "serverNotAccessible": MessageLookupByLibrary.simpleMessage(
      "Server is not accessible. Check the server URL and your connection.",
    ),
    "serverSpeaksMultipleApis": MessageLookupByLibrary.simpleMessage(
      "This server speaks more than one API",
    ),
    "serverUrl": MessageLookupByLibrary.simpleMessage("Server URL"),
    "serverUrlAndApiKeyRequired": MessageLookupByLibrary.simpleMessage(
      "Server URL and API key are required",
    ),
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
    "serviceRejectedSavedToken": m112,
    "serviceRejectedToken": m113,
    "setUp": MessageLookupByLibrary.simpleMessage("Set up"),
    "setUpRelayPlugin": MessageLookupByLibrary.simpleMessage(
      "Set up the JellyBox Relay plugin",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "shaderAdvection": MessageLookupByLibrary.simpleMessage("Advection"),
    "shaderClockFps": MessageLookupByLibrary.simpleMessage("Clock fps"),
    "shaderCoverColors": MessageLookupByLibrary.simpleMessage(
      "Cover colours in water",
    ),
    "shaderDissipation": MessageLookupByLibrary.simpleMessage("Dissipation"),
    "shaderFlowMapSize": MessageLookupByLibrary.simpleMessage("Flow map size"),
    "shaderReactToMouse": MessageLookupByLibrary.simpleMessage(
      "React to mouse movement",
    ),
    "shaderStrength": MessageLookupByLibrary.simpleMessage("Strength"),
    "shaderStrokeWidth": MessageLookupByLibrary.simpleMessage("Stroke width"),
    "shaderVelocityGain": MessageLookupByLibrary.simpleMessage("Velocity gain"),
    "shaderVelocitySmoothing": MessageLookupByLibrary.simpleMessage(
      "Velocity smoothing",
    ),
    "shaderWaterColors": MessageLookupByLibrary.simpleMessage("Water colours"),
    "shadow": MessageLookupByLibrary.simpleMessage("Shadow"),
    "share": MessageLookupByLibrary.simpleMessage("Share"),
    "shareDeviceListWithDeveloper": MessageLookupByLibrary.simpleMessage(
      "Share this device list with the developer",
    ),
    "shareDevicesDialogBody": m114,
    "shareWhatJellyboxFound": MessageLookupByLibrary.simpleMessage(
      "Share what JellyBox found?",
    ),
    "sharedSecret": MessageLookupByLibrary.simpleMessage("Shared secret"),
    "showAlbumsAs": MessageLookupByLibrary.simpleMessage("Show albums as"),
    "showAllSongs": m115,
    "showAppLog": MessageLookupByLibrary.simpleMessage("Show the app log"),
    "showHiddenLiveCovers": m116,
    "showInLandscapeMode": MessageLookupByLibrary.simpleMessage(
      "Show in landscape mode",
    ),
    "showJellybox": MessageLookupByLibrary.simpleMessage("Show JellyBox"),
    "showLess": MessageLookupByLibrary.simpleMessage("Show less"),
    "showLiveCover": MessageLookupByLibrary.simpleMessage("Show live cover"),
    "showLyrics": MessageLookupByLibrary.simpleMessage("Show lyrics"),
    "showMiniPlayer": MessageLookupByLibrary.simpleMessage("Show mini player"),
    "showMoodsUnderPlaylists": MessageLookupByLibrary.simpleMessage(
      "Show moods under playlists section",
    ),
    "showOnAlbumPage": MessageLookupByLibrary.simpleMessage(
      "Show on album page",
    ),
    "showOnPlayingNow": MessageLookupByLibrary.simpleMessage(
      "Show on Playing now",
    ),
    "showQualityBadges": MessageLookupByLibrary.simpleMessage(
      "Show quality badges",
    ),
    "showQualityBadgesNote": MessageLookupByLibrary.simpleMessage(
      "This will show quality badges on song rows. Keep in mind that local file quality will be shown if a local file is present. Otherwise server file quality is used.",
    ),
    "showRecentlyPlayedRow": MessageLookupByLibrary.simpleMessage(
      "Show recently played row",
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
    "signInToYourMusicServer": MessageLookupByLibrary.simpleMessage(
      "Sign in to your music server",
    ),
    "signOut": MessageLookupByLibrary.simpleMessage("Sign out"),
    "signedOutOfThisServer": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of this server.",
    ),
    "similarArtists": MessageLookupByLibrary.simpleMessage("Similar artists"),
    "singles": MessageLookupByLibrary.simpleMessage("Singles"),
    "skip": MessageLookupByLibrary.simpleMessage("Skip"),
    "skipped": MessageLookupByLibrary.simpleMessage("Skipped"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTimerAt": MessageLookupByLibrary.simpleMessage("at"),
    "sleepTimerStopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "sleepTimerTracks": MessageLookupByLibrary.simpleMessage("tracks"),
    "slow": MessageLookupByLibrary.simpleMessage("Slow"),
    "smartAddGroup": MessageLookupByLibrary.simpleMessage("Group"),
    "smartAddRule": MessageLookupByLibrary.simpleMessage("Rule"),
    "smartAddRuleToPreview": MessageLookupByLibrary.simpleMessage(
      "Add a rule to see which songs match.",
    ),
    "smartAtLeastMatch": m117,
    "smartAtLeastMatchKept": m118,
    "smartAtMost": MessageLookupByLibrary.simpleMessage("At most"),
    "smartBetweenAnd": MessageLookupByLibrary.simpleMessage("and"),
    "smartFinishRulesToPreview": MessageLookupByLibrary.simpleMessage(
      "Finish the highlighted rules to see a preview.",
    ),
    "smartLimit": MessageLookupByLibrary.simpleMessage("Limit"),
    "smartMatch": m119,
    "smartMatchAll": MessageLookupByLibrary.simpleMessage("all"),
    "smartMatchAny": MessageLookupByLibrary.simpleMessage("any"),
    "smartMatchKept": m120,
    "smartMatchPrefix": MessageLookupByLibrary.simpleMessage("Match"),
    "smartMinutesUnit": MessageLookupByLibrary.simpleMessage("min"),
    "smartOfGroup": MessageLookupByLibrary.simpleMessage("of"),
    "smartOfTheseRules": MessageLookupByLibrary.simpleMessage("of these rules"),
    "smartOrder": MessageLookupByLibrary.simpleMessage("Order"),
    "smartPlaylistCycle": MessageLookupByLibrary.simpleMessage(
      "A playlist in these rules already uses this one.",
    ),
    "smartPlaylistUpdates": m121,
    "smartPlaylists": MessageLookupByLibrary.simpleMessage("Smart playlists"),
    "smartPresetForgottenFavourites": MessageLookupByLibrary.simpleMessage(
      "Forgotten favourites",
    ),
    "smartPresetMostPlayedThisMonth": MessageLookupByLibrary.simpleMessage(
      "Most played this month",
    ),
    "smartPresetNeverPlayed": MessageLookupByLibrary.simpleMessage(
      "Never played",
    ),
    "smartPresetTopRated": MessageLookupByLibrary.simpleMessage("Top rated"),
    "smartPreviewFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t check the library. Try again later.",
    ),
    "smartPreviewTruncatedNote": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked. Add a genre, artist or date rule to narrow it.",
    ),
    "smartRefreshSection": MessageLookupByLibrary.simpleMessage("Refresh"),
    "smartRulesIncomplete": MessageLookupByLibrary.simpleMessage(
      "Some rules are incomplete.",
    ),
    "smartRulesTruncatedNote": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked. Narrow them in Edit rules.",
    ),
    "smartSongsPerArtist": MessageLookupByLibrary.simpleMessage(
      "songs per artist",
    ),
    "smartStartFrom": MessageLookupByLibrary.simpleMessage("Start from"),
    "smartTimesInTheLast": MessageLookupByLibrary.simpleMessage(
      "times in the last",
    ),
    "someoneElse": MessageLookupByLibrary.simpleMessage("Someone else"),
    "somethingAnswersNotCompanion": MessageLookupByLibrary.simpleMessage(
      "Something answers here, but it is not a JellyBox Companion.",
    ),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Uff! Something went wrong...",
    ),
    "song": MessageLookupByLibrary.simpleMessage("Song"),
    "songWithArtist": m122,
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsCount": m123,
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
    "stopPreview": MessageLookupByLibrary.simpleMessage("Stop preview"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "storageFreeOfTotal": m124,
    "streamingQuality": MessageLookupByLibrary.simpleMessage(
      "Streaming quality",
    ),
    "streamingQualityLimitNote": MessageLookupByLibrary.simpleMessage(
      "Songs above the limit are converted by your server. Changes apply from the next song.",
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
    "switchProfile": MessageLookupByLibrary.simpleMessage("Switch profile"),
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "switchUser": MessageLookupByLibrary.simpleMessage("Switch user"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "syncEverythingAgain": MessageLookupByLibrary.simpleMessage(
      "Sync everything again",
    ),
    "syncingEverythingAgain": MessageLookupByLibrary.simpleMessage(
      "Syncing everything again. This can take a minute.",
    ),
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
    "thisTv": MessageLookupByLibrary.simpleMessage("This TV"),
    "title": MessageLookupByLibrary.simpleMessage("Title"),
    "trackArtists": MessageLookupByLibrary.simpleMessage("Track artists"),
    "tracksCount": m125,
    "trust": MessageLookupByLibrary.simpleMessage("Trust"),
    "trustFromNowOn": m126,
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelReady": MessageLookupByLibrary.simpleMessage(
      "Remote access is set up and the tunnel is ready.",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("Turn off"),
    "tv": MessageLookupByLibrary.simpleMessage("TV"),
    "tvDeviceNameNote": m127,
    "tvFavouritesEmpty": MessageLookupByLibrary.simpleMessage(
      "Like albums and playlists to see them here",
    ),
    "tvHoldToRemoveProfile": MessageLookupByLibrary.simpleMessage(
      "Hold OK on a profile to remove it from this TV.",
    ),
    "tvLinkInstructions": MessageLookupByLibrary.simpleMessage(
      "On your phone or computer, open Settings → Connection, click \"Link a TV\" and type this code.",
    ),
    "tvLoginAccountHint": MessageLookupByLibrary.simpleMessage(
      "Enter your account details with the remote.",
    ),
    "tvLoginServerHint": MessageLookupByLibrary.simpleMessage(
      "Enter your server address with the remote, or pick a server found on your network.",
    ),
    "tvMode": MessageLookupByLibrary.simpleMessage("TV mode"),
    "tvModeNote": MessageLookupByLibrary.simpleMessage(
      "Auto turns it on in Plasma Bigscreen. Restart JellyBox to apply.",
    ),
    "tvNowConnected": m128,
    "tvQuickConnectHint": MessageLookupByLibrary.simpleMessage(
      "Quick Connect lets you approve this TV from a phone or computer where you are already signed in, so you do not have to type a password with the remote.",
    ),
    "typeCodeOnYourPhone": MessageLookupByLibrary.simpleMessage(
      "Type a code on your phone",
    ),
    "unavailableTrack": MessageLookupByLibrary.simpleMessage(
      "Unavailable track",
    ),
    "unknownAlbum": MessageLookupByLibrary.simpleMessage("Unknown album"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unpair": MessageLookupByLibrary.simpleMessage("Unpair"),
    "unpinFromHome": MessageLookupByLibrary.simpleMessage("Unpin from home"),
    "unpinFromSidebar": MessageLookupByLibrary.simpleMessage(
      "Unpin from sidebar",
    ),
    "untrustedCertificate": MessageLookupByLibrary.simpleMessage(
      "Untrusted certificate",
    ),
    "unverifiableCertificate": m129,
    "upNext": MessageLookupByLibrary.simpleMessage("Up next"),
    "updateAvailable": m130,
    "updatedJustNow": MessageLookupByLibrary.simpleMessage("just now"),
    "updatedYesterday": MessageLookupByLibrary.simpleMessage("yesterday"),
    "uploadFailed": MessageLookupByLibrary.simpleMessage("Upload failed."),
    "uploadingProgress": m131,
    "useOriginalCover": MessageLookupByLibrary.simpleMessage("Use original"),
    "useOwnFanartKeys": MessageLookupByLibrary.simpleMessage(
      "Use your own fanart.tv keys",
    ),
    "useVideoCoversSetting": MessageLookupByLibrary.simpleMessage(
      "Use video covers when available",
    ),
    "userOnServer": m132,
    "userToken": MessageLookupByLibrary.simpleMessage("User token"),
    "usingLinkWithPersonalKey": MessageLookupByLibrary.simpleMessage(
      "Using Jellybox Link with your personal key",
    ),
    "usingOwnProjectKey": MessageLookupByLibrary.simpleMessage(
      "Using your own project key",
    ),
    "versionBuildLabel": m133,
    "versionLabel": m134,
    "viewOn": MessageLookupByLibrary.simpleMessage("View on"),
    "viewOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "View on MusicBrainz",
    ),
    "viewOnSource": m135,
    "volumeNormalization": MessageLookupByLibrary.simpleMessage(
      "Volume normalization",
    ),
    "volumeNormalizationNote": MessageLookupByLibrary.simpleMessage(
      "Turns loud songs down so everything plays at a similar volume. Uses the loudness your server measured: Jellyfin 10.9 or newer, or ReplayGain tags on Navidrome. Per album keeps the volume differences inside an album. This device only, not when casting.",
    ),
    "waitForDownloadsToFinish": MessageLookupByLibrary.simpleMessage(
      "Wait for the current downloads to finish first",
    ),
    "waiting": MessageLookupByLibrary.simpleMessage("Waiting…"),
    "waitingForApproval": MessageLookupByLibrary.simpleMessage(
      "Waiting for approval",
    ),
    "wakingUp": MessageLookupByLibrary.simpleMessage("Waking up…"),
    "whatLinkSees": MessageLookupByLibrary.simpleMessage("What Link sees"),
    "whatsNew": MessageLookupByLibrary.simpleMessage("What\'s new"),
    "whileCharging": MessageLookupByLibrary.simpleMessage("While charging"),
    "whoIsIt": MessageLookupByLibrary.simpleMessage("Who is it?"),
    "whosListening": MessageLookupByLibrary.simpleMessage("Who\'s listening?"),
    "wifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "window": MessageLookupByLibrary.simpleMessage("Window"),
    "year": MessageLookupByLibrary.simpleMessage("Year"),
    "yes": MessageLookupByLibrary.simpleMessage("Yes"),
    "youMayAlsoLike": MessageLookupByLibrary.simpleMessage("You may also like"),
    "yourDevice": MessageLookupByLibrary.simpleMessage("Your device"),
    "yourFanartKeys": MessageLookupByLibrary.simpleMessage(
      "Your fanart.tv keys",
    ),
    "yourLikedSongs": MessageLookupByLibrary.simpleMessage("Your liked songs"),
    "yourMostPlayedLast30Days": MessageLookupByLibrary.simpleMessage(
      "Your most played songs, last 30 days",
    ),
    "youreOffline": MessageLookupByLibrary.simpleMessage("You\'re offline"),
  };
}

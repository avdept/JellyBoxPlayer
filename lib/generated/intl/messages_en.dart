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
      "${Intl.plural(count, one: 'after 1 song', other: 'after ${count} songs')}";

  static String m5(count) =>
      "${Intl.plural(count, one: '${count} album', other: '${count} albums')}";

  static String m6(count) =>
      "${Intl.plural(count, one: '1 album in your library', other: '${count} albums in your library')}";

  static String m7(name) => "${name} API";

  static String m8(version) => "App version: ${version}";

  static String m9(title) => "Ask Lidarr to search for ${title} again?";

  static String m10(name) => "Based on ${name}";

  static String m11(deviceName) =>
      "Unable to cast to ${deviceName} — switched back to this device.";

  static String m12(deviceName) =>
      "${deviceName} is now playing something else — switched back to this device.";

  static String m13(deviceName) =>
      "${deviceName} did not take the whole queue, so this device sends it one song at a time. Playback may stop when the phone locks.";

  static String m14(count) =>
      "${Intl.plural(count, one: 'Checked 1 song…', other: 'Checked ${count} songs…')}";

  static String m15(status) =>
      "The companion answered with an error (${status}).";

  static String m16(service) => "Connect ${service}";

  static String m17(name) => "Connected as ${name}";

  static String m18(url) => "Connected to ${url}";

  static String m19(url, version) => "Connected to ${url} (v${version})";

  static String m20(error) => "Connecting failed: ${error}";

  static String m21(status) => "Connection: ${status}";

  static String m22(email) => "Continue as ${email}";

  static String m23(name, playlist) =>
      "Could not add \"${name}\" to \"${playlist}\"";

  static String m24(name) => "Could not add \"${name}\" to playlist";

  static String m25(name) => "Could not open ${name}";

  static String m26(name) => "Could not open \"${name}\"";

  static String m27(name) => "Could not queue ${name}";

  static String m28(service, error) => "Could not reach ${service}: ${error}";

  static String m29(error) => "Could not read Lidarr settings: ${error}";

  static String m30(name) => "Could not read the songs of \"${name}\"";

  static String m31(error) => "Could not save the cover: ${error}";

  static String m32(error) => "Couldn\'t save: ${error}";

  static String m33(name) => "Could not start an instant mix for \"${name}\"";

  static String m34(name) => "Could not start a mix for \"${name}\"";

  static String m35(name) => "Could not start playing \"${name}\"";

  static String m36(count) => "Current online devices: ${count}";

  static String m37(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m38(count) =>
      "${Intl.plural(count, one: '${count} day', other: '${count} days')}";

  static String m39(name) => "Delete downloaded \"${name}\"?";

  static String m40(name) => "Delete \"${name}\"?";

  static String m41(name) => "Device name: ${name}";

  static String m42(number) => "Disc ${number}";

  static String m43(name) => "Discover music on ${name}";

  static String m44(count) => "Downloading ${count}";

  static String m45(percent) => "Downloading ${percent}";

  static String m46(count, size) =>
      "Its ${Intl.plural(count, one: '${count} downloaded song', other: '${count} downloaded songs')} (${size}) will be deleted from this device.";

  static String m47(name) => "Enable ${name} tab";

  static String m48(service) => "Enter the address of your ${service} server";

  static String m49(kind, service) =>
      "Enter your ${service} ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}";

  static String m50(service) => "Enter a valid ${service} API URL";

  static String m51(error) => "Error: ${error}";

  static String m52(fans) => "${fans} fans";

  static String m53(count) =>
      "${Intl.plural(count, one: '${count} file', other: '${count} files')}";

  static String m54(count) =>
      "${Intl.plural(count, one: '1 file was not used.', other: '${count} files were not used.')}";

  static String m55(source) => "From ${source}";

  static String m56(count) => "${count} GB";

  static String m57(count) => "${count} h ago";

  static String m58(hours, minutes) => "${hours} h ${minutes} min";

  static String m59(hours) => "${hours} h";

  static String m60(count) =>
      "${Intl.plural(count, one: 'in 1 minute', other: 'in ${count} minutes')}";

  static String m61(name) => "In ${name}";

  static String m62(name) => "In ${name} on this device";

  static String m63(count) =>
      "${Intl.plural(count, one: '${count} item', other: '${count} items')}";

  static String m64(letter) => "Jump to ${letter}";

  static String m65(kbps) => "${kbps} kbps";

  static String m66(name) =>
      "\"On opening\" playlists change on every open, so their downloads can\'t be updated. You can keep the songs of \"${name}\" that are on this device now, or remove them.";

  static String m67(year) => "Last day of ${year}";

  static String m68(error) => "Last.fm refused the connection: ${error}";

  static String m69(error) => "Last.fm refused the request: ${error}";

  static String m70(name) => "Library: ${name}";

  static String m71(title) => "Lidarr added \"${title}\"";

  static String m72(percent) => "Adding ${percent}%";

  static String m73(title, percent) =>
      "Lidarr adds \"${title}\" at ${percent}%";

  static String m74(title) => "Lidarr could not find \"${title}\".";

  static String m75(title) => "Lidarr has \"${title}\" but does not monitor it";

  static String m76(title) => "Lidarr is searching for \"${title}\"";

  static String m77(profile) => "Metadata: ${profile}";

  static String m78(title) => "Lidarr monitors \"${title}\"";

  static String m79(title) => "Lidarr now monitors \"${title}\"";

  static String m80(profile) => "Quality: ${profile}";

  static String m81(error) => "Lidarr request failed: ${error}";

  static String m82(folder) => "Root folder: ${folder}";

  static String m83(name) => "Log out of ${name}?";

  static String m84(name) => "Log out of ${name}";

  static String m85(host) => "Looking for it at ${host}…";

  static String m86(title) => "Looking up \"${title}\" in Lidarr…";

  static String m87(count) => "${count} MB";

  static String m88(count) => "${count} min";

  static String m89(count) => "${count} min ago";

  static String m90(count) =>
      "${Intl.plural(count, one: '1 minute', other: '${count} minutes')}";

  static String m91(minutes) => "${minutes} min";

  static String m92(artist) =>
      "Monitoring the artist tells Lidarr to monitor every album by ${artist}, not only this one. Lidarr will also keep adding new releases as they come out.";

  static String m93(name) => "More from ${name}";

  static String m94(name) => "\"${name}\" is already in Lidarr";

  static String m95(name) => "${name} group";

  static String m96(name) => "${name} Mix";

  static String m97(name) => "${name} Radio";

  static String m98(name) => "\"${name}\" will be removed from this device.";

  static String m99(name) => "${name}\'s mix";

  static String m100(name) => "New downloads are saved to ${name}";

  static String m101(host) =>
      "No DLNA device answered at ${host}. Check the address, or enter the full URL of its description file.";

  static String m102(name) => "No downloaded ${name} yet.";

  static String m103(name) => "No mix available for \"${name}\"";

  static String m104(name, query) => "No ${name} for “${query}”";

  static String m105(query) => "No results for “${query}”";

  static String m106(name) => "No songs found for \"${name}\"";

  static String m107(host) => "Not reachable at ${host}";

  static String m108(url) => "Nothing answers at ${url}.";

  static String m109(name) => "Nothing to add from \"${name}\"";

  static String m110(name) => "Nothing to play for \"${name}\"";

  static String m111(name) => "Nothing to play in \"${name}\"";

  static String m112(name) => "Nothing to queue in \"${name}\"";

  static String m113(name) => "Nothing to resume in \"${name}\"";

  static String m114(date) =>
      "Downloaded songs aren\'t updated for \"On opening\" playlists. Last updated ${date}.";

  static String m115(name) => "Paired with ${name}";

  static String m116(name, url) => "Paired with ${name} (${url})";

  static String m117(date) => "Pinned on ${date}";

  static String m118(count) =>
      "${Intl.plural(count, one: 'Played once in the last 30 days', other: 'Played ${count} times in the last 30 days')}";

  static String m119(count) =>
      "${Intl.plural(count, one: 'Played once this week', other: 'Played ${count} times this week')}";

  static String m120(name) => "Playing on ${name}";

  static String m121(name) => "Playing on ${name}. Choose a device";

  static String m122(count) =>
      "${Intl.plural(count, one: '${count} playlist', other: '${count} playlists')}";

  static String m123(name) =>
      "Downloads can be saved to ${name} only when there are no downloads on this device, including downloads from your other servers and accounts. Remove them, then change this setting.";

  static String m124(name) => "Remove ${name}";

  static String m125(name) => "Remove ${name}?";

  static String m126(name) => "Removed \"${name}\" from downloads";

  static String m127(name) => "Removed \"${name}\"";

  static String m128(song) => "Resume · ${song}";

  static String m129(name) => "Saved \"${name}\" to your server";

  static String m130(count) => "See all ${count}";

  static String m131(host) =>
      "${host} uses a self-signed certificate, so its identity cannot be verified automatically.";

  static String m132(name) => "Server: ${name}";

  static String m133(kind, service) =>
      "${service} rejected the saved ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}. Connect again with a new one.";

  static String m134(kind, service) =>
      "${service} did not accept this ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}";

  static String m135(count) =>
      "${Intl.plural(count, one: 'Send the details of the DLNA device on your network? It stays private and is only used to build proper support for different manufacturers.', other: 'Send the details of the ${count} DLNA devices on your network? It stays private and is only used to build proper support for different manufacturers.')}";

  static String m136(count) => "Show all ${count} songs";

  static String m137(count) =>
      "${Intl.plural(count, one: 'Show 1 hidden live cover', other: 'Show ${count} hidden live covers')}";

  static String m138(count) =>
      "${Intl.plural(count, one: 'At least 1 song matches', other: 'At least ${count} songs match')}";

  static String m139(count, kept) =>
      "${Intl.plural(count, one: 'At least 1 song matches, ${kept} kept', other: 'At least ${count} songs match, ${kept} kept')}";

  static String m140(count) =>
      "${Intl.plural(count, one: '1 song matches', other: '${count} songs match')}";

  static String m141(count, kept) =>
      "${Intl.plural(count, one: '1 song matches, ${kept} kept', other: '${count} songs match, ${kept} kept')}";

  static String m142(mode) => "Updates: ${mode}";

  static String m143(artist) => "Song • ${artist}";

  static String m144(count) =>
      "${Intl.plural(count, one: '${count} song', other: '${count} songs')}";

  static String m145(field, direction) => "By ${field} · ${direction}";

  static String m146(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m147(free, total) => "${free} free of ${total}.";

  static String m148(count) =>
      "${Intl.plural(count, one: '1 track', other: '${count} tracks')}";

  static String m149(host) =>
      "JellyBox will trust ${host} from now on, even if its certificate changes. Only continue if this is your server.";

  static String m150(defaultName) =>
      "Other devices see this name in the continuity device picker. Leave it empty to use \"${defaultName}\".";

  static String m151(name) => "${name} is now connected to your account.";

  static String m152(host) =>
      "${host} uses a certificate that cannot be verified automatically.";

  static String m153(version) => "JellyBox ${version} is available";

  static String m154(when) => "Updated ${when}";

  static String m155(sent, total) => "Uploading ${sent} of ${total}";

  static String m156(userName, serverName) => "${userName} on ${serverName}";

  static String m157(version, build) => "Version ${version} (${build})";

  static String m158(version) => "Version ${version}";

  static String m159(source) => "View on ${source}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "aboutSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Privacy, changelog, version",
    ),
    "accentColour": MessageLookupByLibrary.simpleMessage("Accent colour"),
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
    "addGroup": MessageLookupByLibrary.simpleMessage("Add group"),
    "addNew": MessageLookupByLibrary.simpleMessage("Add new"),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "addProfileFrom": MessageLookupByLibrary.simpleMessage(
      "Add a profile from",
    ),
    "addRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Add remote address",
    ),
    "addRule": MessageLookupByLibrary.simpleMessage("Add rule"),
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
    "adding": MessageLookupByLibrary.simpleMessage("Adding…"),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressDidNotAnswer": MessageLookupByLibrary.simpleMessage(
      "That address did not answer.",
    ),
    "addressDifferentServer": MessageLookupByLibrary.simpleMessage(
      "That address answers as a different server.",
    ),
    "addressIsNotServiceServer": m3,
    "addresses": MessageLookupByLibrary.simpleMessage("Addresses"),
    "afterSongsCount": m4,
    "afterThisSong": MessageLookupByLibrary.simpleMessage("after this song"),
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
    "albumsCount": m5,
    "albumsInYourLibrary": m6,
    "allAlbumsWillBeMonitored": MessageLookupByLibrary.simpleMessage(
      "All albums will be monitored",
    ),
    "allDone": MessageLookupByLibrary.simpleMessage("All done"),
    "allFilter": MessageLookupByLibrary.simpleMessage("All"),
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
    "alreadyInThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "Already in this playlist",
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
    "apiWithName": m7,
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appFont": MessageLookupByLibrary.simpleMessage("App font"),
    "appLogSubtitle": MessageLookupByLibrary.simpleMessage(
      "A record of playback, connections and errors from the last days. Attach it when reporting a problem. It contains your server addresses and song titles.",
    ),
    "appVersionLabel": m8,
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
    "askLidarrSearchAgain": m9,
    "asleep": MessageLookupByLibrary.simpleMessage("Asleep"),
    "audioPlayer": MessageLookupByLibrary.simpleMessage("Audio player"),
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
    "basedOn": m10,
    "betaBadge": MessageLookupByLibrary.simpleMessage("BETA"),
    "broadcasts": MessageLookupByLibrary.simpleMessage("Broadcasts"),
    "browse": MessageLookupByLibrary.simpleMessage("Browse"),
    "browseGenres": MessageLookupByLibrary.simpleMessage("Browse genres"),
    "browseTabs": MessageLookupByLibrary.simpleMessage("Browse tabs"),
    "buyMeACoffee": MessageLookupByLibrary.simpleMessage("Buy me a coffee"),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAhead": MessageLookupByLibrary.simpleMessage("Cache ahead"),
    "cacheEmptied": MessageLookupByLibrary.simpleMessage("Cache emptied"),
    "cacheLimit": MessageLookupByLibrary.simpleMessage("Cache limit"),
    "cachedTrack": MessageLookupByLibrary.simpleMessage("Cached track"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelAll": MessageLookupByLibrary.simpleMessage("Cancel all"),
    "cancelPairing": MessageLookupByLibrary.simpleMessage("Cancel pairing"),
    "cancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "carTakesQueueSetting": MessageLookupByLibrary.simpleMessage(
      "Continue the other device\'s queue here when the car connects",
    ),
    "cards": MessageLookupByLibrary.simpleMessage("Cards"),
    "castFailed": m11,
    "castFailureReported": MessageLookupByLibrary.simpleMessage(
      "An error report was submitted and Alex will look into whether this device can be supported.",
    ),
    "castTakenOver": m12,
    "castTrackByTrack": m13,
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
    "checkConnectionAndTryAgain": MessageLookupByLibrary.simpleMessage(
      "Check your connection and try again.",
    ),
    "checkedSongs": m14,
    "checking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "checkingDownloadedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Checking downloaded playlists for changes.",
    ),
    "checkingYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Checking your library…",
    ),
    "choose": MessageLookupByLibrary.simpleMessage("Choose"),
    "chooseALibrary": MessageLookupByLibrary.simpleMessage("Choose a library"),
    "chooseAllForOtherResults": MessageLookupByLibrary.simpleMessage(
      "Choose \"all\" to see the other results.",
    ),
    "chooseLidarrRootFolderFirst": MessageLookupByLibrary.simpleMessage(
      "Choose a root folder for Lidarr in Settings first.",
    ),
    "chooseWhichArtistsToBrowse": MessageLookupByLibrary.simpleMessage(
      "Choose which artists to browse",
    ),
    "christmasEveGreeting": MessageLookupByLibrary.simpleMessage(
      "Hi, it\'s Alex, the developer of JellyBox. I hope tonight is calm, warm and full of good music. Thank you for having JellyBox with you.",
    ),
    "classicLook": MessageLookupByLibrary.simpleMessage("Classic look"),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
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
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeFilter": MessageLookupByLibrary.simpleMessage("Close filter"),
    "closeLyrics": MessageLookupByLibrary.simpleMessage("Close lyrics"),
    "closeMenu": MessageLookupByLibrary.simpleMessage("Close menu"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "cloudConnectNote": MessageLookupByLibrary.simpleMessage(
      "Hitting connect will either create new account or sign in to existing account.",
    ),
    "cloudSignInIntro": MessageLookupByLibrary.simpleMessage(
      "Sign in to play across your devices - start on one, carry on with another.",
    ),
    "code": MessageLookupByLibrary.simpleMessage("Code"),
    "codeCopied": MessageLookupByLibrary.simpleMessage("Code copied"),
    "codeExpiredStartAgain": MessageLookupByLibrary.simpleMessage(
      "The code expired. Start again.",
    ),
    "codeWorksFor10Minutes": MessageLookupByLibrary.simpleMessage(
      "The code works for 10 minutes.",
    ),
    "collapseSidebar": MessageLookupByLibrary.simpleMessage("Collapse sidebar"),
    "colorTheme": MessageLookupByLibrary.simpleMessage("Colour theme"),
    "companionAnsweredWithError": m15,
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
    "connectService": m16,
    "connectToJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "Connect to Jellybox Link",
    ),
    "connectToPlayOnOtherDevices": MessageLookupByLibrary.simpleMessage(
      "Connect to play on your other devices",
    ),
    "connectedAs": m17,
    "connectedTo": m18,
    "connectedToADifferentServer": MessageLookupByLibrary.simpleMessage(
      "Connected to a different server",
    ),
    "connectedToJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "Connected to Jellybox Link",
    ),
    "connectedToVersion": m19,
    "connecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "connectingFailed": m20,
    "connection": MessageLookupByLibrary.simpleMessage("Connection"),
    "connectionProblem": MessageLookupByLibrary.simpleMessage(
      "Connection problem",
    ),
    "connectionSettingsSummary": MessageLookupByLibrary.simpleMessage(
      "Jellybox Link, streaming quality, cache, downloads",
    ),
    "connectionStatus": m21,
    "contentUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Content update interval",
    ),
    "contentUpdateIntervalNote": MessageLookupByLibrary.simpleMessage(
      "How often the home page refreshes and downloaded playlists check your server for changes.",
    ),
    "continueAs": m22,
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
    "couldNotAddNameToPlaylist": m23,
    "couldNotAddToPlaylist": m24,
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
    "couldNotLoadSongs": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the songs.",
    ),
    "couldNotLoadTapToRetry": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load · tap to retry",
    ),
    "couldNotLoadThisAlbum": MessageLookupByLibrary.simpleMessage(
      "Could not load this album.",
    ),
    "couldNotLoadThisGenre": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load this genre.",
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
    "couldNotOpen": m25,
    "couldNotOpenQuoted": m26,
    "couldNotQueue": m27,
    "couldNotReachService": m28,
    "couldNotReadDownloads": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t read your downloads.",
    ),
    "couldNotReadLidarrRootFolders": MessageLookupByLibrary.simpleMessage(
      "Could not read the Lidarr root folders.",
    ),
    "couldNotReadLidarrSettings": m29,
    "couldNotReadSongsOf": m30,
    "couldNotRefreshShowingLastResult": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh. Showing the last result.",
    ),
    "couldNotSaveCover": m31,
    "couldNotSaveError": m32,
    "couldNotSavePlaylistToServer": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the playlist to your server.",
    ),
    "couldNotShuffleYourSongs": MessageLookupByLibrary.simpleMessage(
      "Could not shuffle your songs",
    ),
    "couldNotStartInstantMixFor": m33,
    "couldNotStartMixFor": m34,
    "couldNotStartPlaying": m35,
    "couldNotTakeOver": MessageLookupByLibrary.simpleMessage(
      "Could not take over",
    ),
    "cover": MessageLookupByLibrary.simpleMessage("Cover"),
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
    "createAKey": MessageLookupByLibrary.simpleMessage("Create a key"),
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
    "currentMarker": MessageLookupByLibrary.simpleMessage("Current"),
    "currentOnlineDevices": m36,
    "dateAdded": MessageLookupByLibrary.simpleMessage("Date Added"),
    "dateAddedField": MessageLookupByLibrary.simpleMessage("Date added"),
    "dateLiked": MessageLookupByLibrary.simpleMessage("Date Liked"),
    "daysAgo": m37,
    "daysCount": m38,
    "defaultBrowseTab": MessageLookupByLibrary.simpleMessage(
      "Default browse tab",
    ),
    "defaultStartPage": MessageLookupByLibrary.simpleMessage(
      "Default start page",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteDownloadQuestion": MessageLookupByLibrary.simpleMessage(
      "Delete download?",
    ),
    "deleteDownloadedNameQuestion": m39,
    "deleteNameQuestion": m40,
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
    "deviceNameLabel": m41,
    "deviceNameNote": MessageLookupByLibrary.simpleMessage(
      "Name of this device in the continuity device picker.",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disableAutoGeneratedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Disable auto-generated playlists",
    ),
    "disabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "discNumber": m42,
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
    "discoverMusicOn": m43,
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "donate": MessageLookupByLibrary.simpleMessage("Donate"),
    "donateIntro": MessageLookupByLibrary.simpleMessage(
      "Hey, I\'m Alex, the developer behind JellyBox. I work on it every day to ship new features and improvements. If you ever wondered how to say thank you, a single coffee says more than anything else.",
    ),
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
    "downloadSettings": MessageLookupByLibrary.simpleMessage(
      "Download settings",
    ),
    "downloadSyncNote": MessageLookupByLibrary.simpleMessage(
      "Downloaded playlists follow your server: new songs are downloaded and removed songs are deleted. Otherwise this only happens on Wi-Fi.",
    ),
    "downloadSyncOnCellularSetting": MessageLookupByLibrary.simpleMessage(
      "Update downloaded playlists on cellular",
    ),
    "downloadTo": MessageLookupByLibrary.simpleMessage("Download to"),
    "downloaded": MessageLookupByLibrary.simpleMessage("Downloaded"),
    "downloadedToThisDevice": MessageLookupByLibrary.simpleMessage(
      "Downloaded to this device",
    ),
    "downloadingCount": m44,
    "downloadingPercent": m45,
    "downloads": MessageLookupByLibrary.simpleMessage("Downloads"),
    "downloadsDeletedNote": m46,
    "downloadsStillAvailable": MessageLookupByLibrary.simpleMessage(
      "Downloads are still available",
    ),
    "dragAndDropFilesAndFolders": MessageLookupByLibrary.simpleMessage(
      "Drag & drop your files and folders",
    ),
    "dropToAddToLibrary": MessageLookupByLibrary.simpleMessage(
      "Drop to add to your library",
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
    "enableBrowseTab": m47,
    "enablePins": MessageLookupByLibrary.simpleMessage("Enable pins"),
    "enabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "enterANameFirst": MessageLookupByLibrary.simpleMessage(
      "Enter a name first.",
    ),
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
    "enterServiceServerAddress": m48,
    "enterServiceToken": m49,
    "enterTheServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter the server address.",
    ),
    "enterValidServiceApiUrl": m50,
    "enterYourServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter your server address",
    ),
    "eps": MessageLookupByLibrary.simpleMessage("EPs"),
    "errorWithDetails": m51,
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
    "fansCount": m52,
    "fast": MessageLookupByLibrary.simpleMessage("Fast"),
    "favourites": MessageLookupByLibrary.simpleMessage("Favourites"),
    "filesCount": m53,
    "filesNotUsed": m54,
    "findInThisList": MessageLookupByLibrary.simpleMessage("Find in this list"),
    "finishConnecting": MessageLookupByLibrary.simpleMessage(
      "Finish connecting",
    ),
    "finishedListening": MessageLookupByLibrary.simpleMessage(
      "Finished listening",
    ),
    "flippingCoversBehindPlayerSetting": MessageLookupByLibrary.simpleMessage(
      "Show flipping covers behind the player",
    ),
    "floating": MessageLookupByLibrary.simpleMessage("Floating"),
    "flowTuning": MessageLookupByLibrary.simpleMessage("Flow tuning"),
    "fluid": MessageLookupByLibrary.simpleMessage("Fluid"),
    "forget": MessageLookupByLibrary.simpleMessage("Forget"),
    "forgetDevice": MessageLookupByLibrary.simpleMessage("Forget device"),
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
    "fromSource": m55,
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
    "genreMix": MessageLookupByLibrary.simpleMessage("Genre mix"),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getACode": MessageLookupByLibrary.simpleMessage("Get a code"),
    "getKeysOnFanart": MessageLookupByLibrary.simpleMessage(
      "Get keys on fanart.tv",
    ),
    "getTokenFromListenBrainz": MessageLookupByLibrary.simpleMessage(
      "Get your token from listenbrainz.org",
    ),
    "getYourToken": MessageLookupByLibrary.simpleMessage("Get your token"),
    "gigabytesLabel": m56,
    "githubSponsors": MessageLookupByLibrary.simpleMessage("GitHub Sponsors"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "goToAlbum": MessageLookupByLibrary.simpleMessage("Go to album"),
    "goToArtist": MessageLookupByLibrary.simpleMessage("Go to artist"),
    "gotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "groupVolume": MessageLookupByLibrary.simpleMessage("Group volume"),
    "hard": MessageLookupByLibrary.simpleMessage("Hard"),
    "hardEdges": MessageLookupByLibrary.simpleMessage("Hard edges"),
    "hideContinuityInCastPickerSetting": MessageLookupByLibrary.simpleMessage(
      "Hide continuity from cast selector",
    ),
    "hideFavourites": MessageLookupByLibrary.simpleMessage("Hide favourites"),
    "hideLiveCover": MessageLookupByLibrary.simpleMessage("Hide live cover"),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "hideLyricsAndQueue": MessageLookupByLibrary.simpleMessage(
      "Hide lyrics and queue",
    ),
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
    "hideTitlesOnCustomCovers": MessageLookupByLibrary.simpleMessage(
      "Hide titles on tiles with a custom cover",
    ),
    "hideToTray": MessageLookupByLibrary.simpleMessage("Hide to tray"),
    "highestFirst": MessageLookupByLibrary.simpleMessage("Highest first"),
    "history": MessageLookupByLibrary.simpleMessage("History"),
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
    "hour": MessageLookupByLibrary.simpleMessage("Hour"),
    "hoursAgo": m57,
    "hoursMinutesShort": m58,
    "hoursShort": m59,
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
    "inMinutesCount": m60,
    "inNamed": m61,
    "inNamedOnThisDevice": m62,
    "inUse": MessageLookupByLibrary.simpleMessage("In use"),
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
    "itemsCount": m63,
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
    "join": MessageLookupByLibrary.simpleMessage("Join"),
    "joinDiscord": MessageLookupByLibrary.simpleMessage("Join Discord"),
    "joinDiscordSubtitle": MessageLookupByLibrary.simpleMessage(
      "Chat with the me (Alex, the developer) and other users",
    ),
    "joinGroup": MessageLookupByLibrary.simpleMessage("Join group"),
    "jumpBackIn": MessageLookupByLibrary.simpleMessage("Jump back in"),
    "jumpToALetter": MessageLookupByLibrary.simpleMessage("Jump to a letter"),
    "jumpToLetter": m64,
    "kbpsLabel": m65,
    "keepDownload": MessageLookupByLibrary.simpleMessage("Keep download"),
    "keepOnOpeningDownloadNote": m66,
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
    "largerLyrics": MessageLookupByLibrary.simpleMessage("Larger lyrics"),
    "lastDayOfYear": m67,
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
    "lastFmRefusedConnection": m68,
    "lastFmRefusedRequest": m69,
    "lastFmRejectedKeyAndSecret": MessageLookupByLibrary.simpleMessage(
      "Last.fm did not accept this API key and secret",
    ),
    "lastFmRejectedSession": MessageLookupByLibrary.simpleMessage(
      "Last.fm rejected the saved session. Connect again.",
    ),
    "lastFmWaitingForAllow": MessageLookupByLibrary.simpleMessage(
      "Waiting for you to allow JellyBox on Last.fm.",
    ),
    "lastPlayed": MessageLookupByLibrary.simpleMessage("Last played"),
    "layout": MessageLookupByLibrary.simpleMessage("Layout"),
    "leave": MessageLookupByLibrary.simpleMessage("Leave"),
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
    "libraryNamed": m70,
    "lidarrAddedTitle": m71,
    "lidarrAddingPercent": m72,
    "lidarrAddsTitleAt": m73,
    "lidarrApiKeyNote": MessageLookupByLibrary.simpleMessage(
      "The API key is under Settings > General in Lidarr.",
    ),
    "lidarrCouldNotFind": m74,
    "lidarrFoundPickOne": MessageLookupByLibrary.simpleMessage(
      "Lidarr found these, pick the right one:",
    ),
    "lidarrHasTitleNotMonitored": m75,
    "lidarrHideAddButtonSetting": MessageLookupByLibrary.simpleMessage(
      "Hide \"Add to Lidarr\"",
    ),
    "lidarrIsSearchingFor": m76,
    "lidarrMetadataValue": m77,
    "lidarrMonitored": MessageLookupByLibrary.simpleMessage("Monitored"),
    "lidarrMonitorsTitle": m78,
    "lidarrNotConnected": MessageLookupByLibrary.simpleMessage(
      "Lidarr is not connected",
    ),
    "lidarrNowMonitors": m79,
    "lidarrQualityValue": m80,
    "lidarrRequestFailed": m81,
    "lidarrRootFolderValue": m82,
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
    "limitSongsPerArtist": MessageLookupByLibrary.simpleMessage(
      "Limit songs per artist",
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
    "linking": MessageLookupByLibrary.simpleMessage("Linking…"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "liveCoverArt": MessageLookupByLibrary.simpleMessage("Live cover art"),
    "loadMore": MessageLookupByLibrary.simpleMessage("Load more…"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "loadingPreview": MessageLookupByLibrary.simpleMessage("Loading preview"),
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
    "logOutOfName": m83,
    "logOutOfServer": m84,
    "logOutOfThisServer": MessageLookupByLibrary.simpleMessage(
      "Log out of this server",
    ),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "loginToLastProfile": MessageLookupByLibrary.simpleMessage(
      "Login to last profile",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "look": MessageLookupByLibrary.simpleMessage("Look"),
    "lookingForItAt": m85,
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lookingItUpOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "Looking it up on MusicBrainz…",
    ),
    "lookingOnYourNetwork": MessageLookupByLibrary.simpleMessage(
      "Looking on your network…",
    ),
    "lookingUpInLidarr": m86,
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
    "lyricsAndQueue": MessageLookupByLibrary.simpleMessage("Lyrics and queue"),
    "lyricsAndQueueBesidePlayerSetting": MessageLookupByLibrary.simpleMessage(
      "Show lyrics and queue beside the player",
    ),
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
    "megabytesLabel": m87,
    "menu": MessageLookupByLibrary.simpleMessage("Menu"),
    "merryChristmasEve": MessageLookupByLibrary.simpleMessage(
      "Merry Christmas Eve",
    ),
    "metadataProfile": MessageLookupByLibrary.simpleMessage("Metadata profile"),
    "middle": MessageLookupByLibrary.simpleMessage("Middle"),
    "minimal": MessageLookupByLibrary.simpleMessage("Minimal"),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimize"),
    "minute": MessageLookupByLibrary.simpleMessage("Minute"),
    "minutes": MessageLookupByLibrary.simpleMessage("Minutes"),
    "minutesAbbreviated": m88,
    "minutesAgo": m89,
    "minutesCount": m90,
    "minutesShort": m91,
    "mix": MessageLookupByLibrary.simpleMessage("Mix"),
    "mixNoLongerAvailable": MessageLookupByLibrary.simpleMessage(
      "This mix is no longer available",
    ),
    "mixOrder": MessageLookupByLibrary.simpleMessage("Mix order"),
    "monitor": MessageLookupByLibrary.simpleMessage("Monitor"),
    "monitorArtist": MessageLookupByLibrary.simpleMessage("Monitor artist"),
    "monitorArtistNote": m92,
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
    "moreFrom": m93,
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "mosaic": MessageLookupByLibrary.simpleMessage("Mosaic"),
    "mostPlayedLast30Days": MessageLookupByLibrary.simpleMessage(
      "Most played in the last 30 days",
    ),
    "multiLibrarySelectionSetting": MessageLookupByLibrary.simpleMessage(
      "Allow multi-library selection",
    ),
    "multiUserSetting": MessageLookupByLibrary.simpleMessage(
      "Enable multi-user usage",
    ),
    "music": MessageLookupByLibrary.simpleMessage("Music"),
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
    "muted": MessageLookupByLibrary.simpleMessage("Muted"),
    "myNewPlaylist": MessageLookupByLibrary.simpleMessage("My new playlist"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameAlreadyInLidarr": m94,
    "nameGroup": m95,
    "nameMix": m96,
    "nameRadio": m97,
    "nameWillBeRemovedFromDevice": m98,
    "namesMix": m99,
    "navigation": MessageLookupByLibrary.simpleMessage("Navigation"),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "newDownloadsSavedTo": m100,
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newSmartPlaylist": MessageLookupByLibrary.simpleMessage(
      "New smart playlist",
    ),
    "newYearsEveGreeting": MessageLookupByLibrary.simpleMessage(
      "Hi, it\'s Alex, the developer of JellyBox. Pick a good song for midnight, and thank you for being part of this year with me.",
    ),
    "newestFirst": MessageLookupByLibrary.simpleMessage("Newest first"),
    "newestRelease": MessageLookupByLibrary.simpleMessage("Newest release"),
    "next": MessageLookupByLibrary.simpleMessage("Next"),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noAlbums": MessageLookupByLibrary.simpleMessage("No albums"),
    "noAlbumsFound": MessageLookupByLibrary.simpleMessage("No albums found."),
    "noAlbumsFoundInFiles": MessageLookupByLibrary.simpleMessage(
      "No albums found in these files.",
    ),
    "noAlbumsInThisGenre": MessageLookupByLibrary.simpleMessage(
      "No albums in this genre.",
    ),
    "noAlbumsInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "No albums in your library.",
    ),
    "noCastOrDlnaDevicesFound": MessageLookupByLibrary.simpleMessage(
      "No Cast or DLNA devices found on this network.",
    ),
    "noCompanionFound": MessageLookupByLibrary.simpleMessage(
      "No companion found on your network.",
    ),
    "noDlnaDeviceAnswered": m101,
    "noDlnaDevicesFound": MessageLookupByLibrary.simpleMessage(
      "No DLNA devices found on this network.",
    ),
    "noDownloadedNamedYet": m102,
    "noDownloads": MessageLookupByLibrary.simpleMessage("No downloads"),
    "noDownloadsYet": MessageLookupByLibrary.simpleMessage("No downloads yet"),
    "noFavouritesYet": MessageLookupByLibrary.simpleMessage(
      "You haven\'t favourited anything yet.",
    ),
    "noIcon": MessageLookupByLibrary.simpleMessage("No icon"),
    "noLibrariesFound": MessageLookupByLibrary.simpleMessage(
      "No libraries found :(",
    ),
    "noLimit": MessageLookupByLibrary.simpleMessage("No limit"),
    "noLogYet": MessageLookupByLibrary.simpleMessage("There is no log yet"),
    "noLyricsForThisTrack": MessageLookupByLibrary.simpleMessage(
      "No lyrics for this track",
    ),
    "noMixAvailableFor": m103,
    "noMusicLibrariesFound": MessageLookupByLibrary.simpleMessage(
      "No music libraries found on this server",
    ),
    "noNamedForQuery": m104,
    "noOtherDevicesOnJellyboxLink": MessageLookupByLibrary.simpleMessage(
      "No other devices are signed in to Jellybox Link.",
    ),
    "noPlaylistsYet": MessageLookupByLibrary.simpleMessage("No playlists yet."),
    "noPreview": MessageLookupByLibrary.simpleMessage("No preview"),
    "noResults": MessageLookupByLibrary.simpleMessage("No results"),
    "noResultsFor": m105,
    "noServerAnsweredAtAddress": MessageLookupByLibrary.simpleMessage(
      "No Jellyfin, Emby or Subsonic server answered at this address.",
    ),
    "noSongs": MessageLookupByLibrary.simpleMessage("No songs."),
    "noSongsDownloadedOnTheirOwn": MessageLookupByLibrary.simpleMessage(
      "No songs downloaded on their own yet.",
    ),
    "noSongsFoundFor": m106,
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
    "notInThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "Not in this playlist",
    ),
    "notInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "notLikedAnythingYet": MessageLookupByLibrary.simpleMessage(
      "You haven\'t liked anything yet.",
    ),
    "notNow": MessageLookupByLibrary.simpleMessage("Not now"),
    "notReachableAt": m107,
    "nothingAnswersAt": m108,
    "nothingDownloadedYet": MessageLookupByLibrary.simpleMessage(
      "Nothing downloaded yet.",
    ),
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
    "nothingToAddFrom": m109,
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to download",
    ),
    "nothingToPlayFor": m110,
    "nothingToPlayIn": m111,
    "nothingToQueueIn": m112,
    "nothingToResumeIn": m113,
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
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
    "offlineMode": MessageLookupByLibrary.simpleMessage("Offline mode"),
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
    "oldestFirst": MessageLookupByLibrary.simpleMessage("Oldest first"),
    "onClose": MessageLookupByLibrary.simpleMessage("On close"),
    "onOpeningDownloadFrozenNote": m114,
    "onRepeat": MessageLookupByLibrary.simpleMessage("On repeat"),
    "onRepeatThisWeek": MessageLookupByLibrary.simpleMessage(
      "On repeat this week",
    ),
    "onYourNetwork": MessageLookupByLibrary.simpleMessage("On your network"),
    "oneLibraryMustStaySelected": MessageLookupByLibrary.simpleMessage(
      "One library has to stay selected.",
    ),
    "oneTabMustStayOn": MessageLookupByLibrary.simpleMessage(
      "One tab has to stay on.",
    ),
    "online": MessageLookupByLibrary.simpleMessage("Online"),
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
    "openSettings": MessageLookupByLibrary.simpleMessage("Open settings"),
    "orUseAccountOnThisTv": MessageLookupByLibrary.simpleMessage(
      "Or use an account already on this TV:",
    ),
    "original": MessageLookupByLibrary.simpleMessage("Original"),
    "originalOrder": MessageLookupByLibrary.simpleMessage("Original order"),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "pair": MessageLookupByLibrary.simpleMessage("Pair"),
    "pairCompanionFirst": MessageLookupByLibrary.simpleMessage(
      "Pair with the companion in Settings > Integrations first.",
    ),
    "pairWithCompanion": MessageLookupByLibrary.simpleMessage(
      "Pair with the companion",
    ),
    "pairedWith": m115,
    "pairedWithNamed": m116,
    "panelTranslucentSetting": MessageLookupByLibrary.simpleMessage(
      "Make panels semi-transparent",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pasteListenBrainzToken": MessageLookupByLibrary.simpleMessage(
      "Paste the user token from your ListenBrainz settings.",
    ),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "perAlbum": MessageLookupByLibrary.simpleMessage("Per album"),
    "perSong": MessageLookupByLibrary.simpleMessage("Per song"),
    "periodDays": MessageLookupByLibrary.simpleMessage("days"),
    "periodMonths": MessageLookupByLibrary.simpleMessage("months"),
    "periodWeeks": MessageLookupByLibrary.simpleMessage("weeks"),
    "personalKey": MessageLookupByLibrary.simpleMessage("Personal key"),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pin": MessageLookupByLibrary.simpleMessage("Pin"),
    "pinToHome": MessageLookupByLibrary.simpleMessage("Pin to home"),
    "pinToSidebar": MessageLookupByLibrary.simpleMessage("Pin to sidebar"),
    "pinToStart": MessageLookupByLibrary.simpleMessage("Pin to start"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "pinnedOn": m117,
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
    "playedTimesLast30Days": m118,
    "playedTimesThisWeek": m119,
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
    "playingOn": m120,
    "playingOnADifferentServer": MessageLookupByLibrary.simpleMessage(
      "Playing on a different server",
    ),
    "playingOnChooseDevice": m121,
    "playlist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "playlistCover": MessageLookupByLibrary.simpleMessage("Playlist cover"),
    "playlistName": MessageLookupByLibrary.simpleMessage("Playlist name"),
    "playlistNoSongsYet": MessageLookupByLibrary.simpleMessage(
      "This playlist has no songs yet.",
    ),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playlistsCount": m122,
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
    "previous": MessageLookupByLibrary.simpleMessage("Previous"),
    "privacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "progressBarInfrequent": MessageLookupByLibrary.simpleMessage(
      "Infrequent (2/s)",
    ),
    "progressBarLive": MessageLookupByLibrary.simpleMessage("Live"),
    "progressBarMedium": MessageLookupByLibrary.simpleMessage("Medium (4/s)"),
    "progressBarUpdateFrequency": MessageLookupByLibrary.simpleMessage(
      "Progress bar update frequency",
    ),
    "progressBarUpdateFrequencyNote": MessageLookupByLibrary.simpleMessage(
      "On computers with lower-end hardware, updating less often can reduce resource usage while music plays.",
    ),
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
    "randomOrder": MessageLookupByLibrary.simpleMessage("Random order"),
    "rate": MessageLookupByLibrary.simpleMessage("Rate"),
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
    "recent": MessageLookupByLibrary.simpleMessage("Recent"),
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
    "refreshing": MessageLookupByLibrary.simpleMessage("Refreshing…"),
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
    "releaseDate": MessageLookupByLibrary.simpleMessage("Release date"),
    "releaseNotes": MessageLookupByLibrary.simpleMessage("Release notes"),
    "releaseTypeCompilation": MessageLookupByLibrary.simpleMessage(
      "Compilation",
    ),
    "releaseTypeSingle": MessageLookupByLibrary.simpleMessage("Single"),
    "released": MessageLookupByLibrary.simpleMessage("Released"),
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
    "removeDownloadsFirstBody": m123,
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
    "removeNamed": m124,
    "removeProfileMessage": MessageLookupByLibrary.simpleMessage(
      "Their servers are signed out on this device and their downloads are deleted.",
    ),
    "removeProfileQuestion": m125,
    "removeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Remove remote address",
    ),
    "removeRule": MessageLookupByLibrary.simpleMessage("Remove rule"),
    "removedFromDownloads": m126,
    "removedFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Successfully removed item from playlist",
    ),
    "removedName": m127,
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
    "resumeAtSong": m128,
    "resync": MessageLookupByLibrary.simpleMessage("Resync"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "reverseOrder": MessageLookupByLibrary.simpleMessage("Reverse order"),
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
    "rules": MessageLookupByLibrary.simpleMessage("Rules"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAsPlaylist": MessageLookupByLibrary.simpleMessage("Save as playlist"),
    "saveAsPlaylistNote": MessageLookupByLibrary.simpleMessage(
      "Saves the current songs as a normal playlist on your server. It does not change when this smart playlist updates.",
    ),
    "saveLyricsState": MessageLookupByLibrary.simpleMessage(
      "Save lyrics state",
    ),
    "savedNameToServer": m129,
    "saving": MessageLookupByLibrary.simpleMessage("Saving…"),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "sdCard": MessageLookupByLibrary.simpleMessage("SD card"),
    "sdCardMissing": MessageLookupByLibrary.simpleMessage("SD card (missing)"),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "searchAgain": MessageLookupByLibrary.simpleMessage("Search again"),
    "searchFailed": MessageLookupByLibrary.simpleMessage("Search failed"),
    "searchFailedTryAgain": MessageLookupByLibrary.simpleMessage(
      "Search failed. Try again.",
    ),
    "searchHintArtistsAlbumsSongs": MessageLookupByLibrary.simpleMessage(
      "Artists, albums, songs",
    ),
    "searching": MessageLookupByLibrary.simpleMessage("Searching…"),
    "seasonalEffectsSetting": MessageLookupByLibrary.simpleMessage(
      "Holiday touches (snow, Santa hat, snowman, greetings)",
    ),
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "seeAllCount": m130,
    "seeLess": MessageLookupByLibrary.simpleMessage("See less"),
    "seeMore": MessageLookupByLibrary.simpleMessage("See more"),
    "selectAPlaylist": MessageLookupByLibrary.simpleMessage(
      "Select a playlist",
    ),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "selfSignedCertificate": m131,
    "sendAppLog": MessageLookupByLibrary.simpleMessage("Send the app log"),
    "sendFiles": MessageLookupByLibrary.simpleMessage("Send files…"),
    "sendMusic": MessageLookupByLibrary.simpleMessage("Send music…"),
    "separatePage": MessageLookupByLibrary.simpleMessage("Separate page"),
    "server": MessageLookupByLibrary.simpleMessage("Server"),
    "serverAddress": MessageLookupByLibrary.simpleMessage("Server address"),
    "serverAlreadyAdded": MessageLookupByLibrary.simpleMessage(
      "This server is already added.",
    ),
    "serverNamed": m132,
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
    "serviceRejectedSavedToken": m133,
    "serviceRejectedToken": m134,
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
    "shareDevicesDialogBody": m135,
    "shareList": MessageLookupByLibrary.simpleMessage("Share list"),
    "shareWhatJellyboxFound": MessageLookupByLibrary.simpleMessage(
      "Share what JellyBox found?",
    ),
    "sharedSecret": MessageLookupByLibrary.simpleMessage("Shared secret"),
    "show": MessageLookupByLibrary.simpleMessage("Show"),
    "showAlbumsAs": MessageLookupByLibrary.simpleMessage("Show albums as"),
    "showAllSongs": m136,
    "showAppLog": MessageLookupByLibrary.simpleMessage("Show the app log"),
    "showHiddenLiveCovers": m137,
    "showInLandscapeMode": MessageLookupByLibrary.simpleMessage(
      "Show in landscape mode",
    ),
    "showJellybox": MessageLookupByLibrary.simpleMessage("Show JellyBox"),
    "showJellyboxTitle": MessageLookupByLibrary.simpleMessage(
      "Show JellyBox title",
    ),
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
    "showTheCode": MessageLookupByLibrary.simpleMessage("Show the code"),
    "shown": MessageLookupByLibrary.simpleMessage("Shown"),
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
    "skin": MessageLookupByLibrary.simpleMessage("Skin"),
    "skip": MessageLookupByLibrary.simpleMessage("Skip"),
    "skipped": MessageLookupByLibrary.simpleMessage("Skipped"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTimerAt": MessageLookupByLibrary.simpleMessage("at"),
    "sleepTimerOn": MessageLookupByLibrary.simpleMessage("Sleep timer on"),
    "sleepTimerStopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "sleepTimerTracks": MessageLookupByLibrary.simpleMessage("tracks"),
    "slow": MessageLookupByLibrary.simpleMessage("Slow"),
    "smallerLyrics": MessageLookupByLibrary.simpleMessage("Smaller lyrics"),
    "smartAddGroup": MessageLookupByLibrary.simpleMessage("Group"),
    "smartAddRule": MessageLookupByLibrary.simpleMessage("Rule"),
    "smartAddRuleToPreview": MessageLookupByLibrary.simpleMessage(
      "Add a rule to see which songs match.",
    ),
    "smartAtLeastMatch": m138,
    "smartAtLeastMatchKept": m139,
    "smartAtMost": MessageLookupByLibrary.simpleMessage("At most"),
    "smartBetweenAnd": MessageLookupByLibrary.simpleMessage("and"),
    "smartFinishRulesToPreview": MessageLookupByLibrary.simpleMessage(
      "Finish the highlighted rules to see a preview.",
    ),
    "smartLimit": MessageLookupByLibrary.simpleMessage("Limit"),
    "smartMatch": m140,
    "smartMatchAll": MessageLookupByLibrary.simpleMessage("all"),
    "smartMatchAny": MessageLookupByLibrary.simpleMessage("any"),
    "smartMatchKept": m141,
    "smartMatchPrefix": MessageLookupByLibrary.simpleMessage("Match"),
    "smartMinutesUnit": MessageLookupByLibrary.simpleMessage("min"),
    "smartOfGroup": MessageLookupByLibrary.simpleMessage("of"),
    "smartOfTheseRules": MessageLookupByLibrary.simpleMessage("of these rules"),
    "smartOrder": MessageLookupByLibrary.simpleMessage("Order"),
    "smartPlaylist": MessageLookupByLibrary.simpleMessage("Smart playlist"),
    "smartPlaylistCycle": MessageLookupByLibrary.simpleMessage(
      "A playlist in these rules already uses this one.",
    ),
    "smartPlaylistUpdates": m142,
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
    "songWithArtist": m143,
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsCount": m144,
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "sortAToZ": MessageLookupByLibrary.simpleMessage("A to Z"),
    "sortBy": MessageLookupByLibrary.simpleMessage("Sort by"),
    "sortFirstToLast": MessageLookupByLibrary.simpleMessage("First to last"),
    "sortLastToFirst": MessageLookupByLibrary.simpleMessage("Last to first"),
    "sortZToA": MessageLookupByLibrary.simpleMessage("Z to A"),
    "sortedByField": m145,
    "soundsLike": MessageLookupByLibrary.simpleMessage("Sounds like"),
    "starsCount": m146,
    "startAlbumMix": MessageLookupByLibrary.simpleMessage("Start album mix"),
    "startArtistMix": MessageLookupByLibrary.simpleMessage("Start artist mix"),
    "startGenreMix": MessageLookupByLibrary.simpleMessage("Start genre mix"),
    "startGenreRadio": MessageLookupByLibrary.simpleMessage(
      "Start genre radio",
    ),
    "startSongMix": MessageLookupByLibrary.simpleMessage("Start song mix"),
    "starting": MessageLookupByLibrary.simpleMessage("Starting…"),
    "stopDownload": MessageLookupByLibrary.simpleMessage("Stop download"),
    "stopPlaying": MessageLookupByLibrary.simpleMessage("Stop playing"),
    "stopPreview": MessageLookupByLibrary.simpleMessage("Stop preview"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "storage": MessageLookupByLibrary.simpleMessage("Storage"),
    "storageFreeOfTotal": m147,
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
    "swipeOrTapAllForOtherResults": MessageLookupByLibrary.simpleMessage(
      "Swipe or tap \"all\" to see the other results.",
    ),
    "switchOn": MessageLookupByLibrary.simpleMessage("On"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Switch profile"),
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "switchUser": MessageLookupByLibrary.simpleMessage("Switch user"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "syncEverythingAgain": MessageLookupByLibrary.simpleMessage(
      "Sync everything again",
    ),
    "syncNow": MessageLookupByLibrary.simpleMessage("Sync now"),
    "synced": MessageLookupByLibrary.simpleMessage("Synced"),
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
    "thirtySecondPreview": MessageLookupByLibrary.simpleMessage(
      "30 second preview",
    ),
    "thisActionNeedsAConnection": MessageLookupByLibrary.simpleMessage(
      "This action needs a connection",
    ),
    "thisArtist": MessageLookupByLibrary.simpleMessage("this artist"),
    "thisDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "thisTv": MessageLookupByLibrary.simpleMessage("This TV"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "title": MessageLookupByLibrary.simpleMessage("Title"),
    "topResult": MessageLookupByLibrary.simpleMessage("Top result"),
    "topTracks": MessageLookupByLibrary.simpleMessage("Top tracks"),
    "trackArtists": MessageLookupByLibrary.simpleMessage("Track artists"),
    "trackInfo": MessageLookupByLibrary.simpleMessage("Track info"),
    "tracksCount": m148,
    "trust": MessageLookupByLibrary.simpleMessage("Trust"),
    "trustFromNowOn": m149,
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "tryFewerLetters": MessageLookupByLibrary.simpleMessage(
      "Try fewer letters, or check the spelling.",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelReady": MessageLookupByLibrary.simpleMessage(
      "Remote access is set up and the tunnel is ready.",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("Turn off"),
    "tv": MessageLookupByLibrary.simpleMessage("TV"),
    "tvDeviceNameNote": m150,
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
    "tvNowConnected": m151,
    "tvQuickConnectHint": MessageLookupByLibrary.simpleMessage(
      "Quick Connect lets you approve this TV from a phone or computer where you are already signed in, so you do not have to type a password with the remote.",
    ),
    "typeCodeOnYourPhone": MessageLookupByLibrary.simpleMessage(
      "Type a code on your phone",
    ),
    "typeToSearchLibrary": MessageLookupByLibrary.simpleMessage(
      "Type to search your library.",
    ),
    "unavailableTrack": MessageLookupByLibrary.simpleMessage(
      "Unavailable track",
    ),
    "unknownAlbum": MessageLookupByLibrary.simpleMessage("Unknown album"),
    "unlike": MessageLookupByLibrary.simpleMessage("Unlike"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unpair": MessageLookupByLibrary.simpleMessage("Unpair"),
    "unpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "unpinFromHome": MessageLookupByLibrary.simpleMessage("Unpin from home"),
    "unpinFromSidebar": MessageLookupByLibrary.simpleMessage(
      "Unpin from sidebar",
    ),
    "untrustedCertificate": MessageLookupByLibrary.simpleMessage(
      "Untrusted certificate",
    ),
    "unverifiableCertificate": m152,
    "upNext": MessageLookupByLibrary.simpleMessage("Up next"),
    "upTo": MessageLookupByLibrary.simpleMessage("Up to"),
    "updateAvailable": m153,
    "updatedJustNow": MessageLookupByLibrary.simpleMessage("just now"),
    "updatedWhen": m154,
    "updatedYesterday": MessageLookupByLibrary.simpleMessage("yesterday"),
    "uploadFailed": MessageLookupByLibrary.simpleMessage("Upload failed."),
    "uploadingProgress": m155,
    "useOriginalCover": MessageLookupByLibrary.simpleMessage("Use original"),
    "useOwnFanartKeys": MessageLookupByLibrary.simpleMessage(
      "Use your own fanart.tv keys",
    ),
    "useVideoCoversSetting": MessageLookupByLibrary.simpleMessage(
      "Use video covers when available",
    ),
    "userOnServer": m156,
    "userToken": MessageLookupByLibrary.simpleMessage("User token"),
    "usingLinkWithPersonalKey": MessageLookupByLibrary.simpleMessage(
      "Using Jellybox Link with your personal key",
    ),
    "usingOwnProjectKey": MessageLookupByLibrary.simpleMessage(
      "Using your own project key",
    ),
    "versionBuildLabel": m157,
    "versionLabel": m158,
    "viewOn": MessageLookupByLibrary.simpleMessage("View on"),
    "viewOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "View on MusicBrainz",
    ),
    "viewOnSource": m159,
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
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
    "working": MessageLookupByLibrary.simpleMessage("Working…"),
    "year": MessageLookupByLibrary.simpleMessage("Year"),
    "yes": MessageLookupByLibrary.simpleMessage("Yes"),
    "youAreOffline": MessageLookupByLibrary.simpleMessage("You\'re offline."),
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

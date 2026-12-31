// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `About`
  String get about {
    return Intl.message(
      'About',
      name: 'about',
      desc:
          'Title of the About section in Settings (app version, privacy, changelog); also the heading above an album\'s description on the album page. Keep short.',
      args: [],
    );
  }

  /// `Privacy, changelog, version`
  String get aboutSettingsSummary {
    return Intl.message(
      'Privacy, changelog, version',
      name: 'aboutSettingsSummary',
      desc:
          'Short summary line under the About entry in the Settings list, naming what that section contains.',
      args: [],
    );
  }

  /// `Accent colour`
  String get accentColour {
    return Intl.message(
      'Accent colour',
      name: 'accentColour',
      desc: 'Title of the accent colour picker.',
      args: [],
    );
  }

  /// `Accounts`
  String get accounts {
    return Intl.message(
      'Accounts',
      name: 'accounts',
      desc:
          'Group header in Settings > Servers above the list of saved server accounts. Keep short.',
      args: [],
    );
  }

  /// `Add`
  String get add {
    return Intl.message(
      'Add',
      name: 'add',
      desc: 'Generic button to add something. Keep short.',
      args: [],
    );
  }

  /// `Add another copy`
  String get addAnotherCopy {
    return Intl.message(
      'Add another copy',
      name: 'addAnotherCopy',
      desc:
          'Button: import the album as a second copy next to the existing one.',
      args: [],
    );
  }

  /// `Add DLNA device`
  String get addDlnaDevice {
    return Intl.message(
      'Add DLNA device',
      name: 'addDlnaDevice',
      desc: 'Title of the form for adding a DLNA/UPnP speaker by IP address.',
      args: [],
    );
  }

  /// `Add DLNA device by address`
  String get addDlnaDeviceByAddress {
    return Intl.message(
      'Add DLNA device by address',
      name: 'addDlnaDeviceByAddress',
      desc:
          'Cast picker row that opens a dialog to add a DLNA speaker by its network address.',
      args: [],
    );
  }

  /// `Enter the IP address of the device. If it is not found, enter the full URL of its description file instead.`
  String get addDlnaDeviceNote {
    return Intl.message(
      'Enter the IP address of the device. If it is not found, enter the full URL of its description file instead.',
      name: 'addDlnaDeviceNote',
      desc: 'Explanation text in the Add DLNA device form.',
      args: [],
    );
  }

  /// `Add files`
  String get addFiles {
    return Intl.message(
      'Add files',
      name: 'addFiles',
      desc: 'Button that opens a file picker to choose music files to upload.',
      args: [],
    );
  }

  /// `Add folder`
  String get addFolder {
    return Intl.message(
      'Add folder',
      name: 'addFolder',
      desc:
          'Button that opens a folder picker to choose a music folder to upload.',
      args: [],
    );
  }

  /// `Add group`
  String get addGroup {
    return Intl.message(
      'Add group',
      name: 'addGroup',
      desc: 'Link that adds a group of rules in the smart playlist editor.',
      args: [],
    );
  }

  /// `Add new`
  String get addNew {
    return Intl.message(
      'Add new',
      name: 'addNew',
      desc:
          'Tile in the add-profile dialog to add a server not in the list (keep short).',
      args: [],
    );
  }

  /// `Add profile`
  String get addProfile {
    return Intl.message(
      'Add profile',
      name: 'addProfile',
      desc:
          'Button/tile that adds a new user profile (TV profile picker and settings). Keep short.',
      args: [],
    );
  }

  /// `Add a profile from`
  String get addProfileFrom {
    return Intl.message(
      'Add a profile from',
      name: 'addProfileFrom',
      desc:
          'Heading of the add-profile dialog above the list of servers to pick from.',
      args: [],
    );
  }

  /// `Add remote address`
  String get addRemoteAddress {
    return Intl.message(
      'Add remote address',
      name: 'addRemoteAddress',
      desc:
          'Button in Settings > Servers > Addresses (and in the offline notice) that adds a second server address used when away from home.',
      args: [],
    );
  }

  /// `Add rule`
  String get addRule {
    return Intl.message(
      'Add rule',
      name: 'addRule',
      desc: 'Link that adds a rule in the smart playlist editor.',
      args: [],
    );
  }

  /// `Add server`
  String get addServer {
    return Intl.message(
      'Add server',
      name: 'addServer',
      desc:
          'Button in the server account list and entry in the library selector dropdown that starts adding a new music server. Keep short.',
      args: [],
    );
  }

  /// `Add to favourites`
  String get addToFavourites {
    return Intl.message(
      'Add to favourites',
      name: 'addToFavourites',
      desc:
          'Item context menu action that marks the album, song, artist or playlist as a favourite (liked) on the server. Keep short.',
      args: [],
    );
  }

  /// `Add to Lidarr`
  String get addToLidarr {
    return Intl.message(
      'Add to Lidarr',
      name: 'addToLidarr',
      desc:
          'Button and context menu item that sends an album or artist to the user\'s Lidarr server. Lidarr is a product name.',
      args: [],
    );
  }

  /// `Add to playlist`
  String get addToPlaylist {
    return Intl.message(
      'Add to playlist',
      name: 'addToPlaylist',
      desc:
          'Item context menu action, and title of the sheet that lists playlists to add the item to. Keep short.',
      args: [],
    );
  }

  /// `Add to queue`
  String get addToQueue {
    return Intl.message(
      'Add to queue',
      name: 'addToQueue',
      desc:
          'Item context menu action that appends the item\'s songs to the end of the playback queue. Keep short.',
      args: [],
    );
  }

  /// `Added`
  String get added {
    return Intl.message(
      'Added',
      name: 'added',
      desc:
          'Short status label: the item has been added (downloaded by Lidarr).',
      args: [],
    );
  }

  /// `Added {names}. Pick it from the cast menu.`
  String addedRenderersSnack(String names) {
    return Intl.message(
      'Added $names. Pick it from the cast menu.',
      name: 'addedRenderersSnack',
      desc:
          'Snackbar after adding a DLNA device by address. {names} is a comma-separated list of device names.',
      args: [names],
    );
  }

  /// `{count, plural, one{Added 1 song to playlist} other{Added {count} songs to playlist}}`
  String addedSongsToPlaylist(int count) {
    return Intl.plural(
      count,
      one: 'Added 1 song to playlist',
      other: 'Added $count songs to playlist',
      name: 'addedSongsToPlaylist',
      desc:
          'Snackbar after adding the songs of an album or playlist to a playlist. {count} is the number of songs added.',
      args: [count],
    );
  }

  /// `Added "{name}" to Lidarr`
  String addedToLidarr(String name) {
    return Intl.message(
      'Added "$name" to Lidarr',
      name: 'addedToLidarr',
      desc:
          'Snackbar after sending an album or artist to Lidarr. {name} is the album or artist name. Lidarr is a product name.',
      args: [name],
    );
  }

  /// `Added to queue`
  String get addedToQueue {
    return Intl.message(
      'Added to queue',
      name: 'addedToQueue',
      desc:
          'Short confirmation snackbar after songs were appended to the end of the playback queue.',
      args: [],
    );
  }

  /// `Added to your library`
  String get addedToYourLibrary {
    return Intl.message(
      'Added to your library',
      name: 'addedToYourLibrary',
      desc:
          'Status of an imported album that was copied into the server library.',
      args: [],
    );
  }

  /// `Adding…`
  String get adding {
    return Intl.message(
      'Adding…',
      name: 'adding',
      desc: 'Button label or status while an item is being added.',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message(
      'Address',
      name: 'address',
      desc: 'Label of a text field for a network address (IP or URL).',
      args: [],
    );
  }

  /// `That address did not answer.`
  String get addressDidNotAnswer {
    return Intl.message(
      'That address did not answer.',
      name: 'addressDidNotAnswer',
      desc:
          'Error shown in Settings > Servers > Addresses when the entered server address could not be reached.',
      args: [],
    );
  }

  /// `That address answers as a different server.`
  String get addressDifferentServer {
    return Intl.message(
      'That address answers as a different server.',
      name: 'addressDifferentServer',
      desc:
          'Error shown in Settings > Servers > Addresses when the entered address reaches a server, but not the same server as this account.',
      args: [],
    );
  }

  /// `{address} is not a {service} server`
  String addressIsNotServiceServer(String address, String service) {
    return Intl.message(
      '$address is not a $service server',
      name: 'addressIsNotServiceServer',
      desc:
          'Error when the entered address answers but is not the expected scrobbling server. {address} is the address, {service} the service name.',
      args: [address, service],
    );
  }

  /// `Addresses`
  String get addresses {
    return Intl.message(
      'Addresses',
      name: 'addresses',
      desc:
          'Group header in Settings > Servers above the home and remote server addresses. Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{after 1 song} other{after {count} songs}}`
  String afterSongsCount(int count) {
    return Intl.plural(
      count,
      one: 'after 1 song',
      other: 'after $count songs',
      name: 'afterSongsCount',
      desc: 'Sleep timer option. {count} is the number of songs.',
      args: [count],
    );
  }

  /// `after this song`
  String get afterThisSong {
    return Intl.message(
      'after this song',
      name: 'afterThisSong',
      desc: 'Sleep timer option: stop when the current song ends.',
      args: [],
    );
  }

  /// `AirPlay & Bluetooth`
  String get airplayAndBluetooth {
    return Intl.message(
      'AirPlay & Bluetooth',
      name: 'airplayAndBluetooth',
      desc:
          'Entry in the Play on (output device) picker for the system audio output: AirPlay on Apple devices or Bluetooth speakers/headphones. The current route name may be shown below it. AirPlay and Bluetooth are product names; do not translate them.',
      args: [],
    );
  }

  /// `Album`
  String get album {
    return Intl.message(
      'Album',
      name: 'album',
      desc:
          'The word "Album" as a sort option (sort songs by album) and as the subtitle marking album results in Android Auto search. Noun. Keep short.',
      args: [],
    );
  }

  /// `This album is already in your library.`
  String get albumAlreadyInLibrary {
    return Intl.message(
      'This album is already in your library.',
      name: 'albumAlreadyInLibrary',
      desc:
          'Warning on an imported album that duplicates one already on the server.',
      args: [],
    );
  }

  /// `Tint album pages with cover art colours`
  String get albumArtTintSetting {
    return Intl.message(
      'Tint album pages with cover art colours',
      name: 'albumArtTintSetting',
      desc:
          'Checkbox label in Settings > Interface: colour the album page background using colours taken from the cover art.',
      args: [],
    );
  }

  /// `Album Artist`
  String get albumArtist {
    return Intl.message(
      'Album Artist',
      name: 'albumArtist',
      desc:
          '"Album Artist" (the artist credited for the whole album, as opposed to each track\'s artist) used as a sort option, e.g. in the CarPlay sort menu. Keep short.',
      args: [],
    );
  }

  /// `Album artist`
  String get albumArtistField {
    return Intl.message(
      'Album artist',
      name: 'albumArtistField',
      desc: 'Field name in the smart playlist rule editor and sort menu.',
      args: [],
    );
  }

  /// `Album Artists`
  String get albumArtists {
    return Intl.message(
      'Album Artists',
      name: 'albumArtists',
      desc:
          'Artist filter label on the browse page: show only album artists rather than every track artist. Keep short.',
      args: [],
    );
  }

  /// `Album rating`
  String get albumRating {
    return Intl.message(
      'Album rating',
      name: 'albumRating',
      desc: 'Field name in the smart playlist rule editor and sort menu.',
      args: [],
    );
  }

  /// `Albums`
  String get albums {
    return Intl.message(
      'Albums',
      name: 'albums',
      desc:
          '"Albums": browse tab, CarPlay/Android Auto tab or folder title, search category, and a section heading for regular albums on the artist page. Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{{count} album} other{{count} albums}}`
  String albumsCount(int count) {
    return Intl.plural(
      count,
      one: '$count album',
      other: '$count albums',
      name: 'albumsCount',
      desc:
          'Count of albums, e.g. in the downloads overview and under an artist name on TV. {count} is the number of albums; use the plural forms of your language.',
      args: [count],
    );
  }

  /// `{count, plural, one{1 album in your library} other{{count} albums in your library}}`
  String albumsInYourLibrary(int count) {
    return Intl.plural(
      count,
      one: '1 album in your library',
      other: '$count albums in your library',
      name: 'albumsInYourLibrary',
      desc: 'Line on an artist page. {count} is the number of albums.',
      args: [count],
    );
  }

  /// `All albums will be monitored`
  String get allAlbumsWillBeMonitored {
    return Intl.message(
      'All albums will be monitored',
      name: 'allAlbumsWillBeMonitored',
      desc: 'Part of the Lidarr add summary line.',
      args: [],
    );
  }

  /// `All done`
  String get allDone {
    return Intl.message(
      'All done',
      name: 'allDone',
      desc: 'Status on the downloads page when nothing is downloading.',
      args: [],
    );
  }

  /// `All`
  String get allFilter {
    return Intl.message(
      'All',
      name: 'allFilter',
      desc:
          'Tab that shows every kind of item, next to tabs such as Albums and Songs. Keep short.',
      args: [],
    );
  }

  /// `All libraries`
  String get allLibraries {
    return Intl.message(
      'All libraries',
      name: 'allLibraries',
      desc:
          'Library picker choice that browses every music library on the server at once.',
      args: [],
    );
  }

  /// `Show "All libraries" in library selector`
  String get allLibrariesChoiceSetting {
    return Intl.message(
      'Show "All libraries" in library selector',
      name: 'allLibrariesChoiceSetting',
      desc:
          'Checkbox label in Settings > Servers: add an "All libraries" entry to the library selector so music from every library on the server can be browsed together.',
      args: [],
    );
  }

  /// `All music`
  String get allMusic {
    return Intl.message(
      'All music',
      name: 'allMusic',
      desc:
          'Name of the single library shown for Navidrome/Subsonic servers that report no music folders.',
      args: [],
    );
  }

  /// `All songs`
  String get allSongs {
    return Intl.message(
      'All songs',
      name: 'allSongs',
      desc:
          'Name of the play queue when the user shuffles all songs in the library.',
      args: [],
    );
  }

  /// `Already in Lidarr`
  String get alreadyInLidarr {
    return Intl.message(
      'Already in Lidarr',
      name: 'alreadyInLidarr',
      desc:
          'Button label on an artist page: the artist already exists in the user\'s Lidarr server.',
      args: [],
    );
  }

  /// `already in Lidarr`
  String get alreadyInLidarrLower {
    return Intl.message(
      'already in Lidarr',
      name: 'alreadyInLidarrLower',
      desc:
          'Lower-case fragment in a \' · \'-separated details line under a Lidarr search result (e.g. \'Artist · Album · 2020 · already in Lidarr\').',
      args: [],
    );
  }

  /// `Already in this playlist`
  String get alreadyInThisPlaylist {
    return Intl.message(
      'Already in this playlist',
      name: 'alreadyInThisPlaylist',
      desc:
          'Accessibility status of a playlist row in the add to playlist dialog.',
      args: [],
    );
  }

  /// `Always`
  String get always {
    return Intl.message(
      'Always',
      name: 'always',
      desc:
          'Option in Settings > Player > keep screen on: keep the screen awake always (other options: never, while charging). Keep short.',
      args: [],
    );
  }

  /// `Always show controls`
  String get alwaysShowControls {
    return Intl.message(
      'Always show controls',
      name: 'alwaysShowControls',
      desc:
          'Checkbox label in the Studio Mode (full-screen player) settings: keep playback controls visible instead of hiding them when idle.',
      args: [],
    );
  }

  /// `Animation speed`
  String get animationSpeed {
    return Intl.message(
      'Animation speed',
      name: 'animationSpeed',
      desc:
          'Dropdown label in Settings > Player for the speed of the animated background in Studio Mode and Landscape Mode. Keep short.',
      args: [],
    );
  }

  /// `Another server`
  String get anotherServer {
    return Intl.message(
      'Another server',
      name: 'anotherServer',
      desc:
          'Option in the add-profile dialog (TV) to sign in to a server not in the list.',
      args: [],
    );
  }

  /// `API key`
  String get apiKey {
    return Intl.message(
      'API key',
      name: 'apiKey',
      desc:
          'Field label in the scrobbling connect form (Rocksky) for the API key the user pastes. Keep short.',
      args: [],
    );
  }

  /// `This server does not support API keys. Sign in with your password.`
  String get apiKeyUnsupported {
    return Intl.message(
      'This server does not support API keys. Sign in with your password.',
      name: 'apiKeyUnsupported',
      desc:
          'Login error: the server does not accept sign-in with an API key, so the user must use a password instead.',
      args: [],
    );
  }

  /// `API URL`
  String get apiUrl {
    return Intl.message(
      'API URL',
      name: 'apiUrl',
      desc:
          'Field label in the ListenBrainz/Rocksky connect form for the server API address (URL). Keep short.',
      args: [],
    );
  }

  /// `{name} API`
  String apiWithName(String name) {
    return Intl.message(
      '$name API',
      name: 'apiWithName',
      desc:
          'Label in the server API selector at login, naming a server API type. {name} is a server product name such as Jellyfin, Emby or Subsonic.',
      args: [name],
    );
  }

  /// `App`
  String get app {
    return Intl.message(
      'App',
      name: 'app',
      desc:
          'Group header in Settings > About above the app-related buttons (changelog, etc.). Keep short.',
      args: [],
    );
  }

  /// `App font`
  String get appFont {
    return Intl.message(
      'App font',
      name: 'appFont',
      desc:
          'Dropdown label in Settings > Interface for choosing the font used throughout the app. Keep short.',
      args: [],
    );
  }

  /// `A record of playback, connections and errors from the last days. Attach it when reporting a problem. It contains your server addresses and song titles.`
  String get appLogSubtitle {
    return Intl.message(
      'A record of playback, connections and errors from the last days. Attach it when reporting a problem. It contains your server addresses and song titles.',
      name: 'appLogSubtitle',
      desc:
          'Explanation under the Send/Show app log entry in Settings > Support: what the log contains and that it includes server addresses and song titles.',
      args: [],
    );
  }

  /// `App version: {version}`
  String appVersionLabel(String version) {
    return Intl.message(
      'App version: $version',
      name: 'appVersionLabel',
      desc:
          'Line added to the body of a support email. {version} is the app version number, e.g. 2.13.0.',
      args: [version],
    );
  }

  /// `Appears On`
  String get appearsOn {
    return Intl.message(
      'Appears On',
      name: 'appearsOn',
      desc:
          'Section heading on the artist page for albums by other artists on which this artist appears (compilations, features). Keep short.',
      args: [],
    );
  }

  /// `Approve on companion`
  String get approveOnCompanion {
    return Intl.message(
      'Approve on companion',
      name: 'approveOnCompanion',
      desc:
          'Button that opens the companion plugin\'s web page to approve the pairing.',
      args: [],
    );
  }

  /// `Artist`
  String get artist {
    return Intl.message(
      'Artist',
      name: 'artist',
      desc:
          'The word "Artist" as a sort option (sort songs by artist) and as the subtitle marking artist results in Android Auto search. Noun. Keep short.',
      args: [],
    );
  }

  /// `Artist shown on albums`
  String get artistOnAlbums {
    return Intl.message(
      'Artist shown on albums',
      name: 'artistOnAlbums',
      desc:
          'Dropdown label in Settings > Player: which artist name appears under album titles. Options are trackArtists and albumArtistField. Keep short.',
      args: [],
    );
  }

  /// `Artist page`
  String get artistPage {
    return Intl.message(
      'Artist page',
      name: 'artistPage',
      desc:
          'Group header in Settings > Interface above options for the artist page. Keep short.',
      args: [],
    );
  }

  /// `Hide popular songs and newest release`
  String get artistPopularHiddenSetting {
    return Intl.message(
      'Hide popular songs and newest release',
      name: 'artistPopularHiddenSetting',
      desc:
          'Checkbox label in Settings > Interface > Artist page: hide the popular songs and newest release sections at the top of the artist page.',
      args: [],
    );
  }

  /// `Artist rating`
  String get artistRating {
    return Intl.message(
      'Artist rating',
      name: 'artistRating',
      desc: 'Field name in the smart playlist rule editor and sort menu.',
      args: [],
    );
  }

  /// `Artists`
  String get artists {
    return Intl.message(
      'Artists',
      name: 'artists',
      desc:
          '"Artists": browse tab, CarPlay/Android Auto tab or folder title, search category, and artist filter option. Keep short.',
      args: [],
    );
  }

  /// `Artists tab`
  String get artistsTab {
    return Intl.message(
      'Artists tab',
      name: 'artistsTab',
      desc:
          'TV setting in the Browse group: whether the Artists tab lists artists or album artists. Options are artists and albumArtists. Keep short.',
      args: [],
    );
  }

  /// `Artists you don't track`
  String get artistsYouDontTrack {
    return Intl.message(
      'Artists you don\'t track',
      name: 'artistsYouDontTrack',
      desc:
          'Heading in search results for artists found in an online catalogue that are not in the user\'s library.',
      args: [],
    );
  }

  /// `Match button colours to the current track`
  String get artworkAccentSetting {
    return Intl.message(
      'Match button colours to the current track',
      name: 'artworkAccentSetting',
      desc:
          'Checkbox label in Settings > Interface: tint buttons with a colour taken from the current track\'s cover art.',
      args: [],
    );
  }

  /// `Ask Lidarr to search for {title} again?`
  String askLidarrSearchAgain(String title) {
    return Intl.message(
      'Ask Lidarr to search for $title again?',
      name: 'askLidarrSearchAgain',
      desc:
          'Confirmation dialog title. {title} is an album or artist name; it is shown in bold inside quotes.',
      args: [title],
    );
  }

  /// `Asleep`
  String get asleep {
    return Intl.message(
      'Asleep',
      name: 'asleep',
      desc:
          'Subtitle of one of the user\'s other devices in the Play on picker (continuity): the device is offline/sleeping. Keep short.',
      args: [],
    );
  }

  /// `Aurora`
  String get aurora {
    return Intl.message(
      'Aurora',
      name: 'aurora',
      desc:
          'Name of one animated background style for Studio Mode (full-screen player), in a dropdown. A style name; translate the word aurora (northern lights) or keep it. Keep short.',
      args: [],
    );
  }

  /// `Auto`
  String get auto {
    return Intl.message(
      'Auto',
      name: 'auto',
      desc:
          'Option of the TV mode setting in Settings > Interface: decide automatically whether to use the TV layout. Keep short.',
      args: [],
    );
  }

  /// `Auto discovering...`
  String get autoDiscovering {
    return Intl.message(
      'Auto discovering...',
      name: 'autoDiscovering',
      desc:
          'Placeholder text in the server address field at login while the app searches the local network for servers.',
      args: [],
    );
  }

  /// `Automatic`
  String get automatic {
    return Intl.message(
      'Automatic',
      name: 'automatic',
      desc:
          'Option in the Conversion format dropdown: the app picks the format the server converts songs to.',
      args: [],
    );
  }

  /// `Available to connect`
  String get availableToConnect {
    return Intl.message(
      'Available to connect',
      name: 'availableToConnect',
      desc:
          'Status under an address field: the companion plugin answered at that address.',
      args: [],
    );
  }

  /// `Back`
  String get back {
    return Intl.message(
      'Back',
      name: 'back',
      desc: 'Button that returns to the previous screen (TV). Keep short.',
      args: [],
    );
  }

  /// `Background`
  String get background {
    return Intl.message(
      'Background',
      name: 'background',
      desc:
          'Dropdown label in the Studio Mode settings for the style of animated background behind the full-screen player. Keep short.',
      args: [],
    );
  }

  /// `Based on {name}`
  String basedOn(String name) {
    return Intl.message(
      'Based on $name',
      name: 'basedOn',
      desc:
          'Subtitle on a mix page showing what the mix was started from. {name} is the song, album or artist name.',
      args: [name],
    );
  }

  /// `BETA`
  String get betaBadge {
    return Intl.message(
      'BETA',
      name: 'betaBadge',
      desc:
          'Tiny badge next to the output device button marking the feature as beta. Keep very short, upper case if the language has it.',
      args: [],
    );
  }

  /// `Broadcasts`
  String get broadcasts {
    return Intl.message(
      'Broadcasts',
      name: 'broadcasts',
      desc:
          'Section heading on the artist page for releases of type "broadcast" (radio/TV recordings), alongside Albums, EPs and Singles. Keep short.',
      args: [],
    );
  }

  /// `Browse`
  String get browse {
    return Intl.message(
      'Browse',
      name: 'browse',
      desc:
          'Name of the Browse page (library tabs: albums, artists, songs...) in the main navigation and the CarPlay tab bar. Keep short.',
      args: [],
    );
  }

  /// `Browse genres`
  String get browseGenres {
    return Intl.message(
      'Browse genres',
      name: 'browseGenres',
      desc: 'Heading above the genre tiles on the search page.',
      args: [],
    );
  }

  /// `Browse tabs`
  String get browseTabs {
    return Intl.message(
      'Browse tabs',
      name: 'browseTabs',
      desc:
          'Group header in Settings > Interface above checkboxes that choose which tabs appear on the Browse page. Keep short.',
      args: [],
    );
  }

  /// `Cache`
  String get cache {
    return Intl.message(
      'Cache',
      name: 'cache',
      desc:
          'Group header in Settings > Connection above the playback cache settings (songs stored ahead of time for smooth playback). Keep short.',
      args: [],
    );
  }

  /// `Cache ahead`
  String get cacheAhead {
    return Intl.message(
      'Cache ahead',
      name: 'cacheAhead',
      desc:
          'Dropdown label in Settings > Connection > Cache: how many upcoming songs in the queue to download in advance. Keep short.',
      args: [],
    );
  }

  /// `Cache emptied`
  String get cacheEmptied {
    return Intl.message(
      'Cache emptied',
      name: 'cacheEmptied',
      desc:
          'Snackbar after the user clears the playback cache in Settings > Connection.',
      args: [],
    );
  }

  /// `Cache limit`
  String get cacheLimit {
    return Intl.message(
      'Cache limit',
      name: 'cacheLimit',
      desc:
          'Dropdown label in Settings > Connection > Cache: maximum disk space the playback cache may use. Keep short.',
      args: [],
    );
  }

  /// `Cached track`
  String get cachedTrack {
    return Intl.message(
      'Cached track',
      name: 'cachedTrack',
      desc:
          'Tooltip on the small icon in a song row showing the song is stored in the playback cache (playable without streaming). Keep short.',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message(
      'Cancel',
      name: 'cancel',
      desc:
          '"Cancel" button in dialogs, forms and the CarPlay sort menu. Verb. Keep short.',
      args: [],
    );
  }

  /// `Cancel all`
  String get cancelAll {
    return Intl.message(
      'Cancel all',
      name: 'cancelAll',
      desc: 'Link that cancels every running download.',
      args: [],
    );
  }

  /// `Cancel pairing`
  String get cancelPairing {
    return Intl.message(
      'Cancel pairing',
      name: 'cancelPairing',
      desc: 'Link that cancels a pending companion pairing.',
      args: [],
    );
  }

  /// `Cancelled`
  String get cancelled {
    return Intl.message(
      'Cancelled',
      name: 'cancelled',
      desc: 'Status of an upload that the user cancelled.',
      args: [],
    );
  }

  /// `Continue the other device's queue here when the car connects`
  String get carTakesQueueSetting {
    return Intl.message(
      'Continue the other device\'s queue here when the car connects',
      name: 'carTakesQueueSetting',
      desc:
          'Checkbox label in Settings > Connection (continuity): when this phone connects to a car, take over the queue that was playing on another of the user\'s devices.',
      args: [],
    );
  }

  /// `Cards`
  String get cards {
    return Intl.message(
      'Cards',
      name: 'cards',
      desc:
          'Browse layout option: show items as a grid of cover cards (the other option is a list). Keep short.',
      args: [],
    );
  }

  /// `Unable to cast to {deviceName} — switched back to this device.`
  String castFailed(String deviceName) {
    return Intl.message(
      'Unable to cast to $deviceName — switched back to this device.',
      name: 'castFailed',
      desc:
          'Error snackbar when casting fails. {deviceName} is the speaker or TV name; playback returned to this phone/computer.',
      args: [deviceName],
    );
  }

  /// `An error report was submitted and Alex will look into whether this device can be supported.`
  String get castFailureReported {
    return Intl.message(
      'An error report was submitted and Alex will look into whether this device can be supported.',
      name: 'castFailureReported',
      desc:
          'Sentence appended to the cast failure message when an error report was sent automatically. "Alex" is the developer\'s name; keep it.',
      args: [],
    );
  }

  /// `{deviceName} is now playing something else — switched back to this device.`
  String castTakenOver(String deviceName) {
    return Intl.message(
      '$deviceName is now playing something else — switched back to this device.',
      name: 'castTakenOver',
      desc:
          'Message when another app or user started playing on the speaker we were casting to. {deviceName} is the speaker or TV name; playback returned to this device.',
      args: [deviceName],
    );
  }

  /// `{deviceName} did not take the whole queue, so this device sends it one song at a time. Playback may stop when the phone locks.`
  String castTrackByTrack(String deviceName) {
    return Intl.message(
      '$deviceName did not take the whole queue, so this device sends it one song at a time. Playback may stop when the phone locks.',
      name: 'castTrackByTrack',
      desc:
          'Notice when a speaker would not accept the whole queue, so the app feeds it songs one at a time. {deviceName} is the speaker name.',
      args: [deviceName],
    );
  }

  /// `Casting`
  String get casting {
    return Intl.message(
      'Casting',
      name: 'casting',
      desc:
          'Group header in Settings > General above options for casting (sending playback to Chromecast, DLNA/UPnP, Sonos speakers). "Casting" means streaming to another device. Keep short.',
      args: [],
    );
  }

  /// `Cellular`
  String get cellular {
    return Intl.message(
      'Cellular',
      name: 'cellular',
      desc:
          'Unused. Label for mobile data (cellular network), e.g. the streaming quality used on mobile data. Keep short.',
      args: [],
    );
  }

  /// `The server's security certificate is not trusted.`
  String get certificateNotTrusted {
    return Intl.message(
      'The server\'s security certificate is not trusted.',
      name: 'certificateNotTrusted',
      desc:
          'Login/connection error: the server\'s HTTPS security certificate is not trusted (self-signed or invalid).',
      args: [],
    );
  }

  /// `Change`
  String get change {
    return Intl.message(
      'Change',
      name: 'change',
      desc: 'Button that edits an existing setting. Keep short.',
      args: [],
    );
  }

  /// `Change home address`
  String get changeHomeAddress {
    return Intl.message(
      'Change home address',
      name: 'changeHomeAddress',
      desc:
          'Tooltip on the edit button next to the home (local network) server address in Settings > Servers > Addresses.',
      args: [],
    );
  }

  /// `Change remote address`
  String get changeRemoteAddress {
    return Intl.message(
      'Change remote address',
      name: 'changeRemoteAddress',
      desc:
          'Tooltip on the edit button next to the remote server address in Settings > Servers > Addresses, and button in the offline notice.',
      args: [],
    );
  }

  /// `Change server`
  String get changeServer {
    return Intl.message(
      'Change server',
      name: 'changeServer',
      desc:
          'Login page button that goes back to the server address step. Short button label.',
      args: [],
    );
  }

  /// `Changelog`
  String get changelog {
    return Intl.message(
      'Changelog',
      name: 'changelog',
      desc:
          'Button in Settings > About that opens the list of changes in each app version. Keep short.',
      args: [],
    );
  }

  /// `Check your connection and try again.`
  String get checkConnectionAndTryAgain {
    return Intl.message(
      'Check your connection and try again.',
      name: 'checkConnectionAndTryAgain',
      desc: 'Body shown when a search request failed.',
      args: [],
    );
  }

  /// `{count, plural, one{Checked 1 song…} other{Checked {count} songs…}}`
  String checkedSongs(int count) {
    return Intl.plural(
      count,
      one: 'Checked 1 song…',
      other: 'Checked $count songs…',
      name: 'checkedSongs',
      desc:
          'Progress text in the smart playlist editor preview. {count} is how many songs were scanned so far.',
      args: [count],
    );
  }

  /// `Checking…`
  String get checking {
    return Intl.message(
      'Checking…',
      name: 'checking',
      desc: 'Progress text while checking whether an entered address answers.',
      args: [],
    );
  }

  /// `Checking downloaded playlists for changes.`
  String get checkingDownloadedPlaylists {
    return Intl.message(
      'Checking downloaded playlists for changes.',
      name: 'checkingDownloadedPlaylists',
      desc: 'Notice after starting a manual download sync.',
      args: [],
    );
  }

  /// `Checking your library…`
  String get checkingYourLibrary {
    return Intl.message(
      'Checking your library…',
      name: 'checkingYourLibrary',
      desc:
          'Progress text in the smart playlist editor preview while the library is scanned.',
      args: [],
    );
  }

  /// `Choose`
  String get choose {
    return Intl.message(
      'Choose',
      name: 'choose',
      desc:
          'Chip with a plus icon in a smart playlist rule that opens a picker of artists, genres or playlists (keep short).',
      args: [],
    );
  }

  /// `Choose a library`
  String get chooseALibrary {
    return Intl.message(
      'Choose a library',
      name: 'chooseALibrary',
      desc:
          'Title of the TV screen where the user picks which music library to browse.',
      args: [],
    );
  }

  /// `Choose "all" to see the other results.`
  String get chooseAllForOtherResults {
    return Intl.message(
      'Choose "all" to see the other results.',
      name: 'chooseAllForOtherResults',
      desc: 'Hint on desktop when the chosen search filter has no results.',
      args: [],
    );
  }

  /// `Choose a root folder for Lidarr in Settings first.`
  String get chooseLidarrRootFolderFirst {
    return Intl.message(
      'Choose a root folder for Lidarr in Settings first.',
      name: 'chooseLidarrRootFolderFirst',
      desc:
          'Shown when no Lidarr root folder (storage location) is chosen in the app settings.',
      args: [],
    );
  }

  /// `Choose which artists to browse`
  String get chooseWhichArtistsToBrowse {
    return Intl.message(
      'Choose which artists to browse',
      name: 'chooseWhichArtistsToBrowse',
      desc:
          'Tooltip on the dropdown arrow of the Artists chip on the Browse page; lets the user choose album artists or all artists.',
      args: [],
    );
  }

  /// `Hi, it's Alex, the developer of JellyBox. I hope tonight is calm, warm and full of good music. Thank you for having JellyBox with you.`
  String get christmasEveGreeting {
    return Intl.message(
      'Hi, it\'s Alex, the developer of JellyBox. I hope tonight is calm, warm and full of good music. Thank you for having JellyBox with you.',
      name: 'christmasEveGreeting',
      desc:
          'Message of the Christmas Eve greeting card on the home page, written personally by the app\'s developer Alex.',
      args: [],
    );
  }

  /// `Classic look`
  String get classicLook {
    return Intl.message(
      'Classic look',
      name: 'classicLook',
      desc: 'Menu entry that switches back to the default skin.',
      args: [],
    );
  }

  /// `Clear`
  String get clear {
    return Intl.message(
      'Clear',
      name: 'clear',
      desc: 'Link that clears a list, such as recent searches. Keep short.',
      args: [],
    );
  }

  /// `Clear image cache`
  String get clearImageCache {
    return Intl.message(
      'Clear image cache',
      name: 'clearImageCache',
      desc:
          'Button in Settings > Connection that deletes stored cover art images.',
      args: [],
    );
  }

  /// `Clear the image cache?`
  String get clearImageCacheQuestion {
    return Intl.message(
      'Clear the image cache?',
      name: 'clearImageCacheQuestion',
      desc: 'Title of the confirmation dialog for clearing the image cache.',
      args: [],
    );
  }

  /// `Artwork will be downloaded again from your server as you browse.`
  String get clearImageCacheWarning {
    return Intl.message(
      'Artwork will be downloaded again from your server as you browse.',
      name: 'clearImageCacheWarning',
      desc:
          'Body of the confirmation dialog for clearing the image cache: cover art will be downloaded again as you browse.',
      args: [],
    );
  }

  /// `Clear queue`
  String get clearQueue {
    return Intl.message(
      'Clear queue',
      name: 'clearQueue',
      desc:
          'Tooltip on the button in the queue sidebar that removes all songs from the play queue. Keep short.',
      args: [],
    );
  }

  /// `Clear search`
  String get clearSearch {
    return Intl.message(
      'Clear search',
      name: 'clearSearch',
      desc: 'Accessibility label of the button that empties the search field.',
      args: [],
    );
  }

  /// `Close`
  String get close {
    return Intl.message(
      'Close',
      name: 'close',
      desc:
          '"Close": tooltip on close buttons, and on desktop an option for what the window close button does (quit the app vs hide to tray). Verb. Keep short.',
      args: [],
    );
  }

  /// `Close filter`
  String get closeFilter {
    return Intl.message(
      'Close filter',
      name: 'closeFilter',
      desc: 'Accessibility label of the button that closes the list filter.',
      args: [],
    );
  }

  /// `Close lyrics`
  String get closeLyrics {
    return Intl.message(
      'Close lyrics',
      name: 'closeLyrics',
      desc:
          'Tooltip on the button that closes the full-screen lyrics view. Keep short.',
      args: [],
    );
  }

  /// `Close menu`
  String get closeMenu {
    return Intl.message(
      'Close menu',
      name: 'closeMenu',
      desc: 'Accessibility label of the shaded area that closes an open menu.',
      args: [],
    );
  }

  /// `Close player`
  String get closePlayer {
    return Intl.message(
      'Close player',
      name: 'closePlayer',
      desc:
          'Tooltip of the button that collapses the full-screen player. Keep short.',
      args: [],
    );
  }

  /// `Hitting connect will either create new account or sign in to existing account.`
  String get cloudConnectNote {
    return Intl.message(
      'Hitting connect will either create new account or sign in to existing account.',
      name: 'cloudConnectNote',
      desc:
          'Note in the Jellybox Link sign-in form: pressing Connect creates an account if none exists, or signs in to the existing one.',
      args: [],
    );
  }

  /// `Sign in to play across your devices - start on one, carry on with another.`
  String get cloudSignInIntro {
    return Intl.message(
      'Sign in to play across your devices - start on one, carry on with another.',
      name: 'cloudSignInIntro',
      desc:
          'Intro text in the Jellybox Link sign-in form explaining that signing in lets you move playback between your devices. "Jellybox Link" is the name of the online service.',
      args: [],
    );
  }

  /// `Code`
  String get code {
    return Intl.message(
      'Code',
      name: 'code',
      desc: 'Label of the field where the user types the code shown on the TV.',
      args: [],
    );
  }

  /// `Code copied`
  String get codeCopied {
    return Intl.message(
      'Code copied',
      name: 'codeCopied',
      desc: 'Confirmation after the pairing code was copied.',
      args: [],
    );
  }

  /// `The code expired. Start again.`
  String get codeExpiredStartAgain {
    return Intl.message(
      'The code expired. Start again.',
      name: 'codeExpiredStartAgain',
      desc: 'Error when a pairing code expired before it was approved.',
      args: [],
    );
  }

  /// `The code works for 10 minutes.`
  String get codeWorksFor10Minutes {
    return Intl.message(
      'The code works for 10 minutes.',
      name: 'codeWorksFor10Minutes',
      desc: 'Note under the link code in the TV Jellybox Link dialog.',
      args: [],
    );
  }

  /// `Collapse sidebar`
  String get collapseSidebar {
    return Intl.message(
      'Collapse sidebar',
      name: 'collapseSidebar',
      desc:
          'Tooltip on the button that collapses the desktop navigation sidebar. Keep short.',
      args: [],
    );
  }

  /// `Colour theme`
  String get colorTheme {
    return Intl.message(
      'Colour theme',
      name: 'colorTheme',
      desc:
          'Label of the colour theme picker in Settings > Interface (app accent colour). Keep short.',
      args: [],
    );
  }

  /// `The companion answered with an error ({status}).`
  String companionAnsweredWithError(String status) {
    return Intl.message(
      'The companion answered with an error ($status).',
      name: 'companionAnsweredWithError',
      desc:
          'Error when the JellyBox Companion app returned an HTTP error. {status} is the HTTP status code.',
      args: [status],
    );
  }

  /// `The companion no longer knows this device. Pair it again.`
  String get companionForgotDevice {
    return Intl.message(
      'The companion no longer knows this device. Pair it again.',
      name: 'companionForgotDevice',
      desc:
          'Error when the JellyBox Companion app has removed this device; the user must pair again.',
      args: [],
    );
  }

  /// `JellyBox companion is a plugin that allows you to upload music to your server directly through the app by drag & dropping it. Also splits cue images into separate files.`
  String get companionIntro {
    return Intl.message(
      'JellyBox companion is a plugin that allows you to upload music to your server directly through the app by drag & dropping it. Also splits cue images into separate files.',
      name: 'companionIntro',
      desc:
          'Explanation of the JellyBox Companion server plugin in Settings > Integrations. \'cue images\' are single-file albums with a .cue sheet. Followed by a \'Read more on GitHub\' link.',
      args: [],
    );
  }

  /// `JellyBox Companion integration is not set up.`
  String get companionNotSetUp {
    return Intl.message(
      'JellyBox Companion integration is not set up.',
      name: 'companionNotSetUp',
      desc:
          'Dialog text when the user drops files but the companion plugin is not paired yet.',
      args: [],
    );
  }

  /// `On the companion page, open Settings > Devices and enter this code:`
  String get companionPairingCodeNote {
    return Intl.message(
      'On the companion page, open Settings > Devices and enter this code:',
      name: 'companionPairingCodeNote',
      desc:
          'Pairing instructions above a code. \'Settings > Devices\' is the menu path on the companion plugin\'s web page.',
      args: [],
    );
  }

  /// `The companion did not accept the upload.`
  String get companionRejectedUpload {
    return Intl.message(
      'The companion did not accept the upload.',
      name: 'companionRejectedUpload',
      desc: 'Error when sending a file to the JellyBox Companion app failed.',
      args: [],
    );
  }

  /// `Can't reach the companion. Check that it is running and the address is right.`
  String get companionUnreachable {
    return Intl.message(
      'Can\'t reach the companion. Check that it is running and the address is right.',
      name: 'companionUnreachable',
      desc:
          'Error when the JellyBox Companion app (a helper running on a computer) does not respond.',
      args: [],
    );
  }

  /// `Compilations`
  String get compilations {
    return Intl.message(
      'Compilations',
      name: 'compilations',
      desc:
          'Section heading on a catalogue artist page listing compilation releases.',
      args: [],
    );
  }

  /// `Confirm`
  String get confirm {
    return Intl.message(
      'Confirm',
      name: 'confirm',
      desc: 'Button that confirms an action. Keep short.',
      args: [],
    );
  }

  /// `Connect`
  String get connect {
    return Intl.message(
      'Connect',
      name: 'connect',
      desc:
          '"Connect" submit button in the ListenBrainz/Rocksky and Jellybox Link sign-in forms. Verb. Keep short.',
      args: [],
    );
  }

  /// `Connect your Lidarr server first.`
  String get connectLidarrFirst {
    return Intl.message(
      'Connect your Lidarr server first.',
      name: 'connectLidarrFirst',
      desc:
          'Shown in the Add to Lidarr sheet when no Lidarr server is connected.',
      args: [],
    );
  }

  /// `Connect {service}`
  String connectService(String service) {
    return Intl.message(
      'Connect $service',
      name: 'connectService',
      desc:
          'Button in Settings > Integrations and title of the connect form for a scrobbling service. {service} is the service name, e.g. ListenBrainz or Rocksky.',
      args: [service],
    );
  }

  /// `Connect to Jellybox Link`
  String get connectToJellyboxLink {
    return Intl.message(
      'Connect to Jellybox Link',
      name: 'connectToJellyboxLink',
      desc:
          'Title of the TV dialog that shows a code for connecting the TV to Jellybox Link. "Jellybox Link" is a product name.',
      args: [],
    );
  }

  /// `Connect to play on your other devices`
  String get connectToPlayOnOtherDevices {
    return Intl.message(
      'Connect to play on your other devices',
      name: 'connectToPlayOnOtherDevices',
      desc:
          'Row subtitle under "Jellybox Link not connected" in the TV "Play on" dialog.',
      args: [],
    );
  }

  /// `Connected as {name}`
  String connectedAs(String name) {
    return Intl.message(
      'Connected as $name',
      name: 'connectedAs',
      desc:
          'Shown when an account is linked. {name} is the user name or email of the ListenBrainz or Jellybox Link account.',
      args: [name],
    );
  }

  /// `Connected to {url}`
  String connectedTo(String url) {
    return Intl.message(
      'Connected to $url',
      name: 'connectedTo',
      desc:
          'Status line in Lidarr settings. {url} is the Lidarr server address.',
      args: [url],
    );
  }

  /// `Connected to a different server`
  String get connectedToADifferentServer {
    return Intl.message(
      'Connected to a different server',
      name: 'connectedToADifferentServer',
      desc:
          'Subtitle of one of the user\'s other devices in the Play on picker: that device is signed in to another music server, so playback cannot be moved to it.',
      args: [],
    );
  }

  /// `Connected to Jellybox Link`
  String get connectedToJellyboxLink {
    return Intl.message(
      'Connected to Jellybox Link',
      name: 'connectedToJellyboxLink',
      desc:
          'Snackbar after this TV was connected to the Jellybox Link service. "Jellybox Link" is a product name.',
      args: [],
    );
  }

  /// `Connected to {url} (v{version})`
  String connectedToVersion(String url, String version) {
    return Intl.message(
      'Connected to $url (v$version)',
      name: 'connectedToVersion',
      desc:
          'Status line in Lidarr settings. {url} is the server address, {version} the Lidarr version number.',
      args: [url, version],
    );
  }

  /// `Connecting…`
  String get connecting {
    return Intl.message(
      'Connecting…',
      name: 'connecting',
      desc:
          'Status while connecting: subtitle of a device in the Play on picker during hand-over, and Companion pairing button while checking. Keep short.',
      args: [],
    );
  }

  /// `Connecting failed: {error}`
  String connectingFailed(String error) {
    return Intl.message(
      'Connecting failed: $error',
      name: 'connectingFailed',
      desc:
          'Error when connecting to an external service failed for an unknown reason. {error} is the technical error text.',
      args: [error],
    );
  }

  /// `Connection`
  String get connection {
    return Intl.message(
      'Connection',
      name: 'connection',
      desc:
          'Title of the Connection section in Settings (Jellybox Link, streaming quality, cache, downloads). Keep short.',
      args: [],
    );
  }

  /// `Connection problem`
  String get connectionProblem {
    return Intl.message(
      'Connection problem',
      name: 'connectionProblem',
      desc:
          'Fallback error in the Jellybox Link settings when the connection fails without a specific reason.',
      args: [],
    );
  }

  /// `Jellybox Link, streaming quality, cache, downloads`
  String get connectionSettingsSummary {
    return Intl.message(
      'Jellybox Link, streaming quality, cache, downloads',
      name: 'connectionSettingsSummary',
      desc:
          'Short summary line under the Connection entry in the Settings list, naming what that section contains. "Jellybox Link" is a product name.',
      args: [],
    );
  }

  /// `Connection: {status}`
  String connectionStatus(String status) {
    return Intl.message(
      'Connection: $status',
      name: 'connectionStatus',
      desc:
          'Status line in the Jellybox Link settings. {status} is a connection state word such as connected, connecting or offline.',
      args: [status],
    );
  }

  /// `Content update interval`
  String get contentUpdateInterval {
    return Intl.message(
      'Content update interval',
      name: 'contentUpdateInterval',
      desc:
          'Dropdown label in Settings > Connection > Sync: how often the app refreshes content from the server. Keep short.',
      args: [],
    );
  }

  /// `How often the home page refreshes and downloaded playlists check your server for changes.`
  String get contentUpdateIntervalNote {
    return Intl.message(
      'How often the home page refreshes and downloaded playlists check your server for changes.',
      name: 'contentUpdateIntervalNote',
      desc:
          'Help note under the content update interval setting explaining what gets refreshed.',
      args: [],
    );
  }

  /// `Continue as {email}`
  String continueAs(String email) {
    return Intl.message(
      'Continue as $email',
      name: 'continueAs',
      desc:
          'Button in the TV Jellybox Link dialog that reuses an existing account. {email} is the account email.',
      args: [email],
    );
  }

  /// `Continue`
  String get continueLabel {
    return Intl.message(
      'Continue',
      name: 'continueLabel',
      desc:
          '"Continue" button on the login page after entering the server address. Verb. Keep short.',
      args: [],
    );
  }

  /// `This feature is currently experimental, so there might be bugs, issues, delays.`
  String get continuityExperimental {
    return Intl.message(
      'This feature is currently experimental, so there might be bugs, issues, delays.',
      name: 'continuityExperimental',
      desc:
          'Paragraph in the continuity (Jellybox Link) intro: the feature is experimental and may have bugs or delays.',
      args: [],
    );
  }

  /// `Continuity not available`
  String get continuityNotAvailable {
    return Intl.message(
      'Continuity not available',
      name: 'continuityNotAvailable',
      desc:
          'Entry in the Play on picker when continuity (Jellybox Link) is not connected; the subtitle says to tap to connect.',
      args: [],
    );
  }

  /// `What's not working currently - you can't wake up a sleeping phone. If your phone plays music - you can control it even if the phone is in locked mode, but if you paused playback or the app wasn't running at all - currently there's no way to turn it on and start playback. This will be added in upcoming releases.`
  String get continuityNotYet {
    return Intl.message(
      'What\'s not working currently - you can\'t wake up a sleeping phone. If your phone plays music - you can control it even if the phone is in locked mode, but if you paused playback or the app wasn\'t running at all - currently there\'s no way to turn it on and start playback. This will be added in upcoming releases.',
      name: 'continuityNotYet',
      desc:
          'Paragraph in the continuity intro explaining current limits: a sleeping or paused phone cannot be started remotely yet.',
      args: [],
    );
  }

  /// `NO data is shared with 3rd parties. Your content stays on your devices, and this tool just orchestrates which device plays now and sends Item IDs between devices.`
  String get continuityPrivacy {
    return Intl.message(
      'NO data is shared with 3rd parties. Your content stays on your devices, and this tool just orchestrates which device plays now and sends Item IDs between devices.',
      name: 'continuityPrivacy',
      desc:
          'Paragraph in the continuity intro about privacy: no data goes to third parties; only item IDs travel between devices.',
      args: [],
    );
  }

  /// `This feature also allows you to remotely control your other connected devices - playback, position, queue, volume.`
  String get continuityRemoteControl {
    return Intl.message(
      'This feature also allows you to remotely control your other connected devices - playback, position, queue, volume.',
      name: 'continuityRemoteControl',
      desc:
          'Paragraph in the continuity intro: you can also remote-control your other devices (playback, position, queue, volume).',
      args: [],
    );
  }

  /// `Please report any issues in Discord or via GitHub issues.`
  String get continuityReport {
    return Intl.message(
      'Please report any issues in Discord or via GitHub issues.',
      name: 'continuityReport',
      desc:
          'Paragraph in the continuity intro asking users to report problems on Discord or GitHub. Product names; do not translate.',
      args: [],
    );
  }

  /// `Thanks for trying the continuity feature. This feature allows you to transfer playback between your connected devices - phones, desktops, etc.`
  String get continuityWhatItDoes {
    return Intl.message(
      'Thanks for trying the continuity feature. This feature allows you to transfer playback between your connected devices - phones, desktops, etc.',
      name: 'continuityWhatItDoes',
      desc:
          'First paragraph in the continuity intro: thanks for trying it; it moves playback between your connected devices.',
      args: [],
    );
  }

  /// `Conversion format`
  String get conversionFormat {
    return Intl.message(
      'Conversion format',
      name: 'conversionFormat',
      desc:
          'Label of the setting choosing which audio format the server converts (transcodes) songs to.',
      args: [],
    );
  }

  /// `Format your server converts songs to, for streaming and downloads. Opus sounds better than AAC or MP3 at the same bitrate. Songs that need to stay lossless are not affected.`
  String get conversionFormatNote {
    return Intl.message(
      'Format your server converts songs to, for streaming and downloads. Opus sounds better than AAC or MP3 at the same bitrate. Songs that need to stay lossless are not affected.',
      name: 'conversionFormatNote',
      desc:
          'Help note under Conversion format on Android, Windows and Linux. Opus, AAC and MP3 are audio format names; do not translate them.',
      args: [],
    );
  }

  /// `Format your server converts downloaded and cached songs to. Opus sounds better than AAC or MP3 at the same bitrate. Streaming stays AAC on this device, at 1.5x the bitrate to make up for it.`
  String get conversionFormatNoteApple {
    return Intl.message(
      'Format your server converts downloaded and cached songs to. Opus sounds better than AAC or MP3 at the same bitrate. Streaming stays AAC on this device, at 1.5x the bitrate to make up for it.',
      name: 'conversionFormatNoteApple',
      desc:
          'Help note under Conversion format on iPhone, iPad and Mac, where streams stay AAC. Opus, AAC and MP3 are audio format names; do not translate them.',
      args: [],
    );
  }

  /// `Converting…`
  String get converting {
    return Intl.message(
      'Converting…',
      name: 'converting',
      desc: 'Status while an imported album\'s audio is being converted.',
      args: [],
    );
  }

  /// `Copied`
  String get copied {
    return Intl.message(
      'Copied',
      name: 'copied',
      desc:
          'Short confirmation under the Quick Connect code after the user tapped it and it was copied to the clipboard.',
      args: [],
    );
  }

  /// `Copy code`
  String get copyCode {
    return Intl.message(
      'Copy code',
      name: 'copyCode',
      desc: 'Tooltip of the button that copies the pairing code. Keep short.',
      args: [],
    );
  }

  /// `Copying into your library…`
  String get copyingIntoLibrary {
    return Intl.message(
      'Copying into your library…',
      name: 'copyingIntoLibrary',
      desc:
          'Status while an imported album is copied into the server music library.',
      args: [],
    );
  }

  /// `Corner rounding`
  String get cornerRounding {
    return Intl.message(
      'Corner rounding',
      name: 'cornerRounding',
      desc:
          'Slider label in Settings > Interface for how rounded the corners of floating panels are. Keep short.',
      args: [],
    );
  }

  /// `Could not add "{name}" to "{playlist}"`
  String couldNotAddNameToPlaylist(String name, String playlist) {
    return Intl.message(
      'Could not add "$name" to "$playlist"',
      name: 'couldNotAddNameToPlaylist',
      desc:
          'Notice in the add to playlist dialog. {name} is the item, {playlist} the playlist name.',
      args: [name, playlist],
    );
  }

  /// `Could not add "{name}" to playlist`
  String couldNotAddToPlaylist(String name) {
    return Intl.message(
      'Could not add "$name" to playlist',
      name: 'couldNotAddToPlaylist',
      desc:
          'Snackbar when adding an item to a playlist fails. {name} is the album, song or playlist name.',
      args: [name],
    );
  }

  /// `Could not create the playlist`
  String get couldNotCreatePlaylist {
    return Intl.message(
      'Could not create the playlist',
      name: 'couldNotCreatePlaylist',
      desc:
          'Error in the Create playlist form when the server refused or failed to create the playlist.',
      args: [],
    );
  }

  /// `Could not get a code.`
  String get couldNotGetACode {
    return Intl.message(
      'Could not get a code.',
      name: 'couldNotGetACode',
      desc:
          'Error in the TV Jellybox Link dialog when no link code could be fetched.',
      args: [],
    );
  }

  /// `Could not load albums.`
  String get couldNotLoadAlbums {
    return Intl.message(
      'Could not load albums.',
      name: 'couldNotLoadAlbums',
      desc:
          'Error shown in place of an artist\'s or genre\'s album grid on TV when it failed to load.',
      args: [],
    );
  }

  /// `Couldn't load the list.`
  String get couldNotLoadList {
    return Intl.message(
      'Couldn\'t load the list.',
      name: 'couldNotLoadList',
      desc:
          'Shown in the smart playlist picker (artists, genres, playlists) when loading the choices failed.',
      args: [],
    );
  }

  /// `Couldn't load lyrics`
  String get couldNotLoadLyrics {
    return Intl.message(
      'Couldn\'t load lyrics',
      name: 'couldNotLoadLyrics',
      desc: 'Error shown in the synced lyrics view when lyrics failed to load.',
      args: [],
    );
  }

  /// `Could not load this section.`
  String get couldNotLoadSection {
    return Intl.message(
      'Could not load this section.',
      name: 'couldNotLoadSection',
      desc:
          'Error inside a home page row (carousel) when its items failed to load; shown with a Retry button.',
      args: [],
    );
  }

  /// `Couldn't load the songs.`
  String get couldNotLoadSongs {
    return Intl.message(
      'Couldn\'t load the songs.',
      name: 'couldNotLoadSongs',
      desc: 'Shown when the song list of a page failed to load.',
      args: [],
    );
  }

  /// `Couldn't load · tap to retry`
  String get couldNotLoadTapToRetry {
    return Intl.message(
      'Couldn\'t load · tap to retry',
      name: 'couldNotLoadTapToRetry',
      desc:
          'Shown in place of a home section that failed to load; tapping retries.',
      args: [],
    );
  }

  /// `Could not load this album.`
  String get couldNotLoadThisAlbum {
    return Intl.message(
      'Could not load this album.',
      name: 'couldNotLoadThisAlbum',
      desc:
          'Error on the album page when the album failed to load from the server.',
      args: [],
    );
  }

  /// `Couldn't load this genre.`
  String get couldNotLoadThisGenre {
    return Intl.message(
      'Couldn\'t load this genre.',
      name: 'couldNotLoadThisGenre',
      desc: 'Shown when a genre page failed to load.',
      args: [],
    );
  }

  /// `Could not load this list`
  String get couldNotLoadThisList {
    return Intl.message(
      'Could not load this list',
      name: 'couldNotLoadThisList',
      desc:
          'Error shown in place of a browse list (albums, artists, songs...) on TV when it failed to load.',
      args: [],
    );
  }

  /// `Could not load this playlist.`
  String get couldNotLoadThisPlaylist {
    return Intl.message(
      'Could not load this playlist.',
      name: 'couldNotLoadThisPlaylist',
      desc: 'Error on the TV playlist page when the playlist failed to load.',
      args: [],
    );
  }

  /// `Could not load this section`
  String get couldNotLoadThisSection {
    return Intl.message(
      'Could not load this section',
      name: 'couldNotLoadThisSection',
      desc:
          'Error shown in place of a home-page row (shelf) on TV when it failed to load; a Retry button follows. No trailing period.',
      args: [],
    );
  }

  /// `Could not open {name}`
  String couldNotOpen(String name) {
    return Intl.message(
      'Could not open $name',
      name: 'couldNotOpen',
      desc:
          'Snackbar when an external link could not be opened. {name} is the link\'s label, e.g. "MusicBrainz album" or "Discogs release".',
      args: [name],
    );
  }

  /// `Could not open "{name}"`
  String couldNotOpenQuoted(String name) {
    return Intl.message(
      'Could not open "$name"',
      name: 'couldNotOpenQuoted',
      desc:
          'Snackbar when a pinned item can no longer be opened (for example it was deleted on the server). {name} is the pinned item name.',
      args: [name],
    );
  }

  /// `Could not queue {name}`
  String couldNotQueue(String name) {
    return Intl.message(
      'Could not queue $name',
      name: 'couldNotQueue',
      desc:
          'Snackbar when adding an item to the queue failed. {name} is the album, playlist, artist or song name.',
      args: [name],
    );
  }

  /// `Could not reach {service}: {error}`
  String couldNotReachService(String service, String error) {
    return Intl.message(
      'Could not reach $service: $error',
      name: 'couldNotReachService',
      desc:
          'Error when connecting to an external service failed. {service} is a product name (Lidarr, Last.fm, ListenBrainz, fanart.tv...), {error} is the technical error text.',
      args: [service, error],
    );
  }

  /// `Couldn't read your downloads.`
  String get couldNotReadDownloads {
    return Intl.message(
      'Couldn\'t read your downloads.',
      name: 'couldNotReadDownloads',
      desc: 'Shown when the downloads list failed to load.',
      args: [],
    );
  }

  /// `Could not read the Lidarr root folders.`
  String get couldNotReadLidarrRootFolders {
    return Intl.message(
      'Could not read the Lidarr root folders.',
      name: 'couldNotReadLidarrRootFolders',
      desc:
          'Error in the Add to Lidarr sheet. \'Root folder\' is a Lidarr term for where music is stored.',
      args: [],
    );
  }

  /// `Could not read Lidarr settings: {error}`
  String couldNotReadLidarrSettings(String error) {
    return Intl.message(
      'Could not read Lidarr settings: $error',
      name: 'couldNotReadLidarrSettings',
      desc: 'Error in Lidarr settings. {error} is the technical error text.',
      args: [error],
    );
  }

  /// `Could not read the songs of "{name}"`
  String couldNotReadSongsOf(String name) {
    return Intl.message(
      'Could not read the songs of "$name"',
      name: 'couldNotReadSongsOf',
      desc:
          'Notice in the add to playlist dialog. {name} is the album, artist or playlist name.',
      args: [name],
    );
  }

  /// `Couldn't refresh. Showing the last result.`
  String get couldNotRefreshShowingLastResult {
    return Intl.message(
      'Couldn\'t refresh. Showing the last result.',
      name: 'couldNotRefreshShowingLastResult',
      desc:
          'Snackbar when the user forces a smart playlist to recalculate and it fails; the previous songs stay visible.',
      args: [],
    );
  }

  /// `Could not save the cover: {error}`
  String couldNotSaveCover(String error) {
    return Intl.message(
      'Could not save the cover: $error',
      name: 'couldNotSaveCover',
      desc:
          'Error shown in the playlist cover editor when saving fails. {error} is the technical error text.',
      args: [error],
    );
  }

  /// `Couldn't save: {error}`
  String couldNotSaveError(String error) {
    return Intl.message(
      'Couldn\'t save: $error',
      name: 'couldNotSaveError',
      desc:
          'Error in the smart playlist editor when saving fails. {error} is the technical error text.',
      args: [error],
    );
  }

  /// `Couldn't save the playlist to your server.`
  String get couldNotSavePlaylistToServer {
    return Intl.message(
      'Couldn\'t save the playlist to your server.',
      name: 'couldNotSavePlaylistToServer',
      desc:
          'Error in the \'Save as playlist\' form of a smart playlist when the server rejects the new playlist.',
      args: [],
    );
  }

  /// `Could not shuffle your songs`
  String get couldNotShuffleYourSongs {
    return Intl.message(
      'Could not shuffle your songs',
      name: 'couldNotShuffleYourSongs',
      desc: 'Snackbar when "Shuffle all" fails.',
      args: [],
    );
  }

  /// `Could not start an instant mix for "{name}"`
  String couldNotStartInstantMixFor(String name) {
    return Intl.message(
      'Could not start an instant mix for "$name"',
      name: 'couldNotStartInstantMixFor',
      desc:
          'Snackbar when starting an instant mix (a server-generated playlist of similar songs) failed. {name} is the song, album, artist or genre name.',
      args: [name],
    );
  }

  /// `Could not start a mix for "{name}"`
  String couldNotStartMixFor(String name) {
    return Intl.message(
      'Could not start a mix for "$name"',
      name: 'couldNotStartMixFor',
      desc:
          'Snackbar when starting a mix (a generated playlist of similar songs) failed. {name} is the song, album, artist or genre name.',
      args: [name],
    );
  }

  /// `Could not start playing "{name}"`
  String couldNotStartPlaying(String name) {
    return Intl.message(
      'Could not start playing "$name"',
      name: 'couldNotStartPlaying',
      desc:
          'Snackbar on the TV album page when playback could not start. {name} is the album name.',
      args: [name],
    );
  }

  /// `Could not take over`
  String get couldNotTakeOver {
    return Intl.message(
      'Could not take over',
      name: 'couldNotTakeOver',
      desc:
          'Subtitle of a device in the Play on picker when moving playback to it failed (continuity / Jellybox Link).',
      args: [],
    );
  }

  /// `Cover`
  String get cover {
    return Intl.message(
      'Cover',
      name: 'cover',
      desc: 'Accessibility label of a cover image.',
      args: [],
    );
  }

  /// `Colours`
  String get coverColours {
    return Intl.message(
      'Colours',
      name: 'coverColours',
      desc:
          'Section label in the playlist cover editor: choose the colour palette.',
      args: [],
    );
  }

  /// `Font`
  String get coverFont {
    return Intl.message(
      'Font',
      name: 'coverFont',
      desc:
          'Section label in the playlist cover editor: typeface of the title text.',
      args: [],
    );
  }

  /// `Font size`
  String get coverFontSize {
    return Intl.message(
      'Font size',
      name: 'coverFontSize',
      desc:
          'Section label in the playlist cover editor: size of the title text.',
      args: [],
    );
  }

  /// `Icon`
  String get coverIcon {
    return Intl.message(
      'Icon',
      name: 'coverIcon',
      desc:
          'Section label in the playlist cover editor: pick an icon drawn on the cover.',
      args: [],
    );
  }

  /// `Show cover art over video background`
  String get coverOverVideoSetting {
    return Intl.message(
      'Show cover art over video background',
      name: 'coverOverVideoSetting',
      desc:
          'Checkbox label in the Studio Mode settings: draw the album cover on top of an animated video background.',
      args: [],
    );
  }

  /// `Shape`
  String get coverShape {
    return Intl.message(
      'Shape',
      name: 'coverShape',
      desc:
          'Section label in the playlist cover editor: choose the background shape pattern.',
      args: [],
    );
  }

  /// `Bottom`
  String get coverTitleBottom {
    return Intl.message(
      'Bottom',
      name: 'coverTitleBottom',
      desc:
          'Chip in the playlist cover editor: title at the bottom of the cover.',
      args: [],
    );
  }

  /// `Centre`
  String get coverTitleCentre {
    return Intl.message(
      'Centre',
      name: 'coverTitleCentre',
      desc:
          'Chip in the playlist cover editor: title in the middle of the cover.',
      args: [],
    );
  }

  /// `Hidden`
  String get coverTitleHidden {
    return Intl.message(
      'Hidden',
      name: 'coverTitleHidden',
      desc: 'Chip in the playlist cover editor: no title on the cover.',
      args: [],
    );
  }

  /// `Position`
  String get coverTitlePosition {
    return Intl.message(
      'Position',
      name: 'coverTitlePosition',
      desc:
          'Section label in the playlist cover editor: where the title text sits on the cover.',
      args: [],
    );
  }

  /// `Top`
  String get coverTitleTop {
    return Intl.message(
      'Top',
      name: 'coverTitleTop',
      desc: 'Chip in the playlist cover editor: title at the top of the cover.',
      args: [],
    );
  }

  /// `Create`
  String get create {
    return Intl.message(
      'Create',
      name: 'create',
      desc:
          'Primary button that creates a new item, e.g. a smart playlist (keep short).',
      args: [],
    );
  }

  /// `Create a key`
  String get createAKey {
    return Intl.message(
      'Create a key',
      name: 'createAKey',
      desc: 'Link that opens the page where an API key is created.',
      args: [],
    );
  }

  /// `Create a GitHub issue`
  String get createGithubIssue {
    return Intl.message(
      'Create a GitHub issue',
      name: 'createGithubIssue',
      desc:
          'Entry title in Settings > Support that opens GitHub to report a problem. GitHub is a product name; "issue" means a bug report.',
      args: [],
    );
  }

  /// `Report a bug or request a feature`
  String get createGithubIssueSubtitle {
    return Intl.message(
      'Report a bug or request a feature',
      name: 'createGithubIssueSubtitle',
      desc:
          'Subtitle under the "Create a GitHub issue" entry in Settings > Support.',
      args: [],
    );
  }

  /// `Create a key on rocksky.app`
  String get createKeyOnRocksky {
    return Intl.message(
      'Create a key on rocksky.app',
      name: 'createKeyOnRocksky',
      desc:
          'Link text in the Rocksky connect form that opens the page where the user creates an API key. rocksky.app is a website address; do not translate it.',
      args: [],
    );
  }

  /// `Create an API account on last.fm`
  String get createLastFmApiAccount {
    return Intl.message(
      'Create an API account on last.fm',
      name: 'createLastFmApiAccount',
      desc: 'Button that opens the Last.fm page for creating an API account.',
      args: [],
    );
  }

  /// `Create playlist`
  String get createPlaylist {
    return Intl.message(
      'Create playlist',
      name: 'createPlaylist',
      desc:
          'Submit button of the Create playlist form (and the form\'s action). Verb phrase. Keep short.',
      args: [],
    );
  }

  /// `Current`
  String get currentMarker {
    return Intl.message(
      'Current',
      name: 'currentMarker',
      desc: 'Marker beside the account that is currently active.',
      args: [],
    );
  }

  /// `Current online devices: {count}`
  String currentOnlineDevices(int count) {
    return Intl.message(
      'Current online devices: $count',
      name: 'currentOnlineDevices',
      desc:
          'Line in the Jellybox Link settings. {count} is the number of the user\'s devices currently online.',
      args: [count],
    );
  }

  /// `Date Added`
  String get dateAdded {
    return Intl.message(
      'Date Added',
      name: 'dateAdded',
      desc:
          'Sort option: sort by the date the item was added to the library (browse sort menu, CarPlay sort menu). Keep short.',
      args: [],
    );
  }

  /// `Date added`
  String get dateAddedField {
    return Intl.message(
      'Date added',
      name: 'dateAddedField',
      desc: 'Field name in the smart playlist rule editor and sort menu.',
      args: [],
    );
  }

  /// `Date Liked`
  String get dateLiked {
    return Intl.message(
      'Date Liked',
      name: 'dateLiked',
      desc:
          'Sort option for the Liked songs list and favourites: sort by when the item was liked. Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{1 day ago} other{{count} days ago}}`
  String daysAgo(int count) {
    return Intl.plural(
      count,
      one: '1 day ago',
      other: '$count days ago',
      name: 'daysAgo',
      desc:
          'Smart playlist bar: how long ago the songs were recalculated. {count} is the number of days (2 or more).',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} day} other{{count} days}}`
  String daysCount(int count) {
    return Intl.plural(
      count,
      one: '$count day',
      other: '$count days',
      name: 'daysCount',
      desc:
          'Option for how long a pin stays on the home page (Settings > Home). {count} is a number of days (7, 14 or 30).',
      args: [count],
    );
  }

  /// `Default browse tab`
  String get defaultBrowseTab {
    return Intl.message(
      'Default browse tab',
      name: 'defaultBrowseTab',
      desc:
          'Dropdown label in Settings > Interface: which tab the Browse page opens on (Albums, Artists, ...). Keep short.',
      args: [],
    );
  }

  /// `Default start page`
  String get defaultStartPage {
    return Intl.message(
      'Default start page',
      name: 'defaultStartPage',
      desc:
          'Dropdown label in Settings > Interface: which page the app opens on at start. Keep short.',
      args: [],
    );
  }

  /// `Delete`
  String get delete {
    return Intl.message(
      'Delete',
      name: 'delete',
      desc: 'Destructive confirm button in a delete dialog (keep short).',
      args: [],
    );
  }

  /// `Delete download?`
  String get deleteDownloadQuestion {
    return Intl.message(
      'Delete download?',
      name: 'deleteDownloadQuestion',
      desc: 'Title of the confirmation before removing a download.',
      args: [],
    );
  }

  /// `Delete downloaded "{name}"?`
  String deleteDownloadedNameQuestion(String name) {
    return Intl.message(
      'Delete downloaded "$name"?',
      name: 'deleteDownloadedNameQuestion',
      desc:
          'Title of the confirmation dialog for removing a downloaded album or playlist from the device. {name} is the album or playlist name (shown in bold).',
      args: [name],
    );
  }

  /// `Delete "{name}"?`
  String deleteNameQuestion(String name) {
    return Intl.message(
      'Delete "$name"?',
      name: 'deleteNameQuestion',
      desc:
          'Title of a confirmation dialog for deleting a playlist from the server or a downloaded album. {name} is the playlist or album name (shown in bold).',
      args: [name],
    );
  }

  /// `Delete playlist`
  String get deletePlaylist {
    return Intl.message(
      'Delete playlist',
      name: 'deletePlaylist',
      desc:
          'Context menu action on a playlist that deletes it from the server. Keep short.',
      args: [],
    );
  }

  /// `Delete smart playlist`
  String get deleteSmartPlaylist {
    return Intl.message(
      'Delete smart playlist',
      name: 'deleteSmartPlaylist',
      desc: 'Context menu item that deletes a smart playlist.',
      args: [],
    );
  }

  /// `Its rules and its downloads on this device are deleted. The songs stay in your library.`
  String get deleteSmartPlaylistDownloadedNote {
    return Intl.message(
      'Its rules and its downloads on this device are deleted. The songs stay in your library.',
      name: 'deleteSmartPlaylistDownloadedNote',
      desc:
          'Body of the confirmation dialog for deleting a downloaded smart playlist.',
      args: [],
    );
  }

  /// `Its rules are deleted. The songs stay in your library.`
  String get deleteSmartPlaylistNote {
    return Intl.message(
      'Its rules are deleted. The songs stay in your library.',
      name: 'deleteSmartPlaylistNote',
      desc: 'Body of the confirmation dialog for deleting a smart playlist.',
      args: [],
    );
  }

  /// `Device list sent. Thank you!`
  String get deviceListSentThankYou {
    return Intl.message(
      'Device list sent. Thank you!',
      name: 'deviceListSentThankYou',
      desc:
          'Snackbar after the user sent the list of discovered DLNA devices to the developer from the Play on picker.',
      args: [],
    );
  }

  /// `Device name`
  String get deviceName {
    return Intl.message(
      'Device name',
      name: 'deviceName',
      desc:
          'Label for the name of this device as other devices see it (TV settings row and dialog title).',
      args: [],
    );
  }

  /// `Other devices see this name in the continuity device picker. Leave it empty to use the default.`
  String get deviceNameFormNote {
    return Intl.message(
      'Other devices see this name in the continuity device picker. Leave it empty to use the default.',
      name: 'deviceNameFormNote',
      desc:
          'Explanation in the Device name form. Continuity = moving playback between the user\'s devices.',
      args: [],
    );
  }

  /// `Device name: {name}`
  String deviceNameLabel(String name) {
    return Intl.message(
      'Device name: $name',
      name: 'deviceNameLabel',
      desc:
          'Row in Settings > Connection showing this device\'s name for continuity. {name} is the device name, e.g. "Alex\'s iPhone".',
      args: [name],
    );
  }

  /// `Name of this device in the continuity device picker.`
  String get deviceNameNote {
    return Intl.message(
      'Name of this device in the continuity device picker.',
      name: 'deviceNameNote',
      desc:
          'Help note under the device name in Settings > Connection: this is how the device appears in the continuity device picker.',
      args: [],
    );
  }

  /// `Direct`
  String get direct {
    return Intl.message(
      'Direct',
      name: 'direct',
      desc:
          'Connection type label in the Jellybox Link settings: the app talks to the server directly on the local network (not via the remote address or tunnel). Keep short.',
      args: [],
    );
  }

  /// `Disable auto-generated playlists`
  String get disableAutoGeneratedPlaylists {
    return Intl.message(
      'Disable auto-generated playlists',
      name: 'disableAutoGeneratedPlaylists',
      desc:
          'Checkbox label in Settings > Home: stop showing the automatically generated daily mixes on the home page.',
      args: [],
    );
  }

  /// `Disabled`
  String get disabled {
    return Intl.message(
      'Disabled',
      name: 'disabled',
      desc:
          '"Disabled"/off option in dropdowns (e.g. lyrics background blur, TV mode). Adjective. Keep short.',
      args: [],
    );
  }

  /// `Disc {number}`
  String discNumber(int number) {
    return Intl.message(
      'Disc $number',
      name: 'discNumber',
      desc:
          'Heading for a disc on a multi-disc album page. {number} is the disc number.',
      args: [number],
    );
  }

  /// `Discogs artist`
  String get discogsArtist {
    return Intl.message(
      'Discogs artist',
      name: 'discogsArtist',
      desc:
          'Label of an external link to the artist\'s page on Discogs (a music database website). Discogs is a product name. Keep short.',
      args: [],
    );
  }

  /// `Discogs master`
  String get discogsMaster {
    return Intl.message(
      'Discogs master',
      name: 'discogsMaster',
      desc:
          'Label of an external link to the Discogs "master release" page (Discogs\' term for the group of all editions of a release). Keep short.',
      args: [],
    );
  }

  /// `Discogs release`
  String get discogsRelease {
    return Intl.message(
      'Discogs release',
      name: 'discogsRelease',
      desc:
          'Label of an external link to a specific release (edition) on Discogs. Keep short.',
      args: [],
    );
  }

  /// `Disconnect`
  String get disconnect {
    return Intl.message(
      'Disconnect',
      name: 'disconnect',
      desc:
          'Button that unlinks a connected account (ListenBrainz, Lidarr, Jellybox Link). Verb. Keep short.',
      args: [],
    );
  }

  /// `Covers are looked up on MusicBrainz by album and artist, so they can differ from the artwork on your server.`
  String get discordAlbumArtNote {
    return Intl.message(
      'Covers are looked up on MusicBrainz by album and artist, so they can differ from the artwork on your server.',
      name: 'discordAlbumArtNote',
      desc:
          'Help note under the Discord album covers setting: covers come from MusicBrainz, so they can differ from your server\'s artwork.',
      args: [],
    );
  }

  /// `Show album covers on Discord`
  String get discordAlbumArtSetting {
    return Intl.message(
      'Show album covers on Discord',
      name: 'discordAlbumArtSetting',
      desc:
          'Checkbox label in Settings > Integrations: show the album cover in the Discord status.',
      args: [],
    );
  }

  /// `Share what I am listening to on Discord`
  String get discordPresenceSetting {
    return Intl.message(
      'Share what I am listening to on Discord',
      name: 'discordPresenceSetting',
      desc:
          'Checkbox label in Settings > Integrations: show the current song in the user\'s Discord status (Discord "rich presence").',
      args: [],
    );
  }

  /// `Discover`
  String get discover {
    return Intl.message(
      'Discover',
      name: 'discover',
      desc:
          'Group header in Settings > Integrations above the music discovery (online catalogue) option. Keep short.',
      args: [],
    );
  }

  /// `Discover music on {name}`
  String discoverMusicOn(String name) {
    return Intl.message(
      'Discover music on $name',
      name: 'discoverMusicOn',
      desc:
          'Checkbox label in Settings > Integrations: show music from an online catalogue in search results. {name} is the catalogue service name.',
      args: [name],
    );
  }

  /// `Dismiss`
  String get dismiss {
    return Intl.message(
      'Dismiss',
      name: 'dismiss',
      desc:
          'Tooltip on the button that closes a notice banner. Verb. Keep short.',
      args: [],
    );
  }

  /// `Donate`
  String get donate {
    return Intl.message(
      'Donate',
      name: 'donate',
      desc:
          'Entry title in Settings > Support that opens the donation page. Keep short.',
      args: [],
    );
  }

  /// `This will help me to buy new devices to develop for and test on`
  String get donateSubtitle {
    return Intl.message(
      'This will help me to buy new devices to develop for and test on',
      name: 'donateSubtitle',
      desc:
          'Subtitle under Donate in Settings > Support; the developer speaks in first person.',
      args: [],
    );
  }

  /// `Hey, I'm Alex, the developer behind JellyBox. I work on it every day to ship new features and improvements. If you ever wondered how to say thank you, a single coffee says more than anything else.`
  String get donateIntro {
    return Intl.message(
      'Hey, I\'m Alex, the developer behind JellyBox. I work on it every day to ship new features and improvements. If you ever wondered how to say thank you, a single coffee says more than anything else.',
      name: 'donateIntro',
      desc: 'Text of the Donate dialog; the developer speaks in first person.',
      args: [],
    );
  }

  /// `Buy me a coffee`
  String get buyMeACoffee {
    return Intl.message(
      'Buy me a coffee',
      name: 'buyMeACoffee',
      desc:
          'Button in the Donate dialog that opens the Buy Me a Coffee page. Keep short.',
      args: [],
    );
  }

  /// `Enter a name first.`
  String get enterANameFirst {
    return Intl.message(
      'Enter a name first.',
      name: 'enterANameFirst',
      desc: 'Popover on a disabled Save button when the name field is empty.',
      args: [],
    );
  }

  /// `GitHub Sponsors`
  String get githubSponsors {
    return Intl.message(
      'GitHub Sponsors',
      name: 'githubSponsors',
      desc:
          'Button in the Donate dialog that opens the GitHub Sponsors page. Keep short.',
      args: [],
    );
  }

  /// `Done`
  String get done {
    return Intl.message(
      'Done',
      name: 'done',
      desc: 'Button that closes a finished flow. Keep short.',
      args: [],
    );
  }

  /// `Download`
  String get download {
    return Intl.message(
      'Download',
      name: 'download',
      desc:
          '"Download" action/tooltip that saves an album or playlist on the device for offline playback. Verb. Keep short.',
      args: [],
    );
  }

  /// `You can change this only when you have no downloads.`
  String get downloadLocationNote {
    return Intl.message(
      'You can change this only when you have no downloads.',
      name: 'downloadLocationNote',
      desc:
          'Help note under the Download to setting (Android): the storage location can only be changed when nothing is downloaded.',
      args: [],
    );
  }

  /// `Download quality`
  String get downloadQuality {
    return Intl.message(
      'Download quality',
      name: 'downloadQuality',
      desc:
          'Dropdown label in Settings > Connection: the maximum bitrate for downloaded songs. Keep short.',
      args: [],
    );
  }

  /// `Songs above the limit are converted by your server before they are saved. Applies to new downloads only.`
  String get downloadQualityNote {
    return Intl.message(
      'Songs above the limit are converted by your server before they are saved. Applies to new downloads only.',
      name: 'downloadQualityNote',
      desc:
          'Help note under Download quality: songs above the limit are converted (transcoded) by the server; affects new downloads only.',
      args: [],
    );
  }

  /// `Download settings`
  String get downloadSettings {
    return Intl.message(
      'Download settings',
      name: 'downloadSettings',
      desc: 'Link that opens the download settings.',
      args: [],
    );
  }

  /// `Downloaded playlists follow your server: new songs are downloaded and removed songs are deleted. Otherwise this only happens on Wi-Fi.`
  String get downloadSyncNote {
    return Intl.message(
      'Downloaded playlists follow your server: new songs are downloaded and removed songs are deleted. Otherwise this only happens on Wi-Fi.',
      name: 'downloadSyncNote',
      desc:
          'Help note under the "Update downloaded playlists on cellular" setting explaining that downloaded playlists mirror server changes, normally only on Wi-Fi.',
      args: [],
    );
  }

  /// `Update downloaded playlists on cellular`
  String get downloadSyncOnCellularSetting {
    return Intl.message(
      'Update downloaded playlists on cellular',
      name: 'downloadSyncOnCellularSetting',
      desc:
          'Checkbox label in Settings > Connection: also update downloaded playlists over mobile data.',
      args: [],
    );
  }

  /// `Download to`
  String get downloadTo {
    return Intl.message(
      'Download to',
      name: 'downloadTo',
      desc:
          'Dropdown label in Settings > Connection (Android): storage where downloads are saved (internal storage or SD card). Keep short.',
      args: [],
    );
  }

  /// `Downloaded`
  String get downloaded {
    return Intl.message(
      'Downloaded',
      name: 'downloaded',
      desc: 'State label of an item stored on this device.',
      args: [],
    );
  }

  /// `Downloaded to this device`
  String get downloadedToThisDevice {
    return Intl.message(
      'Downloaded to this device',
      name: 'downloadedToThisDevice',
      desc:
          'Caption after a size figure on the downloads page, as in "12 GB downloaded to this device".',
      args: [],
    );
  }

  /// `Downloading {count}`
  String downloadingCount(int count) {
    return Intl.message(
      'Downloading $count',
      name: 'downloadingCount',
      desc:
          'Status on the downloads page. {count} is the number of running downloads.',
      args: [count],
    );
  }

  /// `Downloading {percent}`
  String downloadingPercent(String percent) {
    return Intl.message(
      'Downloading $percent',
      name: 'downloadingPercent',
      desc:
          'Accessibility status of an item being downloaded. {percent} is the progress such as "40%".',
      args: [percent],
    );
  }

  /// `Downloads`
  String get downloads {
    return Intl.message(
      'Downloads',
      name: 'downloads',
      desc:
          '"Downloads": page with music saved on the device; also CarPlay/Android Auto tab title. Noun. Keep short.',
      args: [],
    );
  }

  /// `Its {count, plural, one{{count} downloaded song} other{{count} downloaded songs}} ({size}) will be deleted from this device.`
  String downloadsDeletedNote(int count, String size) {
    return Intl.message(
      'Its ${Intl.plural(count, one: '$count downloaded song', other: '$count downloaded songs')} ($size) will be deleted from this device.',
      name: 'downloadsDeletedNote',
      desc:
          'Sentence appended to the remove-account confirmation. {count} is the number of downloaded songs for that account; {size} is their total size, e.g. "1.2 GB".',
      args: [count, size],
    );
  }

  /// `Downloads are still available`
  String get downloadsStillAvailable {
    return Intl.message(
      'Downloads are still available',
      name: 'downloadsStillAvailable',
      desc:
          'Subtitle of the placeholder item in Android Auto when the server is unreachable: downloaded music can still be played.',
      args: [],
    );
  }

  /// `Drag & drop your files and folders`
  String get dragAndDropFilesAndFolders {
    return Intl.message(
      'Drag & drop your files and folders',
      name: 'dragAndDropFilesAndFolders',
      desc: 'Text inside the drop zone of the companion import panel.',
      args: [],
    );
  }

  /// `Drop to add to your library`
  String get dropToAddToLibrary {
    return Intl.message(
      'Drop to add to your library',
      name: 'dropToAddToLibrary',
      desc:
          'Overlay shown on desktop while dragging music files over the app window; dropping uploads them to the server through the JellyBox Companion plugin.',
      args: [],
    );
  }

  /// `Edit`
  String get edit {
    return Intl.message(
      'Edit',
      name: 'edit',
      desc:
          'Small hint next to the selected server on the TV sign-in screen; selecting it lets you change the server. Keep short.',
      args: [],
    );
  }

  /// `Edit cover`
  String get editCover {
    return Intl.message(
      'Edit cover',
      name: 'editCover',
      desc:
          'Context menu action and tooltip on a playlist cover that opens the playlist cover editor. Keep short.',
      args: [],
    );
  }

  /// `Edit rules`
  String get editRules {
    return Intl.message(
      'Edit rules',
      name: 'editRules',
      desc: 'Context menu item that opens the rule editor of a smart playlist.',
      args: [],
    );
  }

  /// `Edit smart playlist`
  String get editSmartPlaylist {
    return Intl.message(
      'Edit smart playlist',
      name: 'editSmartPlaylist',
      desc: 'Title of the smart playlist editor when editing an existing one.',
      args: [],
    );
  }

  /// `Email`
  String get email {
    return Intl.message(
      'Email',
      name: 'email',
      desc: 'Email field label in the Jellybox Link sign-in form. Keep short.',
      args: [],
    );
  }

  /// `Email me`
  String get emailMe {
    return Intl.message(
      'Email me',
      name: 'emailMe',
      desc:
          'Entry title in Settings > Support that opens an email to the developer. Keep short.',
      args: [],
    );
  }

  /// `Empty cache`
  String get emptyCache {
    return Intl.message(
      'Empty cache',
      name: 'emptyCache',
      desc:
          'Tooltip on the button in Settings > Connection that empties the playback cache. Keep short.',
      args: [],
    );
  }

  /// `Empty the cache?`
  String get emptyCacheQuestion {
    return Intl.message(
      'Empty the cache?',
      name: 'emptyCacheQuestion',
      desc: 'Title of the confirmation dialog for emptying the playback cache.',
      args: [],
    );
  }

  /// `Tracks cached ahead for offline playback will be deleted.`
  String get emptyCacheWarning {
    return Intl.message(
      'Tracks cached ahead for offline playback will be deleted.',
      name: 'emptyCacheWarning',
      desc:
          'Body of the confirmation dialog for emptying the playback cache: songs cached ahead will be deleted.',
      args: [],
    );
  }

  /// `Enable {name} tab`
  String enableBrowseTab(String name) {
    return Intl.message(
      'Enable $name tab',
      name: 'enableBrowseTab',
      desc:
          'Checkbox label in Settings > Interface > Browse tabs. {name} is a tab name such as Albums, Artists or Genres.',
      args: [name],
    );
  }

  /// `Enable pins`
  String get enablePins {
    return Intl.message(
      'Enable pins',
      name: 'enablePins',
      desc:
          'Checkbox label in Settings > Home: allow pinning albums/playlists to the home page.',
      args: [],
    );
  }

  /// `Enabled`
  String get enabled {
    return Intl.message(
      'Enabled',
      name: 'enabled',
      desc:
          '"Enabled"/on option in a dropdown (e.g. TV mode: Auto, Enabled, Disabled). Adjective. Keep short.',
      args: [],
    );
  }

  /// `Enter a server address`
  String get enterAServerAddress {
    return Intl.message(
      'Enter a server address',
      name: 'enterAServerAddress',
      desc:
          'Tooltip on the edit button of the server address field on the login page.',
      args: [],
    );
  }

  /// `Enter the address of the companion`
  String get enterCompanionAddress {
    return Intl.message(
      'Enter the address of the companion',
      name: 'enterCompanionAddress',
      desc: 'Validation error when the companion address field is empty.',
      args: [],
    );
  }

  /// `Enter an IP address or a URL.`
  String get enterIpOrUrl {
    return Intl.message(
      'Enter an IP address or a URL.',
      name: 'enterIpOrUrl',
      desc:
          'Validation error in the Add DLNA device form when the address field is empty or invalid.',
      args: [],
    );
  }

  /// `Enter your Last.fm API key and shared secret`
  String get enterLastFmKeyAndSecret {
    return Intl.message(
      'Enter your Last.fm API key and shared secret',
      name: 'enterLastFmKeyAndSecret',
      desc:
          'Validation error in Last.fm settings when the API key or shared secret is empty.',
      args: [],
    );
  }

  /// `Enter the address of your Lidarr server`
  String get enterLidarrAddress {
    return Intl.message(
      'Enter the address of your Lidarr server',
      name: 'enterLidarrAddress',
      desc:
          'Validation error in Lidarr settings when the address is empty. "Lidarr" is a product name.',
      args: [],
    );
  }

  /// `Enter the Lidarr API key`
  String get enterLidarrApiKey {
    return Intl.message(
      'Enter the Lidarr API key',
      name: 'enterLidarrApiKey',
      desc: 'Validation error in Lidarr settings when the API key is empty.',
      args: [],
    );
  }

  /// `Enter the address of your {service} server`
  String enterServiceServerAddress(String service) {
    return Intl.message(
      'Enter the address of your $service server',
      name: 'enterServiceServerAddress',
      desc:
          'Validation error in scrobbling settings when the server address is empty. {service} is a service name such as Koito.',
      args: [service],
    );
  }

  /// `Enter your {service} {kind, select, apiKey{API key} other{user token}}`
  String enterServiceToken(String kind, String service) {
    return Intl.message(
      'Enter your $service ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}',
      name: 'enterServiceToken',
      desc:
          'Validation error in scrobbling settings when the key/token field is empty. {service} is a service name (ListenBrainz, Koito, Rocksky). {kind} is "apiKey" or "userToken" and picks the wording; translate both branches.',
      args: [kind, service],
    );
  }

  /// `Enter the server address.`
  String get enterTheServerAddress {
    return Intl.message(
      'Enter the server address.',
      name: 'enterTheServerAddress',
      desc:
          'Validation error in the server address form when the field is empty.',
      args: [],
    );
  }

  /// `Enter a valid {service} API URL`
  String enterValidServiceApiUrl(String service) {
    return Intl.message(
      'Enter a valid $service API URL',
      name: 'enterValidServiceApiUrl',
      desc:
          'Validation error in scrobbling settings when the API URL is invalid. {service} is a service name.',
      args: [service],
    );
  }

  /// `Enter your server address`
  String get enterYourServerAddress {
    return Intl.message(
      'Enter your server address',
      name: 'enterYourServerAddress',
      desc:
          'Login page error when the user taps Continue with an empty server address.',
      args: [],
    );
  }

  /// `EPs`
  String get eps {
    return Intl.message(
      'EPs',
      name: 'eps',
      desc:
          'Section heading on the artist page for EPs (extended plays, short releases). Keep short.',
      args: [],
    );
  }

  /// `Error: {error}`
  String errorWithDetails(String error) {
    return Intl.message(
      'Error: $error',
      name: 'errorWithDetails',
      desc:
          'Error text on the Downloads page. {error} is the technical error message (usually English).',
      args: [error],
    );
  }

  /// `Exit studio mode`
  String get exitStudioMode {
    return Intl.message(
      'Exit studio mode',
      name: 'exitStudioMode',
      desc:
          'Tooltip on the button that leaves Studio Mode (the full-screen player). Keep short.',
      args: [],
    );
  }

  /// `Expand sidebar`
  String get expandSidebar {
    return Intl.message(
      'Expand sidebar',
      name: 'expandSidebar',
      desc:
          'Tooltip on the button that expands the collapsed desktop navigation sidebar. Keep short.',
      args: [],
    );
  }

  /// `experimental`
  String get experimental {
    return Intl.message(
      'experimental',
      name: 'experimental',
      desc:
          'Small lowercase tag next to a server API choice at login, meaning support for it is experimental. Keep short.',
      args: [],
    );
  }

  /// `Expired`
  String get expired {
    return Intl.message(
      'Expired',
      name: 'expired',
      desc:
          'Field label in the certificate trust dialog: the date the server certificate expired (followed by a date). Keep short.',
      args: [],
    );
  }

  /// `Expires`
  String get expires {
    return Intl.message(
      'Expires',
      name: 'expires',
      desc:
          'Field label in the certificate trust dialog: the date the server certificate expires (followed by a date). Keep short.',
      args: [],
    );
  }

  /// `Show fanart.tv backgrounds on artist pages`
  String get fanartArtistBackgroundsSetting {
    return Intl.message(
      'Show fanart.tv backgrounds on artist pages',
      name: 'fanartArtistBackgroundsSetting',
      desc:
          'Checkbox label in Settings > Integrations: show background images from fanart.tv (an artwork website; keep the name) on artist pages.',
      args: [],
    );
  }

  /// `Both are optional. With a project key JellyBox talks to fanart.tv directly instead of going through Jellybox Link. A personal key from your fanart.tv profile shows new images sooner. Leave both empty to go back to Jellybox Link.`
  String get fanartKeysNote {
    return Intl.message(
      'Both are optional. With a project key JellyBox talks to fanart.tv directly instead of going through Jellybox Link. A personal key from your fanart.tv profile shows new images sooner. Leave both empty to go back to Jellybox Link.',
      name: 'fanartKeysNote',
      desc:
          'Explanation in the fanart.tv keys form. JellyBox, fanart.tv and Jellybox Link are product names.',
      args: [],
    );
  }

  /// `fanart.tv rejected these keys`
  String get fanartRejectedKeys {
    return Intl.message(
      'fanart.tv rejected these keys',
      name: 'fanartRejectedKeys',
      desc:
          'Error when fanart.tv did not accept the entered API keys. "fanart.tv" is a product name; keep lowercase.',
      args: [],
    );
  }

  /// `{fans} fans`
  String fansCount(String fans) {
    return Intl.message(
      '$fans fans',
      name: 'fansCount',
      desc:
          'Fan count of an artist on a catalogue artist page. {fans} is an already formatted number such as "1.2M" or "350K".',
      args: [fans],
    );
  }

  /// `Fast`
  String get fast {
    return Intl.message(
      'Fast',
      name: 'fast',
      desc: 'Animation speed option (Slow / Medium / Fast). Keep short.',
      args: [],
    );
  }

  /// `Favourites`
  String get favourites {
    return Intl.message(
      'Favourites',
      name: 'favourites',
      desc:
          '"Favourites": liked items; home page row title, Android Auto folder and page title. Noun. Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{{count} file} other{{count} files}}`
  String filesCount(int count) {
    return Intl.plural(
      count,
      one: '$count file',
      other: '$count files',
      name: 'filesCount',
      desc:
          'Title of an upload batch of picked files. {count} is the number of files.',
      args: [count],
    );
  }

  /// `{count, plural, one{1 file was not used.} other{{count} files were not used.}}`
  String filesNotUsed(int count) {
    return Intl.plural(
      count,
      one: '1 file was not used.',
      other: '$count files were not used.',
      name: 'filesNotUsed',
      desc:
          'Note under an import: some uploaded files were ignored. {count} is the number of ignored files.',
      args: [count],
    );
  }

  /// `Find in this list`
  String get findInThisList {
    return Intl.message(
      'Find in this list',
      name: 'findInThisList',
      desc: 'Hint of the filter field on a song list.',
      args: [],
    );
  }

  /// `Finish connecting`
  String get finishConnecting {
    return Intl.message(
      'Finish connecting',
      name: 'finishConnecting',
      desc: 'Button that completes a pending Last.fm authorization.',
      args: [],
    );
  }

  /// `Finished listening`
  String get finishedListening {
    return Intl.message(
      'Finished listening',
      name: 'finishedListening',
      desc:
          'Context menu item on a "Jump back in" item that marks it as finished and removes the resume point.',
      args: [],
    );
  }

  /// `Show flipping covers behind the player`
  String get flippingCoversBehindPlayerSetting {
    return Intl.message(
      'Show flipping covers behind the player',
      name: 'flippingCoversBehindPlayerSetting',
      desc:
          'Switch in Settings > Player: show a dimmed wall of album covers, whose tiles flip over one at a time, behind the now playing screen.',
      args: [],
    );
  }

  /// `Floating`
  String get floating {
    return Intl.message(
      'Floating',
      name: 'floating',
      desc:
          'Panel style option in Settings > Interface: panels float with gaps and rounded corners (vs "Hard edges"). Keep short.',
      args: [],
    );
  }

  /// `Flow tuning`
  String get flowTuning {
    return Intl.message(
      'Flow tuning',
      name: 'flowTuning',
      desc:
          'Tooltip on the button in Studio Mode that opens the panel for tuning the animated "flow" background. Keep short.',
      args: [],
    );
  }

  /// `Fluid`
  String get fluid {
    return Intl.message(
      'Fluid',
      name: 'fluid',
      desc:
          'Name of one animated background style for Studio Mode (full-screen player), in a dropdown. Keep short.',
      args: [],
    );
  }

  /// `Forget`
  String get forget {
    return Intl.message(
      'Forget',
      name: 'forget',
      desc: 'Action that removes a manually added device. Keep short.',
      args: [],
    );
  }

  /// `Forget device`
  String get forgetDevice {
    return Intl.message(
      'Forget device',
      name: 'forgetDevice',
      desc: 'Accessibility label of the forget action on a device row.',
      args: [],
    );
  }

  /// `Forget mixes, restart to re-sync (debug)`
  String get forgetMixesDebug {
    return Intl.message(
      'Forget mixes, restart to re-sync (debug)',
      name: 'forgetMixesDebug',
      desc:
          'Developer-only tooltip on the home page (debug builds): delete stored daily mixes; restart to sync them again.',
      args: [],
    );
  }

  /// `Forgot password?`
  String get forgotPassword {
    return Intl.message(
      'Forgot password?',
      name: 'forgotPassword',
      desc:
          'Button in the Jellybox Link sign-in form for resetting the password. Keep short.',
      args: [],
    );
  }

  /// `Format`
  String get format {
    return Intl.message(
      'Format',
      name: 'format',
      desc:
          'Field name in the smart playlist rule editor and sort menu. "Format" means the audio file format/codec.',
      args: [],
    );
  }

  /// `Found on MusicBrainz`
  String get foundOnMusicBrainz {
    return Intl.message(
      'Found on MusicBrainz',
      name: 'foundOnMusicBrainz',
      desc:
          'Match status of an imported album: an exact match was found in the MusicBrainz database.',
      args: [],
    );
  }

  /// `Frequently played`
  String get frequentlyPlayed {
    return Intl.message(
      'Frequently played',
      name: 'frequentlyPlayed',
      desc:
          'Home page row title for albums the user plays most often. Keep short.',
      args: [],
    );
  }

  /// `From {source}`
  String fromSource(String source) {
    return Intl.message(
      'From $source',
      name: 'fromSource',
      desc:
          'Tooltip/caption telling which music catalog an album came from. {source} is the catalog service name.',
      args: [source],
    );
  }

  /// `General`
  String get general {
    return Intl.message(
      'General',
      name: 'general',
      desc: 'Title of the General section in Settings. Keep short.',
      args: [],
    );
  }

  /// `Language, DLNA devices`
  String get generalSettingsSummary {
    return Intl.message(
      'Language, DLNA devices',
      name: 'generalSettingsSummary',
      desc:
          'Short summary line under the General entry in the Settings list (mobile): it contains DLNA device options. DLNA is a technical standard; keep it.',
      args: [],
    );
  }

  /// `Language, closing the window, DLNA devices`
  String get generalSettingsSummaryWithWindow {
    return Intl.message(
      'Language, closing the window, DLNA devices',
      name: 'generalSettingsSummaryWithWindow',
      desc:
          'Short summary line under the General entry in the Settings list on desktop: window close behaviour and DLNA devices.',
      args: [],
    );
  }

  /// `Generate mood covers`
  String get generateMoodCovers {
    return Intl.message(
      'Generate mood covers',
      name: 'generateMoodCovers',
      desc:
          'Checkbox label in Settings > Home: draw a cover with the mood\'s name for every mood playlist that has no custom cover.',
      args: [],
    );
  }

  /// `Genre`
  String get genre {
    return Intl.message(
      'Genre',
      name: 'genre',
      desc: 'Field name in the smart playlist rule editor and sort menu.',
      args: [],
    );
  }

  /// `Genre mix`
  String get genreMix {
    return Intl.message(
      'Genre mix',
      name: 'genreMix',
      desc: 'Menu entry that starts a mix from the genre of the current song.',
      args: [],
    );
  }

  /// `Genres`
  String get genres {
    return Intl.message(
      'Genres',
      name: 'genres',
      desc: '"Genres": browse tab and search category. Keep short.',
      args: [],
    );
  }

  /// `Get a code`
  String get getACode {
    return Intl.message(
      'Get a code',
      name: 'getACode',
      desc:
          'Login page button for Quick Connect sign-in: requests a code to approve in another app. Short button label.',
      args: [],
    );
  }

  /// `Get keys on fanart.tv`
  String get getKeysOnFanart {
    return Intl.message(
      'Get keys on fanart.tv',
      name: 'getKeysOnFanart',
      desc: 'Button that opens the fanart.tv page where users get API keys.',
      args: [],
    );
  }

  /// `Get your token from listenbrainz.org`
  String get getTokenFromListenBrainz {
    return Intl.message(
      'Get your token from listenbrainz.org',
      name: 'getTokenFromListenBrainz',
      desc:
          'Link text in the ListenBrainz connect form that opens the page with the user\'s token. listenbrainz.org is a website address; do not translate it.',
      args: [],
    );
  }

  /// `Get your token`
  String get getYourToken {
    return Intl.message(
      'Get your token',
      name: 'getYourToken',
      desc: 'Link that opens the page where a scrobbling token is issued.',
      args: [],
    );
  }

  /// `{count} GB`
  String gigabytesLabel(int count) {
    return Intl.message(
      '$count GB',
      name: 'gigabytesLabel',
      desc:
          'Size option such as cache limit. {count} is a number of gigabytes. Use your language\'s abbreviation for GB.',
      args: [count],
    );
  }

  /// `Go offline`
  String get goOffline {
    return Intl.message(
      'Go offline',
      name: 'goOffline',
      desc:
          'Tooltip on the offline toggle button; turns on offline mode (only downloads are used).',
      args: [],
    );
  }

  /// `Go online`
  String get goOnline {
    return Intl.message(
      'Go online',
      name: 'goOnline',
      desc: 'Menu entry that leaves manual offline mode.',
      args: [],
    );
  }

  /// `Go to album`
  String get goToAlbum {
    return Intl.message(
      'Go to album',
      name: 'goToAlbum',
      desc:
          'Context menu action on a song that opens its album page. Keep short.',
      args: [],
    );
  }

  /// `Go to artist`
  String get goToArtist {
    return Intl.message(
      'Go to artist',
      name: 'goToArtist',
      desc: 'Context menu action that opens the artist page. Keep short.',
      args: [],
    );
  }

  /// `Got it`
  String get gotIt {
    return Intl.message(
      'Got it',
      name: 'gotIt',
      desc:
          'Button that closes the continuity intro dialog after reading it. Keep short.',
      args: [],
    );
  }

  /// `Group volume`
  String get groupVolume {
    return Intl.message(
      'Group volume',
      name: 'groupVolume',
      desc:
          'Cast picker: caption above the volume slider that controls a whole group of speakers.',
      args: [],
    );
  }

  /// `Hard`
  String get hard {
    return Intl.message(
      'Hard',
      name: 'hard',
      desc:
          'Lyrics background blur option (Disabled / Medium / Hard), meaning strong blur. Keep short.',
      args: [],
    );
  }

  /// `Hard edges`
  String get hardEdges {
    return Intl.message(
      'Hard edges',
      name: 'hardEdges',
      desc:
          'Panel style option in Settings > Interface: panels sit edge to edge without gaps or rounded corners. Keep short.',
      args: [],
    );
  }

  /// `Hide titles on tiles with a custom cover`
  String get hideTitlesOnCustomCovers {
    return Intl.message(
      'Hide titles on tiles with a custom cover',
      name: 'hideTitlesOnCustomCovers',
      desc:
          'Setting: tiles of playlists that have their own cover image show only the cover, without the name over it.',
      args: [],
    );
  }

  /// `History`
  String get history {
    return Intl.message(
      'History',
      name: 'history',
      desc:
          'Title of the tab that lists what was played recently and most often.',
      args: [],
    );
  }

  /// `Hide continuity from cast selector`
  String get hideContinuityInCastPickerSetting {
    return Intl.message(
      'Hide continuity from cast selector',
      name: 'hideContinuityInCastPickerSetting',
      desc:
          'Checkbox label in Settings > Connection: do not list the user\'s other continuity devices in the cast/output device picker.',
      args: [],
    );
  }

  /// `Hide favourites`
  String get hideFavourites {
    return Intl.message(
      'Hide favourites',
      name: 'hideFavourites',
      desc:
          'Checkbox label in Settings > Home: hide the Favourites row on the home page.',
      args: [],
    );
  }

  /// `Hide live cover`
  String get hideLiveCover {
    return Intl.message(
      'Hide live cover',
      name: 'hideLiveCover',
      desc:
          'Context menu item that hides the animated (video) album cover for this album.',
      args: [],
    );
  }

  /// `Hide lyrics`
  String get hideLyrics {
    return Intl.message(
      'Hide lyrics',
      name: 'hideLyrics',
      desc:
          'Tooltip on the lyrics button in the player when lyrics are showing. Verb. Keep short.',
      args: [],
    );
  }

  /// `Hide lyrics and queue`
  String get hideLyricsAndQueue {
    return Intl.message(
      'Hide lyrics and queue',
      name: 'hideLyricsAndQueue',
      desc: 'Accessibility label of the side panel toggle on now playing.',
      args: [],
    );
  }

  /// `Hide queue`
  String get hideQueue {
    return Intl.message(
      'Hide queue',
      name: 'hideQueue',
      desc:
          'Tooltip on the queue button in the player when the queue is showing. Verb. Keep short.',
      args: [],
    );
  }

  /// `Hide recent releases`
  String get hideRecentReleases {
    return Intl.message(
      'Hide recent releases',
      name: 'hideRecentReleases',
      desc:
          'Checkbox label in Settings > Home: hide the recent releases row on the home page.',
      args: [],
    );
  }

  /// `Hide recently played`
  String get hideRecentlyPlayed {
    return Intl.message(
      'Hide recently played',
      name: 'hideRecentlyPlayed',
      desc:
          'Checkbox label in Settings > Home: hide the recently played row on the home page.',
      args: [],
    );
  }

  /// `Hide song ratings`
  String get hideSongRatings {
    return Intl.message(
      'Hide song ratings',
      name: 'hideSongRatings',
      desc:
          'Checkbox label in Settings > Interface: hide the star ratings in song lists.',
      args: [],
    );
  }

  /// `Hide to tray`
  String get hideToTray {
    return Intl.message(
      'Hide to tray',
      name: 'hideToTray',
      desc:
          'Desktop window close-button option: hide the window and keep an icon in the system tray / menu bar. Keep short.',
      args: [],
    );
  }

  /// `Highest first`
  String get highestFirst {
    return Intl.message(
      'Highest first',
      name: 'highestFirst',
      desc: 'Sort direction choice in the smart playlist editor (descending).',
      args: [],
    );
  }

  /// `Home`
  String get home {
    return Intl.message(
      'Home',
      name: 'home',
      desc:
          '"Home": the home page in the main navigation, Settings section about the home page, and the CarPlay/Android Auto tab. Noun. Keep short.',
      args: [],
    );
  }

  /// `Home address`
  String get homeAddress {
    return Intl.message(
      'Home address',
      name: 'homeAddress',
      desc:
          'Title of the form for editing the server\'s main (home) address. Keep short.',
      args: [],
    );
  }

  /// `The main address of this server. Change it when the server moved to a new IP or domain; you stay signed in.`
  String get homeAddressDescription {
    return Intl.message(
      'The main address of this server. Change it when the server moved to a new IP or domain; you stay signed in.',
      name: 'homeAddressDescription',
      desc:
          'Explanation in the home address form: the main server address; change it if the server moved, you stay signed in.',
      args: [],
    );
  }

  /// `Home Page`
  String get homePage {
    return Intl.message(
      'Home Page',
      name: 'homePage',
      desc:
          'Unused. "Home Page" as a name of the start page (e.g. an option of the default start page setting). Keep short.',
      args: [],
    );
  }

  /// `Home page refreshed`
  String get homePageRefreshed {
    return Intl.message(
      'Home page refreshed',
      name: 'homePageRefreshed',
      desc:
          'Snackbar after the user manually refreshed the home page content in Settings > Connection.',
      args: [],
    );
  }

  /// `Rows and pins on the home page`
  String get homeSettingsSummary {
    return Intl.message(
      'Rows and pins on the home page',
      name: 'homeSettingsSummary',
      desc: 'Short summary line under the Home entry in the Settings list.',
      args: [],
    );
  }

  /// `Hour`
  String get hour {
    return Intl.message(
      'Hour',
      name: 'hour',
      desc:
          'Label of a slider in the sleep timer dialog that picks the hour of the time when playback stops. Keep short.',
      args: [],
    );
  }

  /// `{count} h ago`
  String hoursAgo(int count) {
    return Intl.message(
      '$count h ago',
      name: 'hoursAgo',
      desc:
          'Smart playlist bar: how long ago the songs were recalculated. {count} is the number of hours (1-23); "h" abbreviates hours.',
      args: [count],
    );
  }

  /// `{hours} h {minutes} min`
  String hoursMinutesShort(int hours, int minutes) {
    return Intl.message(
      '$hours h $minutes min',
      name: 'hoursMinutesShort',
      desc:
          'Album length on the artist page, for example "1 h 12 min". {hours} is hours, {minutes} is the remaining minutes.',
      args: [hours, minutes],
    );
  }

  /// `{hours} h`
  String hoursShort(int hours) {
    return Intl.message(
      '$hours h',
      name: 'hoursShort',
      desc:
          'Album length on the artist page when it is a whole number of hours. {hours} is the number of hours; "h" is the abbreviation for hours.',
      args: [hours],
    );
  }

  /// `Image cache cleared`
  String get imageCacheCleared {
    return Intl.message(
      'Image cache cleared',
      name: 'imageCacheCleared',
      desc:
          'Snackbar after the image cache was cleared in Settings > Connection.',
      args: [],
    );
  }

  /// `Import`
  String get import {
    return Intl.message(
      'Import',
      name: 'import',
      desc:
          'Title of the panel / button that uploads music to the server through the JellyBox Companion plugin.',
      args: [],
    );
  }

  /// `Import will start after you link to companion plugin`
  String get importStartsAfterPairing {
    return Intl.message(
      'Import will start after you link to companion plugin',
      name: 'importStartsAfterPairing',
      desc:
          'Note in the pairing form when files were dropped before the app was paired with the companion plugin.',
      args: [],
    );
  }

  /// `Imports`
  String get imports {
    return Intl.message(
      'Imports',
      name: 'imports',
      desc:
          'Button that opens the list of uploads sent to the companion plugin.',
      args: [],
    );
  }

  /// `In Lidarr, not monitored`
  String get inLidarrNotMonitored {
    return Intl.message(
      'In Lidarr, not monitored',
      name: 'inLidarrNotMonitored',
      desc:
          'Button label on an album page: the album exists in Lidarr but Lidarr is not set to download it.',
      args: [],
    );
  }

  /// `{count, plural, one{in 1 minute} other{in {count} minutes}}`
  String inMinutesCount(int count) {
    return Intl.plural(
      count,
      one: 'in 1 minute',
      other: 'in $count minutes',
      name: 'inMinutesCount',
      desc: 'Sleep timer option. {count} is the number of minutes.',
      args: [count],
    );
  }

  /// `In {name}`
  String inNamed(String name) {
    return Intl.message(
      'In $name',
      name: 'inNamed',
      desc:
          'Caption after a size figure. {name} is a downloads tab name such as Albums.',
      args: [name],
    );
  }

  /// `In {name} on this device`
  String inNamedOnThisDevice(String name) {
    return Intl.message(
      'In $name on this device',
      name: 'inNamedOnThisDevice',
      desc:
          'Caption after a size figure. {name} is a downloads tab name such as Albums.',
      args: [name],
    );
  }

  /// `In use`
  String get inUse {
    return Intl.message(
      'In use',
      name: 'inUse',
      desc: 'Marker beside the server address that is currently used.',
      args: [],
    );
  }

  /// `In your library`
  String get inYourLibrary {
    return Intl.message(
      'In your library',
      name: 'inYourLibrary',
      desc:
          'Small subtitle under a similar artist that the user already has in their library.',
      args: [],
    );
  }

  /// `Infinite`
  String get infinite {
    return Intl.message(
      'Infinite',
      name: 'infinite',
      desc:
          'Option for how long a pin stays on the home page: forever (never expires). Keep short.',
      args: [],
    );
  }

  /// `Infinite floating`
  String get infiniteFloating {
    return Intl.message(
      'Infinite floating',
      name: 'infiniteFloating',
      desc:
          'Panel style option in Settings > Interface: floating panels with unlimited/continuous rounding. Keep short.',
      args: [],
    );
  }

  /// `Infinite playback`
  String get infinitePlayback {
    return Intl.message(
      'Infinite playback',
      name: 'infinitePlayback',
      desc:
          'Checkbox label in Settings > Player, and label in the queue: keep adding similar songs when the queue runs out. Keep short.',
      args: [],
    );
  }

  /// `When the queue is about to end, adds songs similar to what you have been playing. Paused while repeat is on.`
  String get infinitePlaybackNote {
    return Intl.message(
      'When the queue is about to end, adds songs similar to what you have been playing. Paused while repeat is on.',
      name: 'infinitePlaybackNote',
      desc:
          'Help note under the Infinite playback setting explaining how it works.',
      args: [],
    );
  }

  /// `Instant mix`
  String get instantMix {
    return Intl.message(
      'Instant mix',
      name: 'instantMix',
      desc:
          'Android Auto player button that starts a mix of songs similar to the current one. Keep short.',
      args: [],
    );
  }

  /// `Integrations`
  String get integrations {
    return Intl.message(
      'Integrations',
      name: 'integrations',
      desc:
          'Title of the Integrations section in Settings (scrobbling, Discord, artwork, Lidarr). Keep short.',
      args: [],
    );
  }

  /// `Scrobbling, artwork, Lidarr, Companion`
  String get integrationsSettingsSummary {
    return Intl.message(
      'Scrobbling, artwork, Lidarr, Companion',
      name: 'integrationsSettingsSummary',
      desc:
          'Short summary line under the Integrations entry in the Settings list. Lidarr and Companion are product names.',
      args: [],
    );
  }

  /// `Start page, browse lists, colours`
  String get interfaceSettingsSummary {
    return Intl.message(
      'Start page, browse lists, colours',
      name: 'interfaceSettingsSummary',
      desc:
          'Short summary line under the Interface entry in the Settings list.',
      args: [],
    );
  }

  /// `Interface`
  String get interfaceTitle {
    return Intl.message(
      'Interface',
      name: 'interfaceTitle',
      desc:
          'Title of the Interface (appearance) section in Settings. Keep short.',
      args: [],
    );
  }

  /// `Internal storage`
  String get internalStorage {
    return Intl.message(
      'Internal storage',
      name: 'internalStorage',
      desc:
          'Option of the Download to setting (Android): the phone\'s internal storage, as opposed to an SD card.',
      args: [],
    );
  }

  /// `The server did not accept this API key.`
  String get invalidApiKey {
    return Intl.message(
      'The server did not accept this API key.',
      name: 'invalidApiKey',
      desc: 'Login error: the server rejected the API key the user entered.',
      args: [],
    );
  }

  /// `Incorrect login or password`
  String get invalidCredentials {
    return Intl.message(
      'Incorrect login or password',
      name: 'invalidCredentials',
      desc: 'Login error: the user name or password is wrong.',
      args: [],
    );
  }

  /// `Is public`
  String get isPublic {
    return Intl.message(
      'Is public',
      name: 'isPublic',
      desc:
          'Checkbox in the Create playlist form: make the playlist visible to other users of the server. Keep short.',
      args: [],
    );
  }

  /// `Issued by`
  String get issuedBy {
    return Intl.message(
      'Issued by',
      name: 'issuedBy',
      desc:
          'Field label in the certificate trust dialog: the organisation that issued the server certificate. Keep short.',
      args: [],
    );
  }

  /// `Issued to`
  String get issuedTo {
    return Intl.message(
      'Issued to',
      name: 'issuedTo',
      desc:
          'Field label in the certificate trust dialog: the domain/name the certificate was issued for. Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{{count} item} other{{count} items}}`
  String itemsCount(int count) {
    return Intl.plural(
      count,
      one: '$count item',
      other: '$count items',
      name: 'itemsCount',
      desc:
          'Title of an upload batch made of several dropped files/folders. {count} is the number of items.',
      args: [count],
    );
  }

  /// `JellyBox can't connect to your server`
  String get jellyboxCantConnect {
    return Intl.message(
      'JellyBox can\'t connect to your server',
      name: 'jellyboxCantConnect',
      desc:
          'Title of the placeholder item in Android Auto when the app cannot reach the server. JellyBox is the app name; do not translate it.',
      args: [],
    );
  }

  /// `Jellybox Link not connected`
  String get jellyboxLinkNotConnected {
    return Intl.message(
      'Jellybox Link not connected',
      name: 'jellyboxLinkNotConnected',
      desc:
          'Row title in the TV "Play on" dialog when Jellybox Link is not set up. "Jellybox Link" is a product name.',
      args: [],
    );
  }

  /// `JellyBox log`
  String get jellyboxLogSubject {
    return Intl.message(
      'JellyBox log',
      name: 'jellyboxLogSubject',
      desc:
          'Subject line used when sharing the app log file (for example by email). JellyBox is the app name.',
      args: [],
    );
  }

  /// `JellyBox will reconnect when your server is reachable.`
  String get jellyboxWillReconnect {
    return Intl.message(
      'JellyBox will reconnect when your server is reachable.',
      name: 'jellyboxWillReconnect',
      desc: 'Text under "You\'re offline" on the TV offline screen.',
      args: [],
    );
  }

  /// `Join`
  String get join {
    return Intl.message(
      'Join',
      name: 'join',
      desc: 'Action that adds a speaker to a group. Keep short.',
      args: [],
    );
  }

  /// `Join Discord`
  String get joinDiscord {
    return Intl.message(
      'Join Discord',
      name: 'joinDiscord',
      desc:
          'Entry title in Settings > Support that opens the community Discord server. Keep short.',
      args: [],
    );
  }

  /// `Chat with the me (Alex, the developer) and other users`
  String get joinDiscordSubtitle {
    return Intl.message(
      'Chat with the me (Alex, the developer) and other users',
      name: 'joinDiscordSubtitle',
      desc:
          'Subtitle under Join Discord in Settings > Support; the developer (Alex) speaks in first person.',
      args: [],
    );
  }

  /// `Join group`
  String get joinGroup {
    return Intl.message(
      'Join group',
      name: 'joinGroup',
      desc:
          'Tooltip on a speaker in the output device picker; adds the speaker to the current speaker group.',
      args: [],
    );
  }

  /// `Jump back in`
  String get jumpBackIn {
    return Intl.message(
      'Jump back in',
      name: 'jumpBackIn',
      desc:
          'Home page section title listing albums and playlists the user can resume where they left off.',
      args: [],
    );
  }

  /// `Jump to a letter`
  String get jumpToALetter {
    return Intl.message(
      'Jump to a letter',
      name: 'jumpToALetter',
      desc: 'Accessibility label of the button that opens the A–Z index.',
      args: [],
    );
  }

  /// `Jump to {letter}`
  String jumpToLetter(String letter) {
    return Intl.message(
      'Jump to $letter',
      name: 'jumpToLetter',
      desc:
          'Accessibility label of a letter in the A–Z index. {letter} is the letter.',
      args: [letter],
    );
  }

  /// `{kbps} kbps`
  String kbpsLabel(int kbps) {
    return Intl.message(
      '$kbps kbps',
      name: 'kbpsLabel',
      desc:
          'Streaming/download quality option. {kbps} is a bitrate number in kilobits per second, e.g. 320.',
      args: [kbps],
    );
  }

  /// `Keep download`
  String get keepDownload {
    return Intl.message(
      'Keep download',
      name: 'keepDownload',
      desc:
          'Button in the \'Keep the download?\' dialog that keeps the downloaded songs (keep short).',
      args: [],
    );
  }

  /// `"On opening" playlists change on every open, so their downloads can't be updated. You can keep the songs of "{name}" that are on this device now, or remove them.`
  String keepOnOpeningDownloadNote(String name) {
    return Intl.message(
      '"On opening" playlists change on every open, so their downloads can\'t be updated. You can keep the songs of "$name" that are on this device now, or remove them.',
      name: 'keepOnOpeningDownloadNote',
      desc:
          'Body of the \'Keep the download?\' dialog. "On opening" is the name of a smart playlist refresh option; translate it the same way. {name} is the playlist name.',
      args: [name],
    );
  }

  /// `Keep the download?`
  String get keepTheDownloadQuestion {
    return Intl.message(
      'Keep the download?',
      name: 'keepTheDownloadQuestion',
      desc:
          'Title of the dialog shown when a downloaded smart playlist is switched to refresh \'On opening\'.',
      args: [],
    );
  }

  /// `Keep the screen on`
  String get keepTheScreenOn {
    return Intl.message(
      'Keep the screen on',
      name: 'keepTheScreenOn',
      desc:
          'Dropdown label in Settings > Player (landscape player): keep the screen from turning off (never / while charging / always).',
      args: [],
    );
  }

  /// `Create an API key in Koito under Settings → API Keys and paste it here.`
  String get koitoApiKeyIntro {
    return Intl.message(
      'Create an API key in Koito under Settings → API Keys and paste it here.',
      name: 'koitoApiKeyIntro',
      desc:
          'Instructions in the Koito scrobbling connect form. Koito is a self-hosted scrobbling server (product name); "Settings → API Keys" names Koito\'s own menu, which is in English.',
      args: [],
    );
  }

  /// `Landscape player`
  String get landscapePlayer {
    return Intl.message(
      'Landscape player',
      name: 'landscapePlayer',
      desc:
          'Group header in Settings > Player (phones) above options for the landscape (rotated) full-screen player. Keep short.',
      args: [],
    );
  }

  /// `Language`
  String get language {
    return Intl.message(
      'Language',
      name: 'language',
      desc:
          'Dropdown label in Settings > Interface for choosing the app language. Keep short.',
      args: [],
    );
  }

  /// `Larger lyrics`
  String get largerLyrics {
    return Intl.message(
      'Larger lyrics',
      name: 'largerLyrics',
      desc: 'Accessibility label of the lyrics text size toggle.',
      args: [],
    );
  }

  /// `Last day of {year}`
  String lastDayOfYear(int year) {
    return Intl.message(
      'Last day of $year',
      name: 'lastDayOfYear',
      desc:
          'Title of a seasonal greeting card shown on the home page on 31 December. {year} is the year, e.g. 2026.',
      args: [year],
    );
  }

  /// `The Last.fm authorization expired. Start again.`
  String get lastFmAuthorizationExpired {
    return Intl.message(
      'The Last.fm authorization expired. Start again.',
      name: 'lastFmAuthorizationExpired',
      desc: 'Error when the Last.fm authorization token expired.',
      args: [],
    );
  }

  /// `Allow JellyBox on the Last.fm page that opened, then come back and press Done.`
  String get lastFmAuthorizingNote {
    return Intl.message(
      'Allow JellyBox on the Last.fm page that opened, then come back and press Done.',
      name: 'lastFmAuthorizingNote',
      desc:
          'Instruction in the Connect Last.fm form while the browser is open for authorisation. \'Done\' must match the translation of the Done button.',
      args: [],
    );
  }

  /// `Enter the API key and shared secret of your Last.fm API account. When creating it, leave the callback URL and application homepage empty. JellyBox then opens last.fm so you can allow it to scrobble.`
  String get lastFmConnectNote {
    return Intl.message(
      'Enter the API key and shared secret of your Last.fm API account. When creating it, leave the callback URL and application homepage empty. JellyBox then opens last.fm so you can allow it to scrobble.',
      name: 'lastFmConnectNote',
      desc:
          'Instructions in the Connect Last.fm form. \'callback URL\' and \'application homepage\' are field names on the Last.fm website, keep them recognisable.',
      args: [],
    );
  }

  /// `Last.fm has not allowed access yet. Finish in your browser, then press Done again.`
  String get lastFmNotAllowedYet {
    return Intl.message(
      'Last.fm has not allowed access yet. Finish in your browser, then press Done again.',
      name: 'lastFmNotAllowedYet',
      desc:
          'Shown when the Last.fm authorization was not completed in the browser yet. "Done" must match the Done button label.',
      args: [],
    );
  }

  /// `Last.fm refused the connection: {error}`
  String lastFmRefusedConnection(String error) {
    return Intl.message(
      'Last.fm refused the connection: $error',
      name: 'lastFmRefusedConnection',
      desc:
          'Error when Last.fm refused to create a session. {error} is the message from Last.fm.',
      args: [error],
    );
  }

  /// `Last.fm refused the request: {error}`
  String lastFmRefusedRequest(String error) {
    return Intl.message(
      'Last.fm refused the request: $error',
      name: 'lastFmRefusedRequest',
      desc:
          'Error when Last.fm refused a request. {error} is the message from Last.fm.',
      args: [error],
    );
  }

  /// `Last.fm did not accept this API key and secret`
  String get lastFmRejectedKeyAndSecret {
    return Intl.message(
      'Last.fm did not accept this API key and secret',
      name: 'lastFmRejectedKeyAndSecret',
      desc:
          'Error when Last.fm rejected the entered API key and shared secret.',
      args: [],
    );
  }

  /// `Last.fm rejected the saved session. Connect again.`
  String get lastFmRejectedSession {
    return Intl.message(
      'Last.fm rejected the saved session. Connect again.',
      name: 'lastFmRejectedSession',
      desc:
          'Error when Last.fm no longer accepts the stored session; the user must reconnect.',
      args: [],
    );
  }

  /// `Waiting for you to allow JellyBox on Last.fm.`
  String get lastFmWaitingForAllow {
    return Intl.message(
      'Waiting for you to allow JellyBox on Last.fm.',
      name: 'lastFmWaitingForAllow',
      desc:
          'Status while Last.fm authorization is pending. Last.fm and JellyBox are product names.',
      args: [],
    );
  }

  /// `Last played`
  String get lastPlayed {
    return Intl.message(
      'Last played',
      name: 'lastPlayed',
      desc: 'Field name in the smart playlist rule editor and sort menu.',
      args: [],
    );
  }

  /// `Layout`
  String get layout {
    return Intl.message(
      'Layout',
      name: 'layout',
      desc:
          'Label of a dropdown in Settings > Player that picks between two visual arrangements of the now playing screen. Keep short.',
      args: [],
    );
  }

  /// `Leave`
  String get leave {
    return Intl.message(
      'Leave',
      name: 'leave',
      desc: 'Action that removes a speaker from a group. Keep short.',
      args: [],
    );
  }

  /// `Leave group`
  String get leaveGroup {
    return Intl.message(
      'Leave group',
      name: 'leaveGroup',
      desc:
          'Tooltip on a speaker in the output device picker; removes the speaker from the current speaker group.',
      args: [],
    );
  }

  /// `Leave offline mode`
  String get leaveOfflineMode {
    return Intl.message(
      'Leave offline mode',
      name: 'leaveOfflineMode',
      desc: 'Tooltip on the offline toggle button while offline mode is on.',
      args: [],
    );
  }

  /// `Left`
  String get left {
    return Intl.message(
      'Left',
      name: 'left',
      desc: 'Lyrics text alignment option (Left / Middle / Right). Keep short.',
      args: [],
    );
  }

  /// `Left side`
  String get leftSide {
    return Intl.message(
      'Left side',
      name: 'leftSide',
      desc:
          'Studio Mode lyrics placement option: show lyrics on the left side of the screen. Keep short.',
      args: [],
    );
  }

  /// `Length`
  String get length {
    return Intl.message(
      'Length',
      name: 'length',
      desc:
          'Field name in the smart playlist rule editor and sort menu. "Length" means the song duration.',
      args: [],
    );
  }

  /// `Show A–Z index on browse lists sorted by name`
  String get letterRulerSetting {
    return Intl.message(
      'Show A–Z index on browse lists sorted by name',
      name: 'letterRulerSetting',
      desc:
          'Checkbox label in Settings > Interface: show an A–Z letter index for quick jumping on browse lists sorted by name.',
      args: [],
    );
  }

  /// `Libraries`
  String get libraries {
    return Intl.message(
      'Libraries',
      name: 'libraries',
      desc:
          'Group header in Settings > Servers above library selection options. A library is a music collection on the server. Keep short.',
      args: [],
    );
  }

  /// `Could not load your libraries.`
  String get librariesLoadFailed {
    return Intl.message(
      'Could not load your libraries.',
      name: 'librariesLoadFailed',
      desc:
          'Error on the library page when the list of server libraries failed to load.',
      args: [],
    );
  }

  /// `You're offline, so your libraries can't be loaded.`
  String get librariesOfflineMessage {
    return Intl.message(
      'You\'re offline, so your libraries can\'t be loaded.',
      name: 'librariesOfflineMessage',
      desc:
          'Notice on the library page when the device is offline and libraries cannot load.',
      args: [],
    );
  }

  /// `Library`
  String get library {
    return Intl.message(
      'Library',
      name: 'library',
      desc:
          '"Library" folder title in Android Auto (browse the music collection). Noun. Keep short.',
      args: [],
    );
  }

  /// `Library: {name}`
  String libraryNamed(String name) {
    return Intl.message(
      'Library: $name',
      name: 'libraryNamed',
      desc:
          'Menu entry that shows the current library and opens the library picker. {name} is the library name.',
      args: [name],
    );
  }

  /// `Lidarr added "{title}"`
  String lidarrAddedTitle(String title) {
    return Intl.message(
      'Lidarr added "$title"',
      name: 'lidarrAddedTitle',
      desc:
          'Status line: Lidarr finished downloading. {title} is the album or artist name.',
      args: [title],
    );
  }

  /// `Adding {percent}%`
  String lidarrAddingPercent(int percent) {
    return Intl.message(
      'Adding $percent%',
      name: 'lidarrAddingPercent',
      desc:
          'Button label while Lidarr downloads an album. {percent} is the download progress from 0 to 100.',
      args: [percent],
    );
  }

  /// `Lidarr adds "{title}" at {percent}%`
  String lidarrAddsTitleAt(String title, int percent) {
    return Intl.message(
      'Lidarr adds "$title" at $percent%',
      name: 'lidarrAddsTitleAt',
      desc:
          'Status line while Lidarr downloads. {title} is the album name, {percent} the progress 0-100.',
      args: [title, percent],
    );
  }

  /// `The API key is under Settings > General in Lidarr.`
  String get lidarrApiKeyNote {
    return Intl.message(
      'The API key is under Settings > General in Lidarr.',
      name: 'lidarrApiKeyNote',
      desc:
          'Hint in the Connect Lidarr form. \'Settings > General\' is the menu path in Lidarr\'s own web UI.',
      args: [],
    );
  }

  /// `Lidarr could not find "{title}".`
  String lidarrCouldNotFind(String title) {
    return Intl.message(
      'Lidarr could not find "$title".',
      name: 'lidarrCouldNotFind',
      desc:
          'Shown when Lidarr\'s search found no match. {title} is the album or artist name.',
      args: [title],
    );
  }

  /// `Lidarr found these, pick the right one:`
  String get lidarrFoundPickOne {
    return Intl.message(
      'Lidarr found these, pick the right one:',
      name: 'lidarrFoundPickOne',
      desc:
          'Heading above a list of possible Lidarr matches the user chooses from.',
      args: [],
    );
  }

  /// `Lidarr has "{title}" but does not monitor it`
  String lidarrHasTitleNotMonitored(String title) {
    return Intl.message(
      'Lidarr has "$title" but does not monitor it',
      name: 'lidarrHasTitleNotMonitored',
      desc:
          'Status line: the item exists in Lidarr but is not monitored. {title} is the album or artist name.',
      args: [title],
    );
  }

  /// `Hide "Add to Lidarr"`
  String get lidarrHideAddButtonSetting {
    return Intl.message(
      'Hide "Add to Lidarr"',
      name: 'lidarrHideAddButtonSetting',
      desc:
          'Checkbox label in Settings > Integrations: hide the "Add to Lidarr" button. Lidarr is a product name (music collection manager); keep it.',
      args: [],
    );
  }

  /// `Lidarr is searching for "{title}"`
  String lidarrIsSearchingFor(String title) {
    return Intl.message(
      'Lidarr is searching for "$title"',
      name: 'lidarrIsSearchingFor',
      desc:
          'Snackbar after asking Lidarr to search again. {title} is an album or artist name.',
      args: [title],
    );
  }

  /// `Metadata: {profile}`
  String lidarrMetadataValue(String profile) {
    return Intl.message(
      'Metadata: $profile',
      name: 'lidarrMetadataValue',
      desc:
          'Part of a \' · \'-separated summary line. {profile} is the Lidarr metadata profile name, or \'?\'.',
      args: [profile],
    );
  }

  /// `Monitored`
  String get lidarrMonitored {
    return Intl.message(
      'Monitored',
      name: 'lidarrMonitored',
      desc:
          'Button label: Lidarr is monitoring (waiting to download) this album. Keep short.',
      args: [],
    );
  }

  /// `Lidarr monitors "{title}"`
  String lidarrMonitorsTitle(String title) {
    return Intl.message(
      'Lidarr monitors "$title"',
      name: 'lidarrMonitorsTitle',
      desc:
          'Status line: Lidarr monitors this album. {title} is the album or artist name.',
      args: [title],
    );
  }

  /// `Lidarr is not connected`
  String get lidarrNotConnected {
    return Intl.message(
      'Lidarr is not connected',
      name: 'lidarrNotConnected',
      desc: 'Error when adding music to Lidarr while Lidarr is not set up.',
      args: [],
    );
  }

  /// `Lidarr now monitors "{title}"`
  String lidarrNowMonitors(String title) {
    return Intl.message(
      'Lidarr now monitors "$title"',
      name: 'lidarrNowMonitors',
      desc:
          'Snackbar after asking Lidarr to monitor (download) an album. {title} is the album or artist name.',
      args: [title],
    );
  }

  /// `Quality: {profile}`
  String lidarrQualityValue(String profile) {
    return Intl.message(
      'Quality: $profile',
      name: 'lidarrQualityValue',
      desc:
          'Part of a \' · \'-separated summary line. {profile} is the Lidarr quality profile name, or \'?\'.',
      args: [profile],
    );
  }

  /// `Lidarr request failed: {error}`
  String lidarrRequestFailed(String error) {
    return Intl.message(
      'Lidarr request failed: $error',
      name: 'lidarrRequestFailed',
      desc:
          'Error snackbar when a request to the Lidarr server fails. {error} is the technical error text.',
      args: [error],
    );
  }

  /// `Root folder: {folder}`
  String lidarrRootFolderValue(String folder) {
    return Intl.message(
      'Root folder: $folder',
      name: 'lidarrRootFolderValue',
      desc:
          'Part of a \' · \'-separated summary line. {folder} is the Lidarr root folder path/name.',
      args: [folder],
    );
  }

  /// `Let Lidarr search for new additions`
  String get lidarrSearchOnAddSetting {
    return Intl.message(
      'Let Lidarr search for new additions',
      name: 'lidarrSearchOnAddSetting',
      desc:
          'Checkbox in Lidarr settings: Lidarr starts searching for downloads right after an album is added.',
      args: [],
    );
  }

  /// `Lidarr will add:`
  String get lidarrWillAdd {
    return Intl.message(
      'Lidarr will add:',
      name: 'lidarrWillAdd',
      desc:
          'Heading above the single matched album/artist that will be added to Lidarr.',
      args: [],
    );
  }

  /// `Like`
  String get like {
    return Intl.message(
      'Like',
      name: 'like',
      desc:
          'Button label (Android Auto, TV album page) to mark the current song or album as liked/favourite. Verb. Keep short.',
      args: [],
    );
  }

  /// `Liked`
  String get liked {
    return Intl.message(
      'Liked',
      name: 'liked',
      desc:
          'Button label showing the item is already liked/favourite (Android Auto, TV album page). Adjective/past participle. Keep short.',
      args: [],
    );
  }

  /// `Liked songs`
  String get likedSongs {
    return Intl.message(
      'Liked songs',
      name: 'likedSongs',
      desc:
          'Name of the automatic playlist with all songs the user liked (favourited), shown as a playlist title. Keep short.',
      args: [],
    );
  }

  /// `Liked songs are not downloaded.`
  String get likedSongsNotDownloaded {
    return Intl.message(
      'Liked songs are not downloaded.',
      name: 'likedSongsNotDownloaded',
      desc:
          'Empty-state text on the Liked songs page when offline and the liked songs are not downloaded.',
      args: [],
    );
  }

  /// `Limit songs per artist`
  String get limitSongsPerArtist {
    return Intl.message(
      'Limit songs per artist',
      name: 'limitSongsPerArtist',
      desc: 'Checkbox in the smart playlist editor.',
      args: [],
    );
  }

  /// `Link`
  String get link {
    return Intl.message(
      'Link',
      name: 'link',
      desc: 'Submit button that links a TV to the account. Verb. Keep short.',
      args: [],
    );
  }

  /// `Link a TV`
  String get linkATv {
    return Intl.message(
      'Link a TV',
      name: 'linkATv',
      desc:
          'Button and form title for connecting a TV to the user\'s Jellybox Link account with a code.',
      args: [],
    );
  }

  /// `fanart.tv artist backgrounds are fetched through Link with the artist's MusicBrainz id only.`
  String get linkPrivacyArtworkFanart {
    return Intl.message(
      'fanart.tv artist backgrounds are fetched through Link with the artist\'s MusicBrainz id only.',
      name: 'linkPrivacyArtworkFanart',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Bullet point. fanart.tv and MusicBrainz are product names.',
      args: [],
    );
  }

  /// `Artwork lookups`
  String get linkPrivacyArtworkTitle {
    return Intl.message(
      'Artwork lookups',
      name: 'linkPrivacyArtworkTitle',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Section heading.',
      args: [],
    );
  }

  /// `Item ids mean nothing outside your server. Song titles, artists, covers and audio never go through Link. Each device looks the ids up on your own server.`
  String get linkPrivacyContinuityIds {
    return Intl.message(
      'Item ids mean nothing outside your server. Song titles, artists, covers and audio never go through Link. Each device looks the ids up on your own server.',
      name: 'linkPrivacyContinuityIds',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Bullet point.',
      args: [],
    );
  }

  /// `Link keeps the latest session so a device that reconnects can pick it up.`
  String get linkPrivacyContinuityLatest {
    return Intl.message(
      'Link keeps the latest session so a device that reconnects can pick it up.',
      name: 'linkPrivacyContinuityLatest',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Bullet point.',
      args: [],
    );
  }

  /// `The playing session is shared between your devices: item ids from your server, the queue position, the play position, playing or paused, shuffle, repeat and volume.`
  String get linkPrivacyContinuitySession {
    return Intl.message(
      'The playing session is shared between your devices: item ids from your server, the queue position, the play position, playing or paused, shuffle, repeat and volume.',
      name: 'linkPrivacyContinuitySession',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Bullet point.',
      args: [],
    );
  }

  /// `Continuity and remote control`
  String get linkPrivacyContinuityTitle {
    return Intl.message(
      'Continuity and remote control',
      name: 'linkPrivacyContinuityTitle',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Section heading.',
      args: [],
    );
  }

  /// `The server owner can switch on diagnostics in the plugin to get help with a problem. That shares request counts, status codes, timings and bytes per stream. It never shares content, item ids, user names, tokens or listener IP addresses, and it is off by default.`
  String get linkPrivacyRelayDiagnostics {
    return Intl.message(
      'The server owner can switch on diagnostics in the plugin to get help with a problem. That shares request counts, status codes, timings and bytes per stream. It never shares content, item ids, user names, tokens or listener IP addresses, and it is off by default.',
      name: 'linkPrivacyRelayDiagnostics',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Bullet point.',
      args: [],
    );
  }

  /// `The connection is encrypted end to end between this app and the JellyBox Relay plugin on your server. The relay forwards encrypted bytes and cannot read requests, logins, song names or audio.`
  String get linkPrivacyRelayEncrypted {
    return Intl.message(
      'The connection is encrypted end to end between this app and the JellyBox Relay plugin on your server. The relay forwards encrypted bytes and cannot read requests, logins, song names or audio.',
      name: 'linkPrivacyRelayEncrypted',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Bullet point. JellyBox Relay is a product name.',
      args: [],
    );
  }

  /// `This is why you need to be on the same network as your server for the first connection: the app and your server exchange encryption keys there, and the relay never learns anything about them. Sorry for the inconvenience, but I care a lot about security and privacy.`
  String get linkPrivacyRelaySameNetwork {
    return Intl.message(
      'This is why you need to be on the same network as your server for the first connection: the app and your server exchange encryption keys there, and the relay never learns anything about them. Sorry for the inconvenience, but I care a lot about security and privacy.',
      name: 'linkPrivacyRelaySameNetwork',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Bullet point, written in the developer\'s personal voice (\'I\').',
      args: [],
    );
  }

  /// `Remote access through the relay`
  String get linkPrivacyRelayTitle {
    return Intl.message(
      'Remote access through the relay',
      name: 'linkPrivacyRelayTitle',
      desc:
          'Part of the \'What Link sees\' privacy sheet about the Jellybox Link service (\'Link\'). Section heading. The relay forwards traffic so the user can reach their home server from outside.',
      args: [],
    );
  }

  /// `Sync listening history, resume points, pins and browsing settings with my other devices`
  String get linkSyncSetting {
    return Intl.message(
      'Sync listening history, resume points, pins and browsing settings with my other devices',
      name: 'linkSyncSetting',
      desc:
          'Checkbox in Jellybox Link settings. \'Resume points\' = saved positions in albums/playlists; \'pins\' = items pinned to the home screen.',
      args: [],
    );
  }

  /// `On the TV, open Settings and choose Connect under Jellybox Link. Type the code it shows here.`
  String get linkTvNote {
    return Intl.message(
      'On the TV, open Settings and choose Connect under Jellybox Link. Type the code it shows here.',
      name: 'linkTvNote',
      desc:
          'Instructions in the Link a TV form. \'Settings\' and \'Connect\' refer to the TV app\'s own menu items; Jellybox Link is a product name.',
      args: [],
    );
  }

  /// `Linking…`
  String get linking {
    return Intl.message(
      'Linking…',
      name: 'linking',
      desc: 'Button label while a device is being linked.',
      args: [],
    );
  }

  /// `List`
  String get list {
    return Intl.message(
      'List',
      name: 'list',
      desc:
          'Layout option in Settings > Interface: show items as a list of rows (vs cards). Noun. Keep short.',
      args: [],
    );
  }

  /// `Live cover art`
  String get liveCoverArt {
    return Intl.message(
      'Live cover art',
      name: 'liveCoverArt',
      desc:
          'Group header in Settings > Interface above options for animated (video) album covers. Keep short.',
      args: [],
    );
  }

  /// `Load more…`
  String get loadMore {
    return Intl.message(
      'Load more…',
      name: 'loadMore',
      desc:
          'Last item in a long CarPlay/Android Auto list that loads the next page of items. Keep short.',
      args: [],
    );
  }

  /// `Loading…`
  String get loading {
    return Intl.message(
      'Loading…',
      name: 'loading',
      desc: 'Placeholder shown in CarPlay while content loads. Keep short.',
      args: [],
    );
  }

  /// `Loading preview`
  String get loadingPreview {
    return Intl.message(
      'Loading preview',
      name: 'loadingPreview',
      desc: 'Status under a catalogue track while its preview loads.',
      args: [],
    );
  }

  /// `Lock the progress bar`
  String get lockTheProgressBar {
    return Intl.message(
      'Lock the progress bar',
      name: 'lockTheProgressBar',
      desc:
          'Checkbox in Settings > Player (phones): stops taps on the collapsed player\'s progress bar from seeking.',
      args: [],
    );
  }

  /// `Touching the progress bar on the collapsed player opens Now Playing instead of changing the position. You can still seek in Now Playing.`
  String get lockTheProgressBarNote {
    return Intl.message(
      'Touching the progress bar on the collapsed player opens Now Playing instead of changing the position. You can still seek in Now Playing.',
      name: 'lockTheProgressBarNote',
      desc:
          'Help note under Lock the progress bar. \'Now Playing\' is the full-screen player page.',
      args: [],
    );
  }

  /// `Log out`
  String get logOut {
    return Intl.message(
      'Log out',
      name: 'logOut',
      desc:
          'Button and tooltip that signs out of the current server. Verb. Keep short.',
      args: [],
    );
  }

  /// `Log out of all servers`
  String get logOutOfAllServers {
    return Intl.message(
      'Log out of all servers',
      name: 'logOutOfAllServers',
      desc:
          'Button in Settings > Servers that signs out of every saved server account.',
      args: [],
    );
  }

  /// `Log out of {name}?`
  String logOutOfName(String name) {
    return Intl.message(
      'Log out of $name?',
      name: 'logOutOfName',
      desc:
          'Title of the confirmation dialog for signing out of one server account. {name} is the account/server display name.',
      args: [name],
    );
  }

  /// `Log out of {name}`
  String logOutOfServer(String name) {
    return Intl.message(
      'Log out of $name',
      name: 'logOutOfServer',
      desc:
          'Tooltip on the sign-out button next to an account in the library selector. {name} is the account/server display name.',
      args: [name],
    );
  }

  /// `Log out of this server`
  String get logOutOfThisServer {
    return Intl.message(
      'Log out of this server',
      name: 'logOutOfThisServer',
      desc:
          'Tooltip on the sign-out button next to an account in Settings > Servers. Keep short.',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message(
      'Login',
      name: 'login',
      desc:
          'Field label on the login page for the user name. Noun ("user name"), not the action. Keep short.',
      args: [],
    );
  }

  /// `Login to last profile`
  String get loginToLastProfile {
    return Intl.message(
      'Login to last profile',
      name: 'loginToLastProfile',
      desc:
          'Checkbox label in Settings > Servers: at start, sign in automatically to the last used account/profile.',
      args: [],
    );
  }

  /// `Logout`
  String get logout {
    return Intl.message(
      'Logout',
      name: 'logout',
      desc: 'Unused. "Logout" as a single word (noun/button). Keep short.',
      args: [],
    );
  }

  /// `Look`
  String get look {
    return Intl.message(
      'Look',
      name: 'look',
      desc:
          'Group header in Settings > Interface above appearance options (language, font, theme). Means "appearance". Keep short.',
      args: [],
    );
  }

  /// `Looking for it at {host}…`
  String lookingForItAt(String host) {
    return Intl.message(
      'Looking for it at $host…',
      name: 'lookingForItAt',
      desc:
          'Cast picker: subtitle under a manually added DLNA device while the app searches for it. {host} is the IP address or host name.',
      args: [host],
    );
  }

  /// `Looking for lyrics`
  String get lookingForLyrics {
    return Intl.message(
      'Looking for lyrics',
      name: 'lookingForLyrics',
      desc:
          'Tooltip on the lyrics button while the app is searching for lyrics for the current song. Keep short.',
      args: [],
    );
  }

  /// `Looking it up on MusicBrainz…`
  String get lookingItUpOnMusicBrainz {
    return Intl.message(
      'Looking it up on MusicBrainz…',
      name: 'lookingItUpOnMusicBrainz',
      desc:
          'Match status while the imported album is being looked up in MusicBrainz.',
      args: [],
    );
  }

  /// `Looking on your network…`
  String get lookingOnYourNetwork {
    return Intl.message(
      'Looking on your network…',
      name: 'lookingOnYourNetwork',
      desc:
          'Progress text while searching the local network for the companion plugin.',
      args: [],
    );
  }

  /// `Looking up "{title}" in Lidarr…`
  String lookingUpInLidarr(String title) {
    return Intl.message(
      'Looking up "$title" in Lidarr…',
      name: 'lookingUpInLidarr',
      desc: 'Progress text. {title} is the album or artist name.',
      args: [title],
    );
  }

  /// `Looking up on MusicBrainz`
  String get lookingUpOnMusicBrainz {
    return Intl.message(
      'Looking up on MusicBrainz',
      name: 'lookingUpOnMusicBrainz',
      desc:
          'Small link label on the album page while the app searches MusicBrainz for this release.',
      args: [],
    );
  }

  /// `Lowest first`
  String get lowestFirst {
    return Intl.message(
      'Lowest first',
      name: 'lowestFirst',
      desc: 'Sort direction choice in the smart playlist editor (ascending).',
      args: [],
    );
  }

  /// `When your server has no lyrics for a song, looks them up on lrclib.net, a free public lyrics library.`
  String get lrclibLyricsNote {
    return Intl.message(
      'When your server has no lyrics for a song, looks them up on lrclib.net, a free public lyrics library.',
      name: 'lrclibLyricsNote',
      desc:
          'Help note under the LRCLIB setting. lrclib.net is a website address; keep it.',
      args: [],
    );
  }

  /// `Find missing lyrics on LRCLIB`
  String get lrclibLyricsSetting {
    return Intl.message(
      'Find missing lyrics on LRCLIB',
      name: 'lrclibLyricsSetting',
      desc:
          'Checkbox label in Settings > Player: fetch lyrics from LRCLIB (a public lyrics website; keep the name) when the server has none.',
      args: [],
    );
  }

  /// `Lyrics`
  String get lyrics {
    return Intl.message(
      'Lyrics',
      name: 'lyrics',
      desc:
          '"Lyrics": group header in Settings > Player and tooltip on the lyrics button in the player. Noun. Keep short.',
      args: [],
    );
  }

  /// `Lyrics and queue`
  String get lyricsAndQueue {
    return Intl.message(
      'Lyrics and queue',
      name: 'lyricsAndQueue',
      desc: 'Accessibility label of the side panel toggle on now playing.',
      args: [],
    );
  }

  /// `Show lyrics and queue beside the player`
  String get lyricsAndQueueBesidePlayerSetting {
    return Intl.message(
      'Show lyrics and queue beside the player',
      name: 'lyricsAndQueueBesidePlayerSetting',
      desc: 'Setting label in the Tiles skin.',
      args: [],
    );
  }

  /// `Blur of other lines`
  String get lyricsBlur {
    return Intl.message(
      'Blur of other lines',
      name: 'lyricsBlur',
      desc:
          'Dropdown label in Settings > Player > Lyrics: how much the lyric lines other than the current one are blurred. Keep short.',
      args: [],
    );
  }

  /// `Lyrics text alignment`
  String get lyricsTextAlignment {
    return Intl.message(
      'Lyrics text alignment',
      name: 'lyricsTextAlignment',
      desc:
          'Dropdown label in Settings > Player > Lyrics: alignment of lyric lines. Keep short.',
      args: [],
    );
  }

  /// `Lyrics text size`
  String get lyricsTextSize {
    return Intl.message(
      'Lyrics text size',
      name: 'lyricsTextSize',
      desc:
          'Slider label in Settings > Player > Lyrics: font size of lyrics. Keep short.',
      args: [],
    );
  }

  /// `Made for you`
  String get madeForYou {
    return Intl.message(
      'Made for you',
      name: 'madeForYou',
      desc:
          'Section/folder title in CarPlay and Android Auto for generated mixes personalised for the user. Keep short.',
      args: [],
    );
  }

  /// `Adds an option to the cast picker to add a DLNA device by its address, for networks where devices are not found automatically, such as Tailscale or another VPN.`
  String get manualDlnaDevicesNote {
    return Intl.message(
      'Adds an option to the cast picker to add a DLNA device by its address, for networks where devices are not found automatically, such as Tailscale or another VPN.',
      name: 'manualDlnaDevicesNote',
      desc:
          'Help note under the manual DLNA devices setting: useful on networks (like Tailscale or a VPN) where devices are not discovered automatically. DLNA and Tailscale are technical/product names.',
      args: [],
    );
  }

  /// `Allow adding DLNA devices via direct URL`
  String get manualDlnaDevicesSetting {
    return Intl.message(
      'Allow adding DLNA devices via direct URL',
      name: 'manualDlnaDevicesSetting',
      desc:
          'Checkbox label in Settings > General > Casting: allow adding a DLNA speaker/renderer by typing its URL.',
      args: [],
    );
  }

  /// `You're in manual offline mode`
  String get manualOfflineBanner {
    return Intl.message(
      'You\'re in manual offline mode',
      name: 'manualOfflineBanner',
      desc:
          'Banner at the top of the app while the user has switched on manual offline mode.',
      args: [],
    );
  }

  /// `Medium`
  String get medium {
    return Intl.message(
      'Medium',
      name: 'medium',
      desc:
          'Option "Medium" in dropdowns (animation speed, lyrics blur strength). Keep short.',
      args: [],
    );
  }

  /// `{count} MB`
  String megabytesLabel(int count) {
    return Intl.message(
      '$count MB',
      name: 'megabytesLabel',
      desc:
          'Size option such as cache limit. {count} is a number of megabytes. Use your language\'s abbreviation for MB.',
      args: [count],
    );
  }

  /// `Menu`
  String get menu {
    return Intl.message(
      'Menu',
      name: 'menu',
      desc: 'Label of the button that opens the side menu.',
      args: [],
    );
  }

  /// `Merry Christmas Eve`
  String get merryChristmasEve {
    return Intl.message(
      'Merry Christmas Eve',
      name: 'merryChristmasEve',
      desc:
          'Title of a seasonal greeting card shown on the home page on 24 December.',
      args: [],
    );
  }

  /// `Metadata profile`
  String get metadataProfile {
    return Intl.message(
      'Metadata profile',
      name: 'metadataProfile',
      desc:
          'Lidarr setting: which metadata profile new additions use. Lidarr term.',
      args: [],
    );
  }

  /// `Middle`
  String get middle {
    return Intl.message(
      'Middle',
      name: 'middle',
      desc: 'Lyrics text alignment option: centred. Keep short.',
      args: [],
    );
  }

  /// `Minimal`
  String get minimal {
    return Intl.message(
      'Minimal',
      name: 'minimal',
      desc:
          'Panel shadow option in Settings > Interface (None / Minimal / Normal). Keep short.',
      args: [],
    );
  }

  /// `Minimize`
  String get minimize {
    return Intl.message(
      'Minimize',
      name: 'minimize',
      desc:
          'Desktop window close-button option: minimise the window instead of closing. Verb. Keep short.',
      args: [],
    );
  }

  /// `Minute`
  String get minute {
    return Intl.message(
      'Minute',
      name: 'minute',
      desc:
          'Label of a slider in the sleep timer dialog that picks the minute of the time when playback stops. Keep short.',
      args: [],
    );
  }

  /// `Minutes`
  String get minutes {
    return Intl.message(
      'Minutes',
      name: 'minutes',
      desc:
          'Chip in the smart playlist editor: cap the playlist by total minutes; a number field follows.',
      args: [],
    );
  }

  /// `{count} min`
  String minutesAbbreviated(int count) {
    return Intl.message(
      '$count min',
      name: 'minutesAbbreviated',
      desc:
          'Duration option for Cache ahead (how much upcoming music to cache). {count} is a number of minutes. Use your language\'s short form of minutes.',
      args: [count],
    );
  }

  /// `{count} min ago`
  String minutesAgo(int count) {
    return Intl.message(
      '$count min ago',
      name: 'minutesAgo',
      desc:
          'Smart playlist bar: how long ago the songs were recalculated. {count} is the number of minutes (1-59).',
      args: [count],
    );
  }

  /// `{count, plural, one{1 minute} other{{count} minutes}}`
  String minutesCount(int count) {
    return Intl.plural(
      count,
      one: '1 minute',
      other: '$count minutes',
      name: 'minutesCount',
      desc:
          'Option of the content update interval. {count} is the number of minutes.',
      args: [count],
    );
  }

  /// `{minutes} min`
  String minutesShort(int minutes) {
    return Intl.message(
      '$minutes min',
      name: 'minutesShort',
      desc:
          'Sleep timer value next to the slider. {minutes} is the number of minutes. Use your language\'s short form of minutes.',
      args: [minutes],
    );
  }

  /// `Mix`
  String get mix {
    return Intl.message(
      'Mix',
      name: 'mix',
      desc: 'Label above an automatically built mix of songs.',
      args: [],
    );
  }

  /// `This mix is no longer available`
  String get mixNoLongerAvailable {
    return Intl.message(
      'This mix is no longer available',
      name: 'mixNoLongerAvailable',
      desc:
          'Message on a mix page when the mix (generated playlist) no longer exists.',
      args: [],
    );
  }

  /// `Mix order`
  String get mixOrder {
    return Intl.message(
      'Mix order',
      name: 'mixOrder',
      desc:
          'Sort option on an instant mix page meaning the original order of the mix. Keep short.',
      args: [],
    );
  }

  /// `Monitor`
  String get monitor {
    return Intl.message(
      'Monitor',
      name: 'monitor',
      desc:
          'Submit button that tells Lidarr to monitor (download) an album already in Lidarr. Keep short.',
      args: [],
    );
  }

  /// `Monitor artist`
  String get monitorArtist {
    return Intl.message(
      'Monitor artist',
      name: 'monitorArtist',
      desc:
          'Checkbox in the Add to Lidarr sheet: also monitor the album\'s artist.',
      args: [],
    );
  }

  /// `Monitoring the artist tells Lidarr to monitor every album by {artist}, not only this one. Lidarr will also keep adding new releases as they come out.`
  String monitorArtistNote(String artist) {
    return Intl.message(
      'Monitoring the artist tells Lidarr to monitor every album by $artist, not only this one. Lidarr will also keep adding new releases as they come out.',
      name: 'monitorArtistNote',
      desc:
          'Warning before adding an album with \'Monitor artist\' checked. {artist} is the artist name.',
      args: [artist],
    );
  }

  /// `Lidarr will also monitor artist for new releases`
  String get monitorArtistSubtitle {
    return Intl.message(
      'Lidarr will also monitor artist for new releases',
      name: 'monitorArtistSubtitle',
      desc: 'Explanation under the Monitor artist checkbox.',
      args: [],
    );
  }

  /// `Uncheck "Monitor artist" to add only this album. This notice is shown once.`
  String get monitorArtistUncheckNote {
    return Intl.message(
      'Uncheck "Monitor artist" to add only this album. This notice is shown once.',
      name: 'monitorArtistUncheckNote',
      desc:
          'Second line of the Monitor artist warning. "Monitor artist" must match the translation of the monitorArtist checkbox.',
      args: [],
    );
  }

  /// `Monitoring the artist tells Lidarr to monitor every album by this artist, not only this one. Lidarr will also keep adding new releases as they come out.`
  String get monitorThisArtistNote {
    return Intl.message(
      'Monitoring the artist tells Lidarr to monitor every album by this artist, not only this one. Lidarr will also keep adding new releases as they come out.',
      name: 'monitorThisArtistNote',
      desc:
          'Same warning as monitorArtistNote, used when the artist name is unknown.',
      args: [],
    );
  }

  /// `Moods`
  String get moods {
    return Intl.message(
      'Moods',
      name: 'moods',
      desc:
          'Home page row title and Playlists tab carousel for AudioMuse-AI mood playlists (server playlists whose names end in _automatic), and group header in Settings > Home. Keep short.',
      args: [],
    );
  }

  /// `Moods are AudioMuse-AI playlists whose names end in _automatic. They appear here when your server has at least one.`
  String get moodsNote {
    return Intl.message(
      'Moods are AudioMuse-AI playlists whose names end in _automatic. They appear here when your server has at least one.',
      name: 'moodsNote',
      desc:
          'Help note in Settings > Home under the Moods header. Keep _automatic as is.',
      args: [],
    );
  }

  /// `More`
  String get more {
    return Intl.message(
      'More',
      name: 'more',
      desc:
          'Tooltip on the "more options" (three dots) button that opens a context menu. Keep short.',
      args: [],
    );
  }

  /// `More from {name}`
  String moreFrom(String name) {
    return Intl.message(
      'More from $name',
      name: 'moreFrom',
      desc:
          'Heading of a row of other albums by the same artist on the album page. {name} is the artist name.',
      args: [name],
    );
  }

  /// `More options`
  String get moreOptions {
    return Intl.message(
      'More options',
      name: 'moreOptions',
      desc: 'Accessibility label of the three dot button that opens a menu.',
      args: [],
    );
  }

  /// `Mosaic`
  String get mosaic {
    return Intl.message(
      'Mosaic',
      name: 'mosaic',
      desc:
          'Name of one animated background style for Studio Mode (full-screen player), in a dropdown: a wall of album covers whose tiles flip over. Keep short.',
      args: [],
    );
  }

  /// `Most played in the last 30 days`
  String get mostPlayedLast30Days {
    return Intl.message(
      'Most played in the last 30 days',
      name: 'mostPlayedLast30Days',
      desc:
          'Subtitle of the "On repeat" playlist: the user\'s most played songs in the last 30 days.',
      args: [],
    );
  }

  /// `Allow multi-library selection`
  String get multiLibrarySelectionSetting {
    return Intl.message(
      'Allow multi-library selection',
      name: 'multiLibrarySelectionSetting',
      desc:
          'Checkbox label in Settings > Servers: allow selecting more than one library at the same time.',
      args: [],
    );
  }

  /// `Enable multi-user usage`
  String get multiUserSetting {
    return Intl.message(
      'Enable multi-user usage',
      name: 'multiUserSetting',
      desc:
          'Checkbox label in Settings > Servers: allow several users/accounts on this device.',
      args: [],
    );
  }

  /// `Music`
  String get music {
    return Intl.message(
      'Music',
      name: 'music',
      desc: 'Label under the app name on the home screen.',
      args: [],
    );
  }

  /// `MusicBrainz artist`
  String get musicBrainzArtist {
    return Intl.message(
      'MusicBrainz artist',
      name: 'musicBrainzArtist',
      desc:
          'Label of an external link to the artist on MusicBrainz (a music database website; keep the name). Keep short.',
      args: [],
    );
  }

  /// `MusicBrainz recording`
  String get musicBrainzRecording {
    return Intl.message(
      'MusicBrainz recording',
      name: 'musicBrainzRecording',
      desc:
          'Label of an external link to the recording on MusicBrainz (MusicBrainz term for a specific recorded performance of a song). Keep short.',
      args: [],
    );
  }

  /// `MusicBrainz release`
  String get musicBrainzRelease {
    return Intl.message(
      'MusicBrainz release',
      name: 'musicBrainzRelease',
      desc:
          'Label of an external link to the release on MusicBrainz (MusicBrainz term for one specific edition of an album). Keep short.',
      args: [],
    );
  }

  /// `MusicBrainz release group`
  String get musicBrainzReleaseGroup {
    return Intl.message(
      'MusicBrainz release group',
      name: 'musicBrainzReleaseGroup',
      desc:
          'Label of an external link to the release group on MusicBrainz (MusicBrainz term for all editions of an album together). Keep short.',
      args: [],
    );
  }

  /// `MusicBrainz track`
  String get musicBrainzTrack {
    return Intl.message(
      'MusicBrainz track',
      name: 'musicBrainzTrack',
      desc:
          'Label of an external link to the track on MusicBrainz (a song\'s position on a release). Keep short.',
      args: [],
    );
  }

  /// `Mute`
  String get mute {
    return Intl.message(
      'Mute',
      name: 'mute',
      desc: 'Tooltip on the volume button that mutes sound. Verb. Keep short.',
      args: [],
    );
  }

  /// `Muted`
  String get muted {
    return Intl.message(
      'Muted',
      name: 'muted',
      desc: 'Shown on the volume indicator when the volume is zero.',
      args: [],
    );
  }

  /// `My new playlist`
  String get myNewPlaylist {
    return Intl.message(
      'My new playlist',
      name: 'myNewPlaylist',
      desc: 'Default name pre-filled in the Create playlist form.',
      args: [],
    );
  }

  /// `Name`
  String get name {
    return Intl.message(
      'Name',
      name: 'name',
      desc:
          'Sort option: sort by name (CarPlay sort menu and others). Noun. Keep short.',
      args: [],
    );
  }

  /// `"{name}" is already in Lidarr`
  String nameAlreadyInLidarr(String name) {
    return Intl.message(
      '"$name" is already in Lidarr',
      name: 'nameAlreadyInLidarr',
      desc:
          'Snackbar when the album or artist already exists in Lidarr. {name} is its name.',
      args: [name],
    );
  }

  /// `{name} group`
  String nameGroup(String name) {
    return Intl.message(
      '$name group',
      name: 'nameGroup',
      desc:
          'Accessibility label of a speaker group action. {name} is the action, such as Join or Leave.',
      args: [name],
    );
  }

  /// `{name} Mix`
  String nameMix(String name) {
    return Intl.message(
      '$name Mix',
      name: 'nameMix',
      desc:
          'Title of a mix shown in search results. {name} is the seed name (song, artist, album or genre); adapt word order as needed.',
      args: [name],
    );
  }

  /// `{name} Radio`
  String nameRadio(String name) {
    return Intl.message(
      '$name Radio',
      name: 'nameRadio',
      desc:
          'Name of a genre radio queue. {name} is the genre name, e.g. "Jazz Radio".',
      args: [name],
    );
  }

  /// `"{name}" will be removed from this device.`
  String nameWillBeRemovedFromDevice(String name) {
    return Intl.message(
      '"$name" will be removed from this device.',
      name: 'nameWillBeRemovedFromDevice',
      desc:
          'Body of the confirmation before removing a download. {name} is the album or playlist name.',
      args: [name],
    );
  }

  /// `{name}'s mix`
  String namesMix(String name) {
    return Intl.message(
      '$name\'s mix',
      name: 'namesMix',
      desc:
          'Name of an instant mix started from an item. {name} is the song, album or artist the mix is based on.',
      args: [name],
    );
  }

  /// `Navigation`
  String get navigation {
    return Intl.message(
      'Navigation',
      name: 'navigation',
      desc:
          'Group header in Settings > Interface above start page and default tab options. Keep short.',
      args: [],
    );
  }

  /// `Network`
  String get network {
    return Intl.message(
      'Network',
      name: 'network',
      desc:
          'Group header in Settings > Connection above network options (offline mode toggle, streaming quality). Keep short.',
      args: [],
    );
  }

  /// `Never`
  String get never {
    return Intl.message(
      'Never',
      name: 'never',
      desc:
          'Option "Never" (content update interval; keep screen on). Keep short.',
      args: [],
    );
  }

  /// `New downloads are saved to {name}`
  String newDownloadsSavedTo(String name) {
    return Intl.message(
      'New downloads are saved to $name',
      name: 'newDownloadsSavedTo',
      desc:
          'Snackbar after changing the download location (Android). {name} is the storage name, e.g. "Internal storage" or an SD card name.',
      args: [name],
    );
  }

  /// `New playlist`
  String get newPlaylist {
    return Intl.message(
      'New playlist',
      name: 'newPlaylist',
      desc:
          'Menu entry on the Playlists browse tab and title of the form that creates a new playlist. Keep short.',
      args: [],
    );
  }

  /// `New smart playlist`
  String get newSmartPlaylist {
    return Intl.message(
      'New smart playlist',
      name: 'newSmartPlaylist',
      desc:
          'Menu entry on the Playlists browse tab that creates a smart playlist (filled automatically by rules). Keep short.',
      args: [],
    );
  }

  /// `Hi, it's Alex, the developer of JellyBox. Pick a good song for midnight, and thank you for being part of this year with me.`
  String get newYearsEveGreeting {
    return Intl.message(
      'Hi, it\'s Alex, the developer of JellyBox. Pick a good song for midnight, and thank you for being part of this year with me.',
      name: 'newYearsEveGreeting',
      desc:
          'Message of the New Year\'s Eve greeting card on the home page, written personally by the app\'s developer Alex.',
      args: [],
    );
  }

  /// `Newest first`
  String get newestFirst {
    return Intl.message(
      'Newest first',
      name: 'newestFirst',
      desc: 'Sort direction label for date sorts.',
      args: [],
    );
  }

  /// `Newest release`
  String get newestRelease {
    return Intl.message(
      'Newest release',
      name: 'newestRelease',
      desc:
          'Artist page section heading above the artist\'s most recent album.',
      args: [],
    );
  }

  /// `Next`
  String get next {
    return Intl.message(
      'Next',
      name: 'next',
      desc: 'Accessibility label of the next song button.',
      args: [],
    );
  }

  /// `No`
  String get no {
    return Intl.message(
      'No',
      name: 'no',
      desc: '"No" button in confirmation dialogs. Keep short.',
      args: [],
    );
  }

  /// `No albums`
  String get noAlbums {
    return Intl.message(
      'No albums',
      name: 'noAlbums',
      desc: 'Empty-state text when an artist or genre has no albums (TV).',
      args: [],
    );
  }

  /// `No albums found.`
  String get noAlbumsFound {
    return Intl.message(
      'No albums found.',
      name: 'noAlbumsFound',
      desc: 'Shown on a catalogue artist page without albums.',
      args: [],
    );
  }

  /// `No albums found in these files.`
  String get noAlbumsFoundInFiles {
    return Intl.message(
      'No albums found in these files.',
      name: 'noAlbumsFoundInFiles',
      desc: 'Shown when the uploaded files contain no recognisable albums.',
      args: [],
    );
  }

  /// `No albums in this genre.`
  String get noAlbumsInThisGenre {
    return Intl.message(
      'No albums in this genre.',
      name: 'noAlbumsInThisGenre',
      desc: 'Shown on an empty genre page.',
      args: [],
    );
  }

  /// `No albums in your library.`
  String get noAlbumsInYourLibrary {
    return Intl.message(
      'No albums in your library.',
      name: 'noAlbumsInYourLibrary',
      desc: 'Shown on an artist page with no albums.',
      args: [],
    );
  }

  /// `No Cast or DLNA devices found on this network.`
  String get noCastOrDlnaDevicesFound {
    return Intl.message(
      'No Cast or DLNA devices found on this network.',
      name: 'noCastOrDlnaDevicesFound',
      desc:
          'Empty state in the Play on picker when no Chromecast (Google Cast) or DLNA devices were found. Cast and DLNA are technology names.',
      args: [],
    );
  }

  /// `No companion found on your network.`
  String get noCompanionFound {
    return Intl.message(
      'No companion found on your network.',
      name: 'noCompanionFound',
      desc: 'Shown when the local network search found no companion plugin.',
      args: [],
    );
  }

  /// `No DLNA device answered at {host}. Check the address, or enter the full URL of its description file.`
  String noDlnaDeviceAnswered(String host) {
    return Intl.message(
      'No DLNA device answered at $host. Check the address, or enter the full URL of its description file.',
      name: 'noDlnaDeviceAnswered',
      desc:
          'Error in the Add DLNA device form. {host} is the IP address or host name the user entered.',
      args: [host],
    );
  }

  /// `No DLNA devices found on this network.`
  String get noDlnaDevicesFound {
    return Intl.message(
      'No DLNA devices found on this network.',
      name: 'noDlnaDevicesFound',
      desc:
          'Empty state in the Play on picker (platforms without Chromecast) when no DLNA devices were found.',
      args: [],
    );
  }

  /// `No downloaded {name} yet.`
  String noDownloadedNamedYet(String name) {
    return Intl.message(
      'No downloaded $name yet.',
      name: 'noDownloadedNamedYet',
      desc:
          'Shown on an empty downloads tab. {name} is the tab name in lowercase, such as albums.',
      args: [name],
    );
  }

  /// `No downloads`
  String get noDownloads {
    return Intl.message(
      'No downloads',
      name: 'noDownloads',
      desc: 'Empty-state text in the CarPlay Downloads tab. Keep short.',
      args: [],
    );
  }

  /// `No downloads yet`
  String get noDownloadsYet {
    return Intl.message(
      'No downloads yet',
      name: 'noDownloadsYet',
      desc: 'Empty-state text on the Downloads page.',
      args: [],
    );
  }

  /// `You haven't favourited anything yet.`
  String get noFavouritesYet {
    return Intl.message(
      'You haven\'t favourited anything yet.',
      name: 'noFavouritesYet',
      desc: 'Empty-state text on the Favourites page.',
      args: [],
    );
  }

  /// `No icon`
  String get noIcon {
    return Intl.message(
      'No icon',
      name: 'noIcon',
      desc:
          'Accessibility label of the option that removes the icon from a playlist cover.',
      args: [],
    );
  }

  /// `No libraries found :(`
  String get noLibrariesFound {
    return Intl.message(
      'No libraries found :(',
      name: 'noLibrariesFound',
      desc:
          'Message on the library page when the server has no music libraries for this user. The ":(" is a sad emoticon; keep or adapt it.',
      args: [],
    );
  }

  /// `No limit`
  String get noLimit {
    return Intl.message(
      'No limit',
      name: 'noLimit',
      desc: 'Chip in the smart playlist editor: no cap on the number of songs.',
      args: [],
    );
  }

  /// `There is no log yet`
  String get noLogYet {
    return Intl.message(
      'There is no log yet',
      name: 'noLogYet',
      desc:
          'Snackbar in Settings > Support when the user tries to send or show the app log but no log exists yet.',
      args: [],
    );
  }

  /// `No lyrics for this track`
  String get noLyricsForThisTrack {
    return Intl.message(
      'No lyrics for this track',
      name: 'noLyricsForThisTrack',
      desc:
          'Tooltip on the disabled lyrics button when the current song has no lyrics. Keep short.',
      args: [],
    );
  }

  /// `No mix available for "{name}"`
  String noMixAvailableFor(String name) {
    return Intl.message(
      'No mix available for "$name"',
      name: 'noMixAvailableFor',
      desc:
          'Snackbar when no instant mix could be made from an item. {name} is the song, album, artist or genre name.',
      args: [name],
    );
  }

  /// `No music libraries found on this server`
  String get noMusicLibrariesFound {
    return Intl.message(
      'No music libraries found on this server',
      name: 'noMusicLibrariesFound',
      desc:
          'Shown on the TV library picker when the server has no music libraries.',
      args: [],
    );
  }

  /// `No {name} for “{query}”`
  String noNamedForQuery(String name, String query) {
    return Intl.message(
      'No $name for “$query”',
      name: 'noNamedForQuery',
      desc:
          'Shown when a search filter has no results. {name} is the filter name in lowercase, such as albums. {query} is the search text.',
      args: [name, query],
    );
  }

  /// `No other devices are signed in to Jellybox Link.`
  String get noOtherDevicesOnJellyboxLink {
    return Intl.message(
      'No other devices are signed in to Jellybox Link.',
      name: 'noOtherDevicesOnJellyboxLink',
      desc:
          'Shown in the TV "Play on" dialog when no other devices are available.',
      args: [],
    );
  }

  /// `No playlists yet.`
  String get noPlaylistsYet {
    return Intl.message(
      'No playlists yet.',
      name: 'noPlaylistsYet',
      desc:
          'Shown in the add to playlist dialog when the user has no playlists.',
      args: [],
    );
  }

  /// `No preview`
  String get noPreview {
    return Intl.message(
      'No preview',
      name: 'noPreview',
      desc: 'Accessibility status of a catalogue track without a preview.',
      args: [],
    );
  }

  /// `No results`
  String get noResults {
    return Intl.message(
      'No results',
      name: 'noResults',
      desc:
          'Empty-state text for a search with no results (CarPlay). Keep short.',
      args: [],
    );
  }

  /// `No results for “{query}”`
  String noResultsFor(String query) {
    return Intl.message(
      'No results for “$query”',
      name: 'noResultsFor',
      desc:
          'Empty-state text for a search with no results. {query} is the text the user searched for.',
      args: [query],
    );
  }

  /// `No Jellyfin, Emby or Subsonic server answered at this address.`
  String get noServerAnsweredAtAddress {
    return Intl.message(
      'No Jellyfin, Emby or Subsonic server answered at this address.',
      name: 'noServerAnsweredAtAddress',
      desc:
          'Login page error when nothing that looks like a supported media server responds at the address the user typed. Keep the product names as they are.',
      args: [],
    );
  }

  /// `No songs.`
  String get noSongs {
    return Intl.message(
      'No songs.',
      name: 'noSongs',
      desc: 'Shown when a list has no songs.',
      args: [],
    );
  }

  /// `No songs downloaded on their own yet.`
  String get noSongsDownloadedOnTheirOwn {
    return Intl.message(
      'No songs downloaded on their own yet.',
      name: 'noSongsDownloadedOnTheirOwn',
      desc: 'Shown on the songs tab of the downloads page when it is empty.',
      args: [],
    );
  }

  /// `No songs found for "{name}"`
  String noSongsFoundFor(String name) {
    return Intl.message(
      'No songs found for "$name"',
      name: 'noSongsFoundFor',
      desc:
          'Snackbar when a genre mix found no songs. {name} is the genre name.',
      args: [name],
    );
  }

  /// `No songs in this album`
  String get noSongsInThisAlbum {
    return Intl.message(
      'No songs in this album',
      name: 'noSongsInThisAlbum',
      desc: 'Empty-state text on an album page that contains no songs.',
      args: [],
    );
  }

  /// `No songs match.`
  String get noSongsMatch {
    return Intl.message(
      'No songs match.',
      name: 'noSongsMatch',
      desc:
          'Empty-state text on a playlist page when the filter matches no songs.',
      args: [],
    );
  }

  /// `No songs to shuffle`
  String get noSongsToShuffle {
    return Intl.message(
      'No songs to shuffle',
      name: 'noSongsToShuffle',
      desc: 'Snackbar when "Shuffle all" finds no songs in the library.',
      args: [],
    );
  }

  /// `There's no songs yet.`
  String get noSongsYet {
    return Intl.message(
      'There\'s no songs yet.',
      name: 'noSongsYet',
      desc: 'Empty-state text on a playlist page for an empty playlist.',
      args: [],
    );
  }

  /// `None`
  String get none {
    return Intl.message(
      'None',
      name: 'none',
      desc:
          'Option "None" in dropdowns (e.g. animation speed: no animation; panel shadow: no shadow). Keep short.',
      args: [],
    );
  }

  /// `Normal`
  String get normal {
    return Intl.message(
      'Normal',
      name: 'normal',
      desc:
          'Panel shadow option in Settings > Interface (None / Minimal / Normal). Keep short.',
      args: [],
    );
  }

  /// `This address does not answer like a JellyBox Companion.`
  String get notACompanionAddress {
    return Intl.message(
      'This address does not answer like a JellyBox Companion.',
      name: 'notACompanionAddress',
      desc:
          'Error when the entered address is not a JellyBox Companion. "JellyBox Companion" is the name of a separate desktop helper app; keep it untranslated.',
      args: [],
    );
  }

  /// `This is not a valid address.`
  String get notAValidAddress {
    return Intl.message(
      'This is not a valid address.',
      name: 'notAValidAddress',
      desc: 'Validation error for an invalid companion address.',
      args: [],
    );
  }

  /// `Not available offline`
  String get notAvailableOffline {
    return Intl.message(
      'Not available offline',
      name: 'notAvailableOffline',
      desc:
          'Snackbar when the user tries an action that needs the server while offline.',
      args: [],
    );
  }

  /// `Not found on MusicBrainz, tags from the files`
  String get notFoundOnMusicBrainz {
    return Intl.message(
      'Not found on MusicBrainz, tags from the files',
      name: 'notFoundOnMusicBrainz',
      desc:
          'Match status: no MusicBrainz match, so the album uses the tags from the uploaded files.',
      args: [],
    );
  }

  /// `Not in this playlist`
  String get notInThisPlaylist {
    return Intl.message(
      'Not in this playlist',
      name: 'notInThisPlaylist',
      desc:
          'Accessibility status of a playlist row in the add to playlist dialog.',
      args: [],
    );
  }

  /// `Not in your library`
  String get notInYourLibrary {
    return Intl.message(
      'Not in your library',
      name: 'notInYourLibrary',
      desc:
          'Artist page: heading and album card subtitle for albums by this artist that exist in the public catalogue but are not on the user\'s server.',
      args: [],
    );
  }

  /// `You haven't liked anything yet.`
  String get notLikedAnythingYet {
    return Intl.message(
      'You haven\'t liked anything yet.',
      name: 'notLikedAnythingYet',
      desc: 'Shown on the empty favourites page.',
      args: [],
    );
  }

  /// `Not now`
  String get notNow {
    return Intl.message(
      'Not now',
      name: 'notNow',
      desc:
          'Button in the dialog asking to share the list of found devices with the developer; declines for now. Keep short.',
      args: [],
    );
  }

  /// `Not reachable at {host}`
  String notReachableAt(String host) {
    return Intl.message(
      'Not reachable at $host',
      name: 'notReachableAt',
      desc:
          'Cast picker: subtitle under a manually added DLNA device that did not answer. {host} is the IP address or host name.',
      args: [host],
    );
  }

  /// `Nothing answers at {url}.`
  String nothingAnswersAt(String url) {
    return Intl.message(
      'Nothing answers at $url.',
      name: 'nothingAnswersAt',
      desc:
          'Error when nothing responds at the entered companion address. {url} is the address.',
      args: [url],
    );
  }

  /// `Nothing downloaded yet.`
  String get nothingDownloadedYet {
    return Intl.message(
      'Nothing downloaded yet.',
      name: 'nothingDownloadedYet',
      desc: 'Shown on the empty downloads page.',
      args: [],
    );
  }

  /// `Nothing found`
  String get nothingFound {
    return Intl.message(
      'Nothing found',
      name: 'nothingFound',
      desc: 'Empty-state text in search results. Keep short.',
      args: [],
    );
  }

  /// `Nothing found.`
  String get nothingFoundDot {
    return Intl.message(
      'Nothing found.',
      name: 'nothingFoundDot',
      desc:
          'Shown in the smart playlist picker (artists, genres, playlists) when the search has no results.',
      args: [],
    );
  }

  /// `Nothing here yet.`
  String get nothingHereYet {
    return Intl.message(
      'Nothing here yet.',
      name: 'nothingHereYet',
      desc: 'Empty-state text for an empty home page row or CarPlay list.',
      args: [],
    );
  }

  /// `Nothing here yet`
  String get nothingHereYetShort {
    return Intl.message(
      'Nothing here yet',
      name: 'nothingHereYetShort',
      desc:
          'Short empty-state text for an empty list, grid or shelf (TV browse pages and home shelves). No trailing period.',
      args: [],
    );
  }

  /// `Nothing in queue`
  String get nothingInQueue {
    return Intl.message(
      'Nothing in queue',
      name: 'nothingInQueue',
      desc:
          'Empty-state text in the queue sidebar when the play queue is empty.',
      args: [],
    );
  }

  /// `Nothing is playing`
  String get nothingIsPlaying {
    return Intl.message(
      'Nothing is playing',
      name: 'nothingIsPlaying',
      desc: 'Title on the TV now-playing screen when no song is loaded.',
      args: [],
    );
  }

  /// `Nothing pinned yet. Choose "Pin to home" in the menu of an album, artist, playlist or song.`
  String get nothingPinnedHome {
    return Intl.message(
      'Nothing pinned yet. Choose "Pin to home" in the menu of an album, artist, playlist or song.',
      name: 'nothingPinnedHome',
      desc:
          'Empty state of the pinned items dropdown on the home page. "Pin to home" is the name of a menu action; translate it the same way as that action.',
      args: [],
    );
  }

  /// `Nothing pinned yet. Choose "Pin to sidebar" in the menu of an album, artist, playlist or song.`
  String get nothingPinnedSidebar {
    return Intl.message(
      'Nothing pinned yet. Choose "Pin to sidebar" in the menu of an album, artist, playlist or song.',
      name: 'nothingPinnedSidebar',
      desc:
          'Empty state of the pins box in the desktop sidebar. "Pin to sidebar" is the name of a menu action; translate it the same way as that action.',
      args: [],
    );
  }

  /// `Nothing played in the last 30 days.`
  String get nothingPlayedLast30Days {
    return Intl.message(
      'Nothing played in the last 30 days.',
      name: 'nothingPlayedLast30Days',
      desc:
          'Empty-state text of the "On repeat" playlist when nothing was played in the last 30 days.',
      args: [],
    );
  }

  /// `Nothing playing`
  String get nothingPlaying {
    return Intl.message(
      'Nothing playing',
      name: 'nothingPlaying',
      desc: 'Subtitle on the home screen widget when no song is playing.',
      args: [],
    );
  }

  /// `Nothing sent yet.`
  String get nothingSentYet {
    return Intl.message(
      'Nothing sent yet.',
      name: 'nothingSentYet',
      desc: 'Empty state of the companion import panel: no uploads yet.',
      args: [],
    );
  }

  /// `Nothing to add from "{name}"`
  String nothingToAddFrom(String name) {
    return Intl.message(
      'Nothing to add from "$name"',
      name: 'nothingToAddFrom',
      desc:
          'Snackbar when the chosen item has no songs to add to a playlist. {name} is the item name.',
      args: [name],
    );
  }

  /// `Nothing to download`
  String get nothingToDownload {
    return Intl.message(
      'Nothing to download',
      name: 'nothingToDownload',
      desc:
          'Snackbar when the user taps Download on an album or playlist that has no songs to download.',
      args: [],
    );
  }

  /// `Nothing to play for "{name}"`
  String nothingToPlayFor(String name) {
    return Intl.message(
      'Nothing to play for "$name"',
      name: 'nothingToPlayFor',
      desc:
          'Snackbar when an artist has no playable songs. {name} is the artist name.',
      args: [name],
    );
  }

  /// `Nothing to play in "{name}"`
  String nothingToPlayIn(String name) {
    return Intl.message(
      'Nothing to play in "$name"',
      name: 'nothingToPlayIn',
      desc:
          'Snackbar on the TV album page when the album has no playable songs. {name} is the album name.',
      args: [name],
    );
  }

  /// `Nothing to queue in "{name}"`
  String nothingToQueueIn(String name) {
    return Intl.message(
      'Nothing to queue in "$name"',
      name: 'nothingToQueueIn',
      desc:
          'Snackbar when adding to queue found no songs. {name} is the album, playlist, artist or genre name.',
      args: [name],
    );
  }

  /// `Nothing to resume in "{name}"`
  String nothingToResumeIn(String name) {
    return Intl.message(
      'Nothing to resume in "$name"',
      name: 'nothingToResumeIn',
      desc:
          'Snackbar when a "Jump back in" item has no songs left to resume. {name} is the album or playlist name.',
      args: [name],
    );
  }

  /// `Notifications`
  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
      desc: 'Menu entry that opens the changelog and news.',
      args: [],
    );
  }

  /// `Now playing`
  String get nowPlaying {
    return Intl.message(
      'Now playing',
      name: 'nowPlaying',
      desc:
          'Navigation item that opens the full-screen player (TV side rail). Keep short.',
      args: [],
    );
  }

  /// `Enable halo effect for currently playing media`
  String get nowPlayingHaloSetting {
    return Intl.message(
      'Enable halo effect for currently playing media',
      name: 'nowPlayingHaloSetting',
      desc:
          'Checkbox label in Settings > Interface: show a glowing halo around the item that is currently playing.',
      args: [],
    );
  }

  /// `Off`
  String get off {
    return Intl.message(
      'Off',
      name: 'off',
      desc:
          'Option "Off" in dropdowns (e.g. cache limit, volume normalisation). Keep short.',
      args: [],
    );
  }

  /// `Offline`
  String get offline {
    return Intl.message(
      'Offline',
      name: 'offline',
      desc:
          'Connection status in the Jellybox Link settings: the server is not reachable. Adjective. Keep short.',
      args: [],
    );
  }

  /// `You're offline and this album isn't downloaded.`
  String get offlineAlbumNotDownloaded {
    return Intl.message(
      'You\'re offline and this album isn\'t downloaded.',
      name: 'offlineAlbumNotDownloaded',
      desc:
          'Notice on the album page when offline and the album is not downloaded.',
      args: [],
    );
  }

  /// `You're offline. Your favourites will be back once the server is reachable.`
  String get offlineFavouritesNotice {
    return Intl.message(
      'You\'re offline. Your favourites will be back once the server is reachable.',
      name: 'offlineFavouritesNotice',
      desc: 'Notice on the Favourites page while offline.',
      args: [],
    );
  }

  /// `You're offline. This genre needs a connection.`
  String get offlineGenreNotice {
    return Intl.message(
      'You\'re offline. This genre needs a connection.',
      name: 'offlineGenreNotice',
      desc: 'Notice on a genre page while offline.',
      args: [],
    );
  }

  /// `You're offline. Your library will be back once the server is reachable.`
  String get offlineLibraryNotice {
    return Intl.message(
      'You\'re offline. Your library will be back once the server is reachable.',
      name: 'offlineLibraryNotice',
      desc: 'Notice on browse/home pages (also TV) while offline.',
      args: [],
    );
  }

  /// `Offline mode`
  String get offlineMode {
    return Intl.message(
      'Offline mode',
      name: 'offlineMode',
      desc: 'Status label while manual offline mode is on.',
      args: [],
    );
  }

  /// `Adds a button on the home page that stops all streaming, downloads and caching. Only downloaded songs play while it is on.`
  String get offlineModeToggleNote {
    return Intl.message(
      'Adds a button on the home page that stops all streaming, downloads and caching. Only downloaded songs play while it is on.',
      name: 'offlineModeToggleNote',
      desc:
          'Help note under the offline mode toggle setting explaining what the home page button does.',
      args: [],
    );
  }

  /// `Show offline mode toggle`
  String get offlineModeToggleSetting {
    return Intl.message(
      'Show offline mode toggle',
      name: 'offlineModeToggleSetting',
      desc:
          'Checkbox label in Settings > Connection: show a button on the home page that switches the app into offline mode.',
      args: [],
    );
  }

  /// `Offline — only downloads are available`
  String get offlineOnlyDownloads {
    return Intl.message(
      'Offline — only downloads are available',
      name: 'offlineOnlyDownloads',
      desc: 'Text of the banner shown while offline.',
      args: [],
    );
  }

  /// `You're offline, so this playlist can't be loaded.`
  String get offlinePlaylistNotLoaded {
    return Intl.message(
      'You\'re offline, so this playlist can\'t be loaded.',
      name: 'offlinePlaylistNotLoaded',
      desc:
          'Notice on the TV playlist page when the device is offline and the playlist could not load.',
      args: [],
    );
  }

  /// `You're offline, so playlists need a connection.`
  String get offlinePlaylistsNotice {
    return Intl.message(
      'You\'re offline, so playlists need a connection.',
      name: 'offlinePlaylistsNotice',
      desc: 'Notice on a playlist/mix page while offline.',
      args: [],
    );
  }

  /// `You're offline, so search needs a connection.`
  String get offlineSearchNotice {
    return Intl.message(
      'You\'re offline, so search needs a connection.',
      name: 'offlineSearchNotice',
      desc: 'Notice on the search page while offline.',
      args: [],
    );
  }

  /// `OK`
  String get ok {
    return Intl.message(
      'OK',
      name: 'ok',
      desc: '"OK" button that closes a dialog. Keep short.',
      args: [],
    );
  }

  /// `Oldest first`
  String get oldestFirst {
    return Intl.message(
      'Oldest first',
      name: 'oldestFirst',
      desc: 'Sort direction label for date sorts.',
      args: [],
    );
  }

  /// `On close`
  String get onClose {
    return Intl.message(
      'On close',
      name: 'onClose',
      desc:
          'Dropdown label in Settings > General (desktop): what happens when the window close button is clicked. Keep short.',
      args: [],
    );
  }

  /// `Downloaded songs aren't updated for "On opening" playlists. Last updated {date}.`
  String onOpeningDownloadFrozenNote(String date) {
    return Intl.message(
      'Downloaded songs aren\'t updated for "On opening" playlists. Last updated $date.',
      name: 'onOpeningDownloadFrozenNote',
      desc:
          'Note on a downloaded smart playlist that refreshes \'On opening\' (name of a refresh option). {date} is a short date like \'Dec 3\'.',
      args: [date],
    );
  }

  /// `On repeat`
  String get onRepeat {
    return Intl.message(
      'On repeat',
      name: 'onRepeat',
      desc:
          'Name of the automatic playlist of the songs the user played most in the last 30 days ("songs I have on repeat"), shown as a playlist title. Not the repeat playback mode. Keep short.',
      args: [],
    );
  }

  /// `On your network`
  String get onYourNetwork {
    return Intl.message(
      'On your network',
      name: 'onYourNetwork',
      desc: 'Header above companions found on the local network.',
      args: [],
    );
  }

  /// `One library has to stay selected.`
  String get oneLibraryMustStaySelected {
    return Intl.message(
      'One library has to stay selected.',
      name: 'oneLibraryMustStaySelected',
      desc:
          'Popover on the checkbox of the only selected library, which cannot be unchecked.',
      args: [],
    );
  }

  /// `One tab has to stay on.`
  String get oneTabMustStayOn {
    return Intl.message(
      'One tab has to stay on.',
      name: 'oneTabMustStayOn',
      desc:
          'Popover on the switch of the only visible browse tab, which cannot be turned off.',
      args: [],
    );
  }

  /// `Online`
  String get online {
    return Intl.message(
      'Online',
      name: 'online',
      desc: 'Connection status label, opposite of Offline.',
      args: [],
    );
  }

  /// `Only this album will be monitored`
  String get onlyThisAlbumWillBeMonitored {
    return Intl.message(
      'Only this album will be monitored',
      name: 'onlyThisAlbumWillBeMonitored',
      desc: 'Part of the Lidarr add summary line.',
      args: [],
    );
  }

  /// `Open`
  String get open {
    return Intl.message(
      'Open',
      name: 'open',
      desc:
          'Entry in the library selector dropdown that opens (switches to) a saved server account. Verb. Keep short.',
      args: [],
    );
  }

  /// `Open companion page`
  String get openCompanionPage {
    return Intl.message(
      'Open companion page',
      name: 'openCompanionPage',
      desc:
          'Button that opens the JellyBox Companion plugin\'s web page in the browser.',
      args: [],
    );
  }

  /// `Open downloads`
  String get openDownloads {
    return Intl.message(
      'Open downloads',
      name: 'openDownloads',
      desc:
          'Button in offline notices that opens the Downloads page. Keep short.',
      args: [],
    );
  }

  /// `Open JellyBox to connect to your server`
  String get openJellyboxToConnect {
    return Intl.message(
      'Open JellyBox to connect to your server',
      name: 'openJellyboxToConnect',
      desc:
          'Subtitle of the sign-in placeholder item in Android Auto: open the app on the phone to connect to a server. JellyBox is the app name.',
      args: [],
    );
  }

  /// `Open last.fm`
  String get openLastFm {
    return Intl.message(
      'Open last.fm',
      name: 'openLastFm',
      desc:
          'Submit button that opens the Last.fm authorisation page. Keep short.',
      args: [],
    );
  }

  /// `Open last.fm again`
  String get openLastFmAgain {
    return Intl.message(
      'Open last.fm again',
      name: 'openLastFmAgain',
      desc:
          'Button that reopens the Last.fm authorisation page in the browser.',
      args: [],
    );
  }

  /// `Open Last.fm first to allow access`
  String get openLastFmFirst {
    return Intl.message(
      'Open Last.fm first to allow access',
      name: 'openLastFmFirst',
      desc:
          'Error when the user presses Done before opening the Last.fm authorization page.',
      args: [],
    );
  }

  /// `Open JellyBox on your iPhone to get started`
  String get openOnIphoneToStart {
    return Intl.message(
      'Open JellyBox on your iPhone to get started',
      name: 'openOnIphoneToStart',
      desc:
          'Message in CarPlay when the user is not signed in: open the app on the iPhone first. JellyBox is the app name; iPhone is a product name.',
      args: [],
    );
  }

  /// `Open settings`
  String get openSettings {
    return Intl.message(
      'Open settings',
      name: 'openSettings',
      desc: 'Button that opens the settings page.',
      args: [],
    );
  }

  /// `Or use an account already on this TV:`
  String get orUseAccountOnThisTv {
    return Intl.message(
      'Or use an account already on this TV:',
      name: 'orUseAccountOnThisTv',
      desc:
          'Label above buttons for Jellybox Link accounts already signed in on this TV (other profiles).',
      args: [],
    );
  }

  /// `Original`
  String get original {
    return Intl.message(
      'Original',
      name: 'original',
      desc:
          'Streaming/download quality option: original file quality, no conversion. Keep short.',
      args: [],
    );
  }

  /// `Original order`
  String get originalOrder {
    return Intl.message(
      'Original order',
      name: 'originalOrder',
      desc: 'Sort option that keeps a playlist in its stored order.',
      args: [],
    );
  }

  /// `Other`
  String get other {
    return Intl.message(
      'Other',
      name: 'other',
      desc:
          'Heading on an album page for songs without a disc number, shown after the "Disc N" groups. Keep short.',
      args: [],
    );
  }

  /// `Pair`
  String get pair {
    return Intl.message(
      'Pair',
      name: 'pair',
      desc:
          'Button that pairs the app with a found companion plugin. Keep short.',
      args: [],
    );
  }

  /// `Pair with the companion in Settings > Integrations first.`
  String get pairCompanionFirst {
    return Intl.message(
      'Pair with the companion in Settings > Integrations first.',
      name: 'pairCompanionFirst',
      desc:
          'Shown in the import panel when the app is not paired with the JellyBox Companion server plugin. \'Settings > Integrations\' is the in-app menu path.',
      args: [],
    );
  }

  /// `Pair with the companion`
  String get pairWithCompanion {
    return Intl.message(
      'Pair with the companion',
      name: 'pairWithCompanion',
      desc:
          'Button and form title for pairing the app with the JellyBox Companion server plugin.',
      args: [],
    );
  }

  /// `Paired with {name}`
  String pairedWith(String name) {
    return Intl.message(
      'Paired with $name',
      name: 'pairedWith',
      desc:
          'Status line: the app is paired with a JellyBox Companion server plugin. {name} is its address or name.',
      args: [name],
    );
  }

  /// `Paired with {name} ({url})`
  String pairedWithNamed(String name, String url) {
    return Intl.message(
      'Paired with $name ($url)',
      name: 'pairedWithNamed',
      desc:
          'Status line: the app is paired with a JellyBox Companion plugin. {name} is the server name, {url} its address.',
      args: [name, url],
    );
  }

  /// `Make panels semi-transparent`
  String get panelTranslucentSetting {
    return Intl.message(
      'Make panels semi-transparent',
      name: 'panelTranslucentSetting',
      desc:
          'Checkbox label in Settings > Interface: make the app\'s panels partly see-through.',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message(
      'Password',
      name: 'password',
      desc:
          'Password field label on the login page and in the Jellybox Link sign-in form. Keep short.',
      args: [],
    );
  }

  /// `Paste the user token from your ListenBrainz settings.`
  String get pasteListenBrainzToken {
    return Intl.message(
      'Paste the user token from your ListenBrainz settings.',
      name: 'pasteListenBrainzToken',
      desc:
          'Instructions in the ListenBrainz connect form. ListenBrainz is a product name; "user token" is ListenBrainz\'s term for the access key.',
      args: [],
    );
  }

  /// `Pause`
  String get pause {
    return Intl.message(
      'Pause',
      name: 'pause',
      desc: 'Accessibility label of the pause button.',
      args: [],
    );
  }

  /// `Per album`
  String get perAlbum {
    return Intl.message(
      'Per album',
      name: 'perAlbum',
      desc:
          'Volume normalisation option: level volume per album (keeps differences between songs on an album). Keep short.',
      args: [],
    );
  }

  /// `Per song`
  String get perSong {
    return Intl.message(
      'Per song',
      name: 'perSong',
      desc:
          'Volume normalisation option: level volume for each song separately. Keep short.',
      args: [],
    );
  }

  /// `days`
  String get periodDays {
    return Intl.message(
      'days',
      name: 'periodDays',
      desc:
          'Smart playlist rule period unit after a number, e.g. "in the last 7 days".',
      args: [],
    );
  }

  /// `months`
  String get periodMonths {
    return Intl.message(
      'months',
      name: 'periodMonths',
      desc:
          'Smart playlist rule period unit after a number, e.g. "in the last 3 months".',
      args: [],
    );
  }

  /// `weeks`
  String get periodWeeks {
    return Intl.message(
      'weeks',
      name: 'periodWeeks',
      desc:
          'Smart playlist rule period unit after a number, e.g. "in the last 2 weeks".',
      args: [],
    );
  }

  /// `Personal key`
  String get personalKey {
    return Intl.message(
      'Personal key',
      name: 'personalKey',
      desc: 'Label and placeholder of the fanart.tv personal API key field.',
      args: [],
    );
  }

  /// `Pick your colors`
  String get pickYourColors {
    return Intl.message(
      'Pick your colors',
      name: 'pickYourColors',
      desc: 'Login page label above the colour theme picker.',
      args: [],
    );
  }

  /// `Pin`
  String get pin {
    return Intl.message(
      'Pin',
      name: 'pin',
      desc: 'Action that pins an item.',
      args: [],
    );
  }

  /// `Pin to home`
  String get pinToHome {
    return Intl.message(
      'Pin to home',
      name: 'pinToHome',
      desc: 'Mobile context menu item that pins the item to the home page.',
      args: [],
    );
  }

  /// `Pin to sidebar`
  String get pinToSidebar {
    return Intl.message(
      'Pin to sidebar',
      name: 'pinToSidebar',
      desc: 'Desktop context menu item that pins the item to the sidebar.',
      args: [],
    );
  }

  /// `Pin to start`
  String get pinToStart {
    return Intl.message(
      'Pin to start',
      name: 'pinToStart',
      desc: 'Button on an artist page that pins the artist to the home screen.',
      args: [],
    );
  }

  /// `Pinned`
  String get pinned {
    return Intl.message(
      'Pinned',
      name: 'pinned',
      desc:
          'Tooltip on the home page button that opens the list of pinned items.',
      args: [],
    );
  }

  /// `Pinned on {date}`
  String pinnedOn(String date) {
    return Intl.message(
      'Pinned on $date',
      name: 'pinnedOn',
      desc:
          'Last line of the popover shown when hovering a pinned album, artist, playlist or song in the sidebar. The date is a short localized date such as Dec 27, 2026.',
      args: [date],
    );
  }

  /// `Pins`
  String get pins {
    return Intl.message(
      'Pins',
      name: 'pins',
      desc:
          '"Pins": items the user pinned to the home page; group header in Settings > Home and label of the pins box in the sidebar. Noun. Keep short.',
      args: [],
    );
  }

  /// `Pins longevity`
  String get pinsLongevity {
    return Intl.message(
      'Pins longevity',
      name: 'pinsLongevity',
      desc:
          'Dropdown label in Settings > Home: how long a pin stays before it expires. Keep short.',
      args: [],
    );
  }

  /// `Auto expire pins to keep it always fresh.`
  String get pinsLongevityNote {
    return Intl.message(
      'Auto expire pins to keep it always fresh.',
      name: 'pinsLongevityNote',
      desc:
          'Help note under the pins longevity setting: pins expire automatically so the home page stays fresh.',
      args: [],
    );
  }

  /// `Play`
  String get play {
    return Intl.message(
      'Play',
      name: 'play',
      desc:
          'Generic "Play" button/menu action that starts playback of an item. Verb, not the noun. Keep short.',
      args: [],
    );
  }

  /// `Play album`
  String get playAlbum {
    return Intl.message(
      'Play album',
      name: 'playAlbum',
      desc: 'Context menu action that starts playing an album. Keep short.',
      args: [],
    );
  }

  /// `Play all`
  String get playAll {
    return Intl.message(
      'Play all',
      name: 'playAll',
      desc:
          'First item in a CarPlay/Android Auto list that plays all items in the list. Keep short.',
      args: [],
    );
  }

  /// `Play artist`
  String get playArtist {
    return Intl.message(
      'Play artist',
      name: 'playArtist',
      desc:
          'Context menu action that starts playing an artist\'s songs. Keep short.',
      args: [],
    );
  }

  /// `Play count`
  String get playCount {
    return Intl.message(
      'Play count',
      name: 'playCount',
      desc: 'Field name in the smart playlist rule editor and sort menu.',
      args: [],
    );
  }

  /// `Play disc`
  String get playDisc {
    return Intl.message(
      'Play disc',
      name: 'playDisc',
      desc:
          'Tooltip on the play button next to a disc heading on a multi-disc album page: plays only that disc. Keep short.',
      args: [],
    );
  }

  /// `Play genre`
  String get playGenre {
    return Intl.message(
      'Play genre',
      name: 'playGenre',
      desc:
          'Context menu action that starts playing songs of a genre. Keep short.',
      args: [],
    );
  }

  /// `Play mix`
  String get playMix {
    return Intl.message(
      'Play mix',
      name: 'playMix',
      desc: 'Context menu item that plays an instant mix. Short button label.',
      args: [],
    );
  }

  /// `Play next`
  String get playNext {
    return Intl.message(
      'Play next',
      name: 'playNext',
      desc:
          'Context menu action that inserts the item\'s songs right after the current song in the queue. Keep short.',
      args: [],
    );
  }

  /// `Play on`
  String get playOn {
    return Intl.message(
      'Play on',
      name: 'playOn',
      desc:
          'Heading of the output device picker (choose where audio plays: this device, Chromecast, DLNA, Sonos...). Keep short.',
      args: [],
    );
  }

  /// `Play on a device`
  String get playOnADevice {
    return Intl.message(
      'Play on a device',
      name: 'playOnADevice',
      desc:
          'Tooltip on the cast/output button when playing locally: choose another device to play on. Keep short.',
      args: [],
    );
  }

  /// `Play playlist`
  String get playPlaylist {
    return Intl.message(
      'Play playlist',
      name: 'playPlaylist',
      desc: 'Context menu action that starts playing a playlist. Keep short.',
      args: [],
    );
  }

  /// `Play shuffle`
  String get playShuffle {
    return Intl.message(
      'Play shuffle',
      name: 'playShuffle',
      desc:
          'Tooltip on the Browse page button that plays the current list in random order. Keep short.',
      args: [],
    );
  }

  /// `Playback`
  String get playback {
    return Intl.message(
      'Playback',
      name: 'playback',
      desc:
          'Group header in Settings > Player above playback options (infinite playback, volume normalisation). Noun. Keep short.',
      args: [],
    );
  }

  /// `Player`
  String get player {
    return Intl.message(
      'Player',
      name: 'player',
      desc: 'Title of the Player section in Settings. Keep short.',
      args: [],
    );
  }

  /// `Player bar`
  String get playerBar {
    return Intl.message(
      'Player bar',
      name: 'playerBar',
      desc:
          'Group header in Settings > Player (phones) for options of the collapsed player bar at the bottom of the screen. Keep short.',
      args: [],
    );
  }

  /// `Studio Mode and lyrics`
  String get playerSettingsSummaryDesktop {
    return Intl.message(
      'Studio Mode and lyrics',
      name: 'playerSettingsSummaryDesktop',
      desc:
          'Short summary line under the Player entry in the Settings list on desktop. "Studio Mode" is the name of the full-screen player.',
      args: [],
    );
  }

  /// `Landscape player and lyrics`
  String get playerSettingsSummaryMobile {
    return Intl.message(
      'Landscape player and lyrics',
      name: 'playerSettingsSummaryMobile',
      desc:
          'Short summary line under the Player entry in the Settings list on phones.',
      args: [],
    );
  }

  /// `Playing`
  String get playing {
    return Intl.message(
      'Playing',
      name: 'playing',
      desc:
          'Subtitle in the Play on picker for a device (or this TV) that is currently playing. Adjective. Keep short.',
      args: [],
    );
  }

  /// `Playing next`
  String get playingNext {
    return Intl.message(
      'Playing next',
      name: 'playingNext',
      desc:
          'Snackbar after the item was inserted to play next; also the CarPlay heading for upcoming songs in the queue. Keep short.',
      args: [],
    );
  }

  /// `Playing on {name}`
  String playingOn(String name) {
    return Intl.message(
      'Playing on $name',
      name: 'playingOn',
      desc:
          'Tooltip/label while casting. {name} is the speaker, TV or device name the audio is playing on.',
      args: [name],
    );
  }

  /// `Playing on a different server`
  String get playingOnADifferentServer {
    return Intl.message(
      'Playing on a different server',
      name: 'playingOnADifferentServer',
      desc:
          'Subtitle of a speaker in the Play on picker: it is playing music from another server than this account\'s.',
      args: [],
    );
  }

  /// `Playing on {name}. Choose a device`
  String playingOnChooseDevice(String name) {
    return Intl.message(
      'Playing on $name. Choose a device',
      name: 'playingOnChooseDevice',
      desc:
          'Screen-reader label of the output device button while casting. {name} is the device currently playing; the button opens the device picker.',
      args: [name],
    );
  }

  /// `Playlist`
  String get playlist {
    return Intl.message(
      'Playlist',
      name: 'playlist',
      desc:
          'The word "Playlist" used as a subtitle/type label, e.g. in Android Auto search results and downloaded items. Noun. Keep short.',
      args: [],
    );
  }

  /// `Playlist cover`
  String get playlistCover {
    return Intl.message(
      'Playlist cover',
      name: 'playlistCover',
      desc: 'Title of the playlist cover editor sheet.',
      args: [],
    );
  }

  /// `Playlist name`
  String get playlistName {
    return Intl.message(
      'Playlist name',
      name: 'playlistName',
      desc:
          'Placeholder of the name field in the Create playlist form. Keep short.',
      args: [],
    );
  }

  /// `This playlist has no songs yet.`
  String get playlistNoSongsYet {
    return Intl.message(
      'This playlist has no songs yet.',
      name: 'playlistNoSongsYet',
      desc:
          'Error when a playlist or mix has no songs (e.g. when saving a smart playlist that matched nothing).',
      args: [],
    );
  }

  /// `Playlist order`
  String get playlistOrder {
    return Intl.message(
      'Playlist order',
      name: 'playlistOrder',
      desc:
          'Sort option on a playlist page: the order defined in the playlist. Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{Played once this week} other{Played {count} times this week}}`
  String playedTimesThisWeek(int count) {
    return Intl.plural(
      count,
      one: 'Played once this week',
      other: 'Played $count times this week',
      name: 'playedTimesThisWeek',
      desc:
          'Line under a song title on the On Repeat tile: how many times the song was played in the last 7 days.',
      args: [count],
    );
  }

  /// `{count, plural, one{Played once in the last 30 days} other{Played {count} times in the last 30 days}}`
  String playedTimesLast30Days(int count) {
    return Intl.plural(
      count,
      one: 'Played once in the last 30 days',
      other: 'Played $count times in the last 30 days',
      name: 'playedTimesLast30Days',
      desc:
          'Line under a song title on the On Repeat tile: how many times the song was played in the last 30 days.',
      args: [count],
    );
  }

  /// `On repeat this week`
  String get onRepeatThisWeek {
    return Intl.message(
      'On repeat this week',
      name: 'onRepeatThisWeek',
      desc:
          'Line under a song count (e.g. "12 songs") on the On Repeat tile: songs played more than once in the last 7 days.',
      args: [],
    );
  }

  /// `Playlists`
  String get playlists {
    return Intl.message(
      'Playlists',
      name: 'playlists',
      desc:
          '"Playlists": browse tab, CarPlay/Android Auto tab/folder, search category. Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{{count} playlist} other{{count} playlists}}`
  String playlistsCount(int count) {
    return Intl.plural(
      count,
      one: '$count playlist',
      other: '$count playlists',
      name: 'playlistsCount',
      desc:
          'Count of playlists in the downloads overview. {count} is the number of downloaded playlists; use the plural forms of your language.',
      args: [count],
    );
  }

  /// `Plays in JellyBox`
  String get playsInJellybox {
    return Intl.message(
      'Plays in JellyBox',
      name: 'playsInJellybox',
      desc:
          'Smart playlist field and sort option: number of plays counted by JellyBox across the user\'s linked devices.',
      args: [],
    );
  }

  /// `Plays on this device`
  String get playsOnThisDevice {
    return Intl.message(
      'Plays on this device',
      name: 'playsOnThisDevice',
      desc:
          'Smart playlist field and sort option: number of plays counted on this device only.',
      args: [],
    );
  }

  /// `The JellyBox Relay plugin on this server is out of date. A server admin can update it under Dashboard → Plugins.`
  String get pluginOutOfDateNotice {
    return Intl.message(
      'The JellyBox Relay plugin on this server is out of date. A server admin can update it under Dashboard → Plugins.',
      name: 'pluginOutOfDateNotice',
      desc:
          'Banner when the server-side JellyBox Relay plugin is outdated. "JellyBox Relay" is a product name; "Dashboard → Plugins" names Jellyfin\'s admin menu.',
      args: [],
    );
  }

  /// `Popular`
  String get popular {
    return Intl.message(
      'Popular',
      name: 'popular',
      desc:
          'Artist page section heading above the artist\'s most popular songs.',
      args: [],
    );
  }

  /// `Possible MusicBrainz match, check it on the companion page`
  String get possibleMusicBrainzMatch {
    return Intl.message(
      'Possible MusicBrainz match, check it on the companion page',
      name: 'possibleMusicBrainzMatch',
      desc:
          'Match status of an imported album: an uncertain MusicBrainz match the user should review in the JellyBox Companion web page.',
      args: [],
    );
  }

  /// `Preview`
  String get preview {
    return Intl.message(
      'Preview',
      name: 'preview',
      desc:
          'Small badge on a track of a catalogue album that has a short audio preview, and the context menu item that plays it.',
      args: [],
    );
  }

  /// `Previous`
  String get previous {
    return Intl.message(
      'Previous',
      name: 'previous',
      desc: 'Accessibility label of the previous song button.',
      args: [],
    );
  }

  /// `Privacy`
  String get privacy {
    return Intl.message(
      'Privacy',
      name: 'privacy',
      desc:
          'Group header in Settings > About above privacy options (anonymous usage statistics). Keep short.',
      args: [],
    );
  }

  /// `Profiles`
  String get profiles {
    return Intl.message(
      'Profiles',
      name: 'profiles',
      desc: 'Section title in TV settings for user profiles.',
      args: [],
    );
  }

  /// `Infrequent (2/s)`
  String get progressBarInfrequent {
    return Intl.message(
      'Infrequent (2/s)',
      name: 'progressBarInfrequent',
      desc:
          'Option for how often the progress bar updates: 2 times a second. Keep short.',
      args: [],
    );
  }

  /// `Live`
  String get progressBarLive {
    return Intl.message(
      'Live',
      name: 'progressBarLive',
      desc:
          'Option for how often the progress bar updates: it moves smoothly all the time. Keep short.',
      args: [],
    );
  }

  /// `Medium (4/s)`
  String get progressBarMedium {
    return Intl.message(
      'Medium (4/s)',
      name: 'progressBarMedium',
      desc:
          'Option for how often the progress bar updates: 4 times a second. Keep short.',
      args: [],
    );
  }

  /// `Progress bar update frequency`
  String get progressBarUpdateFrequency {
    return Intl.message(
      'Progress bar update frequency',
      name: 'progressBarUpdateFrequency',
      desc:
          'Dropdown label in Settings > Interface, desktop only: how often the song progress bar is redrawn.',
      args: [],
    );
  }

  /// `On computers with lower-end hardware, updating less often can reduce resource usage while music plays.`
  String get progressBarUpdateFrequencyNote {
    return Intl.message(
      'On computers with lower-end hardware, updating less often can reduce resource usage while music plays.',
      name: 'progressBarUpdateFrequencyNote',
      desc: 'Help note under Progress bar update frequency.',
      args: [],
    );
  }

  /// `Project API key`
  String get projectApiKey {
    return Intl.message(
      'Project API key',
      name: 'projectApiKey',
      desc: 'Label and placeholder of the fanart.tv project API key field.',
      args: [],
    );
  }

  /// `Quality profile`
  String get qualityProfile {
    return Intl.message(
      'Quality profile',
      name: 'qualityProfile',
      desc:
          'Lidarr setting: which audio quality profile new additions use. Lidarr term.',
      args: [],
    );
  }

  /// `Queue`
  String get queue {
    return Intl.message(
      'Queue',
      name: 'queue',
      desc:
          'Tooltip on the queue button in the player (shows the play queue). Noun. Keep short.',
      args: [],
    );
  }

  /// `Queue cache`
  String get queueCache {
    return Intl.message(
      'Queue cache',
      name: 'queueCache',
      desc:
          'Unused. Name of the developer-only debug page listing songs cached ahead for the queue (the button currently uses hardcoded text in debug builds). Keep short.',
      args: [],
    );
  }

  /// `Queue is empty`
  String get queueIsEmpty {
    return Intl.message(
      'Queue is empty',
      name: 'queueIsEmpty',
      desc: 'Empty-state text in the CarPlay queue screen. Keep short.',
      args: [],
    );
  }

  /// `You will get a code to approve in an app where you are already signed in to this server.`
  String get quickConnectCodeHint {
    return Intl.message(
      'You will get a code to approve in an app where you are already signed in to this server.',
      name: 'quickConnectCodeHint',
      desc: 'Login page hint shown when Quick Connect sign-in is selected.',
      args: [],
    );
  }

  /// `The Quick Connect code expired. Try again.`
  String get quickConnectExpired {
    return Intl.message(
      'The Quick Connect code expired. Try again.',
      name: 'quickConnectExpired',
      desc:
          'Login error: the Jellyfin Quick Connect code timed out. Quick Connect is a Jellyfin feature name.',
      args: [],
    );
  }

  /// `On a device where you are already signed in, open Quick Connect in your user settings and enter this code.`
  String get quickConnectInstructions {
    return Intl.message(
      'On a device where you are already signed in, open Quick Connect in your user settings and enter this code.',
      name: 'quickConnectInstructions',
      desc:
          'Instructions in the Quick Connect dialog: enter the shown code on another device that is already signed in. Quick Connect is a Jellyfin feature name.',
      args: [],
    );
  }

  /// `Quick Connect is not available on this server.`
  String get quickConnectUnavailable {
    return Intl.message(
      'Quick Connect is not available on this server.',
      name: 'quickConnectUnavailable',
      desc: 'Login error: Quick Connect is disabled on this Jellyfin server.',
      args: [],
    );
  }

  /// `Quit JellyBox`
  String get quitJellybox {
    return Intl.message(
      'Quit JellyBox',
      name: 'quitJellybox',
      desc: 'Tray icon menu item (desktop) that quits the app.',
      args: [],
    );
  }

  /// `Random`
  String get random {
    return Intl.message(
      'Random',
      name: 'random',
      desc: 'Sort option: random order (CarPlay sort menu). Keep short.',
      args: [],
    );
  }

  /// `Random order`
  String get randomOrder {
    return Intl.message(
      'Random order',
      name: 'randomOrder',
      desc: 'Status line on a browse list sorted randomly.',
      args: [],
    );
  }

  /// `Rate`
  String get rate {
    return Intl.message(
      'Rate',
      name: 'rate',
      desc: 'Label above the five stars in a song menu. Verb. Keep short.',
      args: [],
    );
  }

  /// `Rating`
  String get rating {
    return Intl.message(
      'Rating',
      name: 'rating',
      desc:
          'Sort option on a playlist page: sort by star rating. Noun. Keep short.',
      args: [],
    );
  }

  /// `of album`
  String get ratingOfAlbum {
    return Intl.message(
      'of album',
      name: 'ratingOfAlbum',
      desc:
          'Smart playlist rule: shown after a rating field to say the rating is the album\'s rating. Reads as part of the rule, e.g. "Rating of album more than 3".',
      args: [],
    );
  }

  /// `of artist`
  String get ratingOfArtist {
    return Intl.message(
      'of artist',
      name: 'ratingOfArtist',
      desc:
          'Smart playlist rule: says the rating is the artist\'s rating. Reads as part of the rule, e.g. "Rating of artist more than 3".',
      args: [],
    );
  }

  /// `of song`
  String get ratingOfSong {
    return Intl.message(
      'of song',
      name: 'ratingOfSong',
      desc:
          'Smart playlist rule: says the rating is the song\'s own rating. Reads as part of the rule, e.g. "Rating of song more than 3".',
      args: [],
    );
  }

  /// `Read less`
  String get readLess {
    return Intl.message(
      'Read less',
      name: 'readLess',
      desc:
          'Link under an expanded artist biography that collapses it again. Counterpart of "Read more".',
      args: [],
    );
  }

  /// `Read more`
  String get readMore {
    return Intl.message(
      'Read more',
      name: 'readMore',
      desc:
          'Link under a shortened album description that expands it. Keep short.',
      args: [],
    );
  }

  /// `Read more on GitHub`
  String get readMoreOnGitHub {
    return Intl.message(
      'Read more on GitHub',
      name: 'readMoreOnGitHub',
      desc: 'Link to the project\'s GitHub page. GitHub is a product name.',
      args: [],
    );
  }

  /// `Reading Lidarr settings…`
  String get readingLidarrSettings {
    return Intl.message(
      'Reading Lidarr settings…',
      name: 'readingLidarrSettings',
      desc: 'Progress text while the app loads the Lidarr server settings.',
      args: [],
    );
  }

  /// `Reading the files…`
  String get readingTheFiles {
    return Intl.message(
      'Reading the files…',
      name: 'readingTheFiles',
      desc: 'Progress text while the companion plugin analyses uploaded files.',
      args: [],
    );
  }

  /// `Rebuild mixes (debug)`
  String get rebuildMixesDebug {
    return Intl.message(
      'Rebuild mixes (debug)',
      name: 'rebuildMixesDebug',
      desc:
          'Developer-only tooltip on the home page (debug builds): regenerate the daily mixes.',
      args: [],
    );
  }

  /// `Recent`
  String get recent {
    return Intl.message(
      'Recent',
      name: 'recent',
      desc: 'Heading above recent searches.',
      args: [],
    );
  }

  /// `Recent releases`
  String get recentReleases {
    return Intl.message(
      'Recent releases',
      name: 'recentReleases',
      desc:
          'Home page row title for albums sorted by release year, and group header in Settings > Home. Keep short.',
      args: [],
    );
  }

  /// `Albums ordered by release year, so new music stays visible when older albums are added to the library.`
  String get recentReleasesNote {
    return Intl.message(
      'Albums ordered by release year, so new music stays visible when older albums are added to the library.',
      name: 'recentReleasesNote',
      desc:
          'Help note in Settings > Home explaining how the Recent releases row is ordered.',
      args: [],
    );
  }

  /// `Colour cards from cover art`
  String get recentReleasesTintedSetting {
    return Intl.message(
      'Colour cards from cover art',
      name: 'recentReleasesTintedSetting',
      desc:
          'Checkbox label in Settings > Home: colour the Recent releases cards with colours from their cover art.',
      args: [],
    );
  }

  /// `Recently added`
  String get recentlyAdded {
    return Intl.message(
      'Recently added',
      name: 'recentlyAdded',
      desc:
          'Home row / CarPlay / Android Auto section title for albums recently added to the library. Keep short.',
      args: [],
    );
  }

  /// `Recently played`
  String get recentlyPlayed {
    return Intl.message(
      'Recently played',
      name: 'recentlyPlayed',
      desc:
          'Home row / CarPlay section title for items the user played recently. Keep short.',
      args: [],
    );
  }

  /// `Recently Updated`
  String get recentlyUpdated {
    return Intl.message(
      'Recently Updated',
      name: 'recentlyUpdated',
      desc:
          'Sort option in browse lists: items whose content was most recently added or changed first. Title case like the other sort options.',
      args: [],
    );
  }

  /// `Daily`
  String get refreshDaily {
    return Intl.message(
      'Daily',
      name: 'refreshDaily',
      desc: 'Smart playlist refresh option.',
      args: [],
    );
  }

  /// `Manually`
  String get refreshManually {
    return Intl.message(
      'Manually',
      name: 'refreshManually',
      desc: 'Smart playlist refresh option: only when the user asks.',
      args: [],
    );
  }

  /// `Refresh now`
  String get refreshNow {
    return Intl.message(
      'Refresh now',
      name: 'refreshNow',
      desc:
          'Tooltip on the button in Settings > Connection > Sync that refreshes content from the server immediately. Keep short.',
      args: [],
    );
  }

  /// `On opening`
  String get refreshOnOpening {
    return Intl.message(
      'On opening',
      name: 'refreshOnOpening',
      desc:
          'Smart playlist refresh option: the songs are recalculated every time the playlist is opened.',
      args: [],
    );
  }

  /// `Weekly`
  String get refreshWeekly {
    return Intl.message(
      'Weekly',
      name: 'refreshWeekly',
      desc: 'Smart playlist refresh option.',
      args: [],
    );
  }

  /// `Refreshing…`
  String get refreshing {
    return Intl.message(
      'Refreshing…',
      name: 'refreshing',
      desc:
          'Menu item shown in place of "Refresh now" while a smart playlist is being refreshed.',
      args: [],
    );
  }

  /// `Remote access needs a password on your Jellyfin user.`
  String get relayNoPassword {
    return Intl.message(
      'Remote access needs a password on your Jellyfin user.',
      name: 'relayNoPassword',
      desc:
          'Status in the Jellybox Link settings: remote access only works if the Jellyfin user has a password.',
      args: [],
    );
  }

  /// `Your Jellyfin user has no remote access seat. Ask the server's owner to give you one.`
  String get relayNotAssigned {
    return Intl.message(
      'Your Jellyfin user has no remote access seat. Ask the server\'s owner to give you one.',
      name: 'relayNotAssigned',
      desc:
          'Status in the Jellybox Link settings: the user has no remote access seat (license slot); the server owner must assign one.',
      args: [],
    );
  }

  /// `No remote access address for this server yet.`
  String get relayNotSetUp {
    return Intl.message(
      'No remote access address for this server yet.',
      name: 'relayNotSetUp',
      desc:
          'Status in the Jellybox Link settings: remote access is not set up for this server.',
      args: [],
    );
  }

  /// `This server's Jellybox Cloud plan has no free seat for your user. Ask the owner to make room.`
  String get relayPlanFull {
    return Intl.message(
      'This server\'s Jellybox Cloud plan has no free seat for your user. Ask the owner to make room.',
      name: 'relayPlanFull',
      desc:
          'Status in the Jellybox Link settings: the server owner\'s paid plan has no free seat (user slot). "Jellybox Cloud" is the old product name of Jellybox Link.',
      args: [],
    );
  }

  /// `Release notes`
  String get releaseNotes {
    return Intl.message(
      'Release notes',
      name: 'releaseNotes',
      desc:
          'Sidebar item with a bell icon that opens the app\'s release notes. Keep short.',
      args: [],
    );
  }

  /// `Compilation`
  String get releaseTypeCompilation {
    return Intl.message(
      'Compilation',
      name: 'releaseTypeCompilation',
      desc: 'Release type shown under a catalog album: a compilation.',
      args: [],
    );
  }

  /// `Single`
  String get releaseTypeSingle {
    return Intl.message(
      'Single',
      name: 'releaseTypeSingle',
      desc: 'Release type shown under a catalog album: a single.',
      args: [],
    );
  }

  /// `Release date`
  String get releaseDate {
    return Intl.message(
      'Release date',
      name: 'releaseDate',
      desc: 'Sort option for albums: order by release date.',
      args: [],
    );
  }

  /// `Released`
  String get released {
    return Intl.message(
      'Released',
      name: 'released',
      desc: 'Label of the release date in album details.',
      args: [],
    );
  }

  /// `Remember lyrics mode`
  String get rememberLyricsMode {
    return Intl.message(
      'Remember lyrics mode',
      name: 'rememberLyricsMode',
      desc:
          'Checkbox label in the Studio Mode settings: remember whether lyrics were shown and restore that next time.',
      args: [],
    );
  }

  /// `Remote`
  String get remote {
    return Intl.message(
      'Remote',
      name: 'remote',
      desc:
          'Label of the remote (away-from-home) server address row in Settings > Servers > Addresses. Adjective. Keep short.',
      args: [],
    );
  }

  /// `Remote access isn't working right now. The server may be off, or remote access was turned off for you. The server's owner can see why in Jellyfin under Dashboard → Plugins → JellyBox Remote Access.`
  String get remoteAccessNotWorking {
    return Intl.message(
      'Remote access isn\'t working right now. The server may be off, or remote access was turned off for you. The server\'s owner can see why in Jellyfin under Dashboard → Plugins → JellyBox Remote Access.',
      name: 'remoteAccessNotWorking',
      desc:
          'Status in the Jellybox Link settings when remote access fails. "Dashboard → Plugins → JellyBox Remote Access" names Jellyfin admin menu items; keep them.',
      args: [],
    );
  }

  /// `Remote address`
  String get remoteAddress {
    return Intl.message(
      'Remote address',
      name: 'remoteAddress',
      desc:
          'Title of the remote address form; also a connection type label (connected via the remote address). Keep short.',
      args: [],
    );
  }

  /// `A second address for the same server, such as a Tailscale, WireGuard or reverse proxy URL. Jellybox uses the home address when it answers and switches to this one when it does not.`
  String get remoteAddressDescription {
    return Intl.message(
      'A second address for the same server, such as a Tailscale, WireGuard or reverse proxy URL. Jellybox uses the home address when it answers and switches to this one when it does not.',
      name: 'remoteAddressDescription',
      desc:
          'Explanation in the remote address form. Tailscale and WireGuard are product names; "reverse proxy" is a technical term.',
      args: [],
    );
  }

  /// `Remove`
  String get remove {
    return Intl.message(
      'Remove',
      name: 'remove',
      desc: 'Tooltip of a delete/remove button. Keep short.',
      args: [],
    );
  }

  /// `Remove device`
  String get removeDevice {
    return Intl.message(
      'Remove device',
      name: 'removeDevice',
      desc:
          'Tooltip on a saved device in the output device picker; forgets the device.',
      args: [],
    );
  }

  /// `Remove download`
  String get removeDownload {
    return Intl.message(
      'Remove download',
      name: 'removeDownload',
      desc:
          'Action/tooltip that deletes a downloaded album or playlist from the device. Keep short.',
      args: [],
    );
  }

  /// `Remove download (it isn't updated)`
  String get removeDownloadNotUpdated {
    return Intl.message(
      'Remove download (it isn\'t updated)',
      name: 'removeDownloadNotUpdated',
      desc:
          'Tooltip on the download button of a downloaded item that can no longer be updated from the server: remove it.',
      args: [],
    );
  }

  /// `Remove your downloads first`
  String get removeDownloadsFirst {
    return Intl.message(
      'Remove your downloads first',
      name: 'removeDownloadsFirst',
      desc:
          'Title of the dialog shown when the download location cannot be changed because downloads exist.',
      args: [],
    );
  }

  /// `Downloads can be saved to {name} only when there are no downloads on this device, including downloads from your other servers and accounts. Remove them, then change this setting.`
  String removeDownloadsFirstBody(String name) {
    return Intl.message(
      'Downloads can be saved to $name only when there are no downloads on this device, including downloads from your other servers and accounts. Remove them, then change this setting.',
      name: 'removeDownloadsFirstBody',
      desc: 'Body of that dialog. {name} is the storage name, e.g. "SD card".',
      args: [name],
    );
  }

  /// `Remove from favourites`
  String get removeFromFavourites {
    return Intl.message(
      'Remove from favourites',
      name: 'removeFromFavourites',
      desc:
          'Context menu action that removes the item from favourites (unlike). Keep short.',
      args: [],
    );
  }

  /// `Remove from playlist`
  String get removeFromPlaylist {
    return Intl.message(
      'Remove from playlist',
      name: 'removeFromPlaylist',
      desc:
          'Context menu action on a song in a playlist that removes it from the playlist. Keep short.',
      args: [],
    );
  }

  /// `Remove from queue`
  String get removeFromQueue {
    return Intl.message(
      'Remove from queue',
      name: 'removeFromQueue',
      desc:
          'Context menu action on a song in the queue that removes it from the queue. Keep short.',
      args: [],
    );
  }

  /// `Remove group`
  String get removeGroup {
    return Intl.message(
      'Remove group',
      name: 'removeGroup',
      desc:
          'Tooltip on the remove button of a rule group in the smart playlist editor.',
      args: [],
    );
  }

  /// `Remove keys`
  String get removeKeys {
    return Intl.message(
      'Remove keys',
      name: 'removeKeys',
      desc: 'Button that deletes the user\'s own fanart.tv keys.',
      args: [],
    );
  }

  /// `Remove mix`
  String get removeMix {
    return Intl.message(
      'Remove mix',
      name: 'removeMix',
      desc: 'Context menu item that deletes a saved instant mix.',
      args: [],
    );
  }

  /// `Remove {name}`
  String removeNamed(String name) {
    return Intl.message(
      'Remove $name',
      name: 'removeNamed',
      desc:
          'Accessibility label of the button that removes a tag. {name} is the tag text.',
      args: [name],
    );
  }

  /// `Their servers are signed out on this device and their downloads are deleted.`
  String get removeProfileMessage {
    return Intl.message(
      'Their servers are signed out on this device and their downloads are deleted.',
      name: 'removeProfileMessage',
      desc: 'Body of the confirmation dialog for removing a profile.',
      args: [],
    );
  }

  /// `Remove {name}?`
  String removeProfileQuestion(String name) {
    return Intl.message(
      'Remove $name?',
      name: 'removeProfileQuestion',
      desc:
          'Title of the confirmation dialog for removing a profile. {name} is the profile name.',
      args: [name],
    );
  }

  /// `Remove remote address`
  String get removeRemoteAddress {
    return Intl.message(
      'Remove remote address',
      name: 'removeRemoteAddress',
      desc:
          'Tooltip on the delete button next to the remote server address. Keep short.',
      args: [],
    );
  }

  /// `Remove rule`
  String get removeRule {
    return Intl.message(
      'Remove rule',
      name: 'removeRule',
      desc:
          'Tooltip on the remove button of a rule in the smart playlist editor.',
      args: [],
    );
  }

  /// `Removed "{name}" from downloads`
  String removedFromDownloads(String name) {
    return Intl.message(
      'Removed "$name" from downloads',
      name: 'removedFromDownloads',
      desc:
          'Snackbar after a downloaded item was deleted. {name} is the album or playlist name.',
      args: [name],
    );
  }

  /// `Successfully removed item from playlist`
  String get removedFromPlaylist {
    return Intl.message(
      'Successfully removed item from playlist',
      name: 'removedFromPlaylist',
      desc: 'Snackbar after a song was removed from a playlist.',
      args: [],
    );
  }

  /// `Removed "{name}"`
  String removedName(String name) {
    return Intl.message(
      'Removed "$name"',
      name: 'removedName',
      desc: 'Snackbar after a saved mix is removed. {name} is the mix name.',
      args: [name],
    );
  }

  /// `Rename this device`
  String get renameThisDevice {
    return Intl.message(
      'Rename this device',
      name: 'renameThisDevice',
      desc:
          'Tooltip on the edit button next to the device name in Settings > Connection. Keep short.',
      args: [],
    );
  }

  /// `Repeat`
  String get repeat {
    return Intl.message(
      'Repeat',
      name: 'repeat',
      desc:
          'Android Auto button label for the repeat mode when repeat is off (tap to turn repeat on). Keep short.',
      args: [],
    );
  }

  /// `Repeat all`
  String get repeatAll {
    return Intl.message(
      'Repeat all',
      name: 'repeatAll',
      desc:
          'Android Auto button label: repeat mode is repeat the whole queue. Keep short.',
      args: [],
    );
  }

  /// `Repeat one`
  String get repeatOne {
    return Intl.message(
      'Repeat one',
      name: 'repeatOne',
      desc:
          'Android Auto button label: repeat mode is repeat the current song. Keep short.',
      args: [],
    );
  }

  /// `Replace`
  String get replace {
    return Intl.message(
      'Replace',
      name: 'replace',
      desc:
          'Button: replace the existing album with the imported one. Keep short.',
      args: [],
    );
  }

  /// `Reset`
  String get reset {
    return Intl.message(
      'Reset',
      name: 'reset',
      desc:
          'Tooltip on a button in the studio mode tuning panel that restores the default visual settings.',
      args: [],
    );
  }

  /// `Restart JellyBox to apply`
  String get restartJellyboxToApply {
    return Intl.message(
      'Restart JellyBox to apply',
      name: 'restartJellyboxToApply',
      desc:
          'Snackbar after changing the TV mode setting; the change takes effect after restarting the app.',
      args: [],
    );
  }

  /// `Resume`
  String get resume {
    return Intl.message(
      'Resume',
      name: 'resume',
      desc:
          'Button on an album or playlist page that continues playback from where the user stopped (keep short).',
      args: [],
    );
  }

  /// `Resume · {song}`
  String resumeAtSong(String song) {
    return Intl.message(
      'Resume · $song',
      name: 'resumeAtSong',
      desc:
          'Context menu item on an album or playlist with a saved resume point: continues playback from that song. {song} is the song title.',
      args: [song],
    );
  }

  /// `Resync`
  String get resync {
    return Intl.message(
      'Resync',
      name: 'resync',
      desc: 'Button that syncs everything again with Jellybox Link.',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message(
      'Retry',
      name: 'retry',
      desc: '"Retry" button after a load failure. Verb. Keep short.',
      args: [],
    );
  }

  /// `Reverse order`
  String get reverseOrder {
    return Intl.message(
      'Reverse order',
      name: 'reverseOrder',
      desc: 'Accessibility label of the button that flips the sort direction.',
      args: [],
    );
  }

  /// `Right`
  String get right {
    return Intl.message(
      'Right',
      name: 'right',
      desc: 'Lyrics text alignment option (Left / Middle / Right). Keep short.',
      args: [],
    );
  }

  /// `Right side`
  String get rightSide {
    return Intl.message(
      'Right side',
      name: 'rightSide',
      desc:
          'Studio Mode lyrics placement option: show lyrics on the right side of the screen. Keep short.',
      args: [],
    );
  }

  /// `Create an API key on rocksky.app under API Applications and paste it here.`
  String get rockskyApiKeyIntro {
    return Intl.message(
      'Create an API key on rocksky.app under API Applications and paste it here.',
      name: 'rockskyApiKeyIntro',
      desc:
          'Instructions in the Rocksky connect form. rocksky.app is a website; "API Applications" names a menu on that site.',
      args: [],
    );
  }

  /// `Root folder`
  String get rootFolder {
    return Intl.message(
      'Root folder',
      name: 'rootFolder',
      desc:
          'Lidarr setting: the folder where Lidarr stores music. Lidarr term.',
      args: [],
    );
  }

  /// `Rows`
  String get rows {
    return Intl.message(
      'Rows',
      name: 'rows',
      desc:
          '"Rows": layout option on the Browse page (list rows vs cards), and group header in Settings > Home above home page row options. Keep short.',
      args: [],
    );
  }

  /// `before the last`
  String get ruleBeforeTheLast {
    return Intl.message(
      'before the last',
      name: 'ruleBeforeTheLast',
      desc:
          'Smart playlist rule operator for Date added, followed by a number and a period unit, e.g. "Date added before the last 30 days".',
      args: [],
    );
  }

  /// `between`
  String get ruleBetween {
    return Intl.message(
      'between',
      name: 'ruleBetween',
      desc: 'Smart playlist rule operator for a range of two numbers.',
      args: [],
    );
  }

  /// `contains`
  String get ruleContains {
    return Intl.message(
      'contains',
      name: 'ruleContains',
      desc: 'Smart playlist rule operator for text fields.',
      args: [],
    );
  }

  /// `doesn't contain`
  String get ruleDoesNotContain {
    return Intl.message(
      'doesn\'t contain',
      name: 'ruleDoesNotContain',
      desc: 'Smart playlist rule operator for text fields.',
      args: [],
    );
  }

  /// `ever`
  String get ruleEver {
    return Intl.message(
      'ever',
      name: 'ruleEver',
      desc:
          'Smart playlist rule operator for Last played: the song was played at least once.',
      args: [],
    );
  }

  /// `in the last`
  String get ruleInTheLast {
    return Intl.message(
      'in the last',
      name: 'ruleInTheLast',
      desc:
          'Smart playlist rule operator followed by a number and a period unit, e.g. "Last played in the last 7 days".',
      args: [],
    );
  }

  /// `is`
  String get ruleIs {
    return Intl.message(
      'is',
      name: 'ruleIs',
      desc:
          'Smart playlist rule operator: the field equals or is one of the given values.',
      args: [],
    );
  }

  /// `is empty`
  String get ruleIsEmpty {
    return Intl.message(
      'is empty',
      name: 'ruleIsEmpty',
      desc: 'Smart playlist rule operator: the field has no value.',
      args: [],
    );
  }

  /// `is in`
  String get ruleIsIn {
    return Intl.message(
      'is in',
      name: 'ruleIsIn',
      desc:
          'Smart playlist rule operator: the song is in the chosen playlists.',
      args: [],
    );
  }

  /// `is liked`
  String get ruleIsLiked {
    return Intl.message(
      'is liked',
      name: 'ruleIsLiked',
      desc: 'Smart playlist rule operator for the Liked field.',
      args: [],
    );
  }

  /// `is not`
  String get ruleIsNot {
    return Intl.message(
      'is not',
      name: 'ruleIsNot',
      desc:
          'Smart playlist rule operator: the field is none of the given values.',
      args: [],
    );
  }

  /// `is not in`
  String get ruleIsNotIn {
    return Intl.message(
      'is not in',
      name: 'ruleIsNotIn',
      desc:
          'Smart playlist rule operator: the song is not in the chosen playlists.',
      args: [],
    );
  }

  /// `is not liked`
  String get ruleIsNotLiked {
    return Intl.message(
      'is not liked',
      name: 'ruleIsNotLiked',
      desc: 'Smart playlist rule operator for the Liked field.',
      args: [],
    );
  }

  /// `is set`
  String get ruleIsSet {
    return Intl.message(
      'is set',
      name: 'ruleIsSet',
      desc: 'Smart playlist rule operator: the field has any value.',
      args: [],
    );
  }

  /// `less than`
  String get ruleLessThan {
    return Intl.message(
      'less than',
      name: 'ruleLessThan',
      desc:
          'Smart playlist rule operator for numbers (rating, play count, year).',
      args: [],
    );
  }

  /// `longer than`
  String get ruleLongerThan {
    return Intl.message(
      'longer than',
      name: 'ruleLongerThan',
      desc: 'Smart playlist rule operator for Length (song duration).',
      args: [],
    );
  }

  /// `more than`
  String get ruleMoreThan {
    return Intl.message(
      'more than',
      name: 'ruleMoreThan',
      desc:
          'Smart playlist rule operator for numbers (rating, play count, year).',
      args: [],
    );
  }

  /// `never`
  String get ruleNever {
    return Intl.message(
      'never',
      name: 'ruleNever',
      desc:
          'Smart playlist rule operator for Last played: the song was never played.',
      args: [],
    );
  }

  /// `no`
  String get ruleNo {
    return Intl.message(
      'no',
      name: 'ruleNo',
      desc: 'Smart playlist rule operator for a yes/no field.',
      args: [],
    );
  }

  /// `not in the last`
  String get ruleNotInTheLast {
    return Intl.message(
      'not in the last',
      name: 'ruleNotInTheLast',
      desc:
          'Smart playlist rule operator followed by a number and a period unit, e.g. "Last played not in the last 7 days".',
      args: [],
    );
  }

  /// `shorter than`
  String get ruleShorterThan {
    return Intl.message(
      'shorter than',
      name: 'ruleShorterThan',
      desc: 'Smart playlist rule operator for Length (song duration).',
      args: [],
    );
  }

  /// `yes`
  String get ruleYes {
    return Intl.message(
      'yes',
      name: 'ruleYes',
      desc: 'Smart playlist rule operator for a yes/no field.',
      args: [],
    );
  }

  /// `Rules`
  String get rules {
    return Intl.message(
      'Rules',
      name: 'rules',
      desc: 'Heading above the rules in the smart playlist editor.',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message(
      'Save',
      name: 'save',
      desc: '"Save" submit button in forms. Verb. Keep short.',
      args: [],
    );
  }

  /// `Save as playlist`
  String get saveAsPlaylist {
    return Intl.message(
      'Save as playlist',
      name: 'saveAsPlaylist',
      desc:
          'Context menu item that saves the current songs of a smart playlist as a normal playlist on the server.',
      args: [],
    );
  }

  /// `Saves the current songs as a normal playlist on your server. It does not change when this smart playlist updates.`
  String get saveAsPlaylistNote {
    return Intl.message(
      'Saves the current songs as a normal playlist on your server. It does not change when this smart playlist updates.',
      name: 'saveAsPlaylistNote',
      desc: 'Explanation in the \'Save as playlist\' form of a smart playlist.',
      args: [],
    );
  }

  /// `Save lyrics state`
  String get saveLyricsState {
    return Intl.message(
      'Save lyrics state',
      name: 'saveLyricsState',
      desc:
          'TV setting (switch): remember whether lyrics were shown on the now-playing screen.',
      args: [],
    );
  }

  /// `Saved "{name}" to your server`
  String savedNameToServer(String name) {
    return Intl.message(
      'Saved "$name" to your server',
      name: 'savedNameToServer',
      desc:
          'Snackbar after a smart playlist was saved as a normal playlist on the server. {name} is the smart playlist name.',
      args: [name],
    );
  }

  /// `Saving…`
  String get saving {
    return Intl.message(
      'Saving…',
      name: 'saving',
      desc: 'Button label while a save is running.',
      args: [],
    );
  }

  /// `Scan again`
  String get scanAgain {
    return Intl.message(
      'Scan again',
      name: 'scanAgain',
      desc:
          'Tooltip on the button in the output device picker that searches the network for devices again. Keep short.',
      args: [],
    );
  }

  /// `SD card`
  String get sdCard {
    return Intl.message(
      'SD card',
      name: 'sdCard',
      desc:
          'Download location option (Android): the removable SD card. Keep short.',
      args: [],
    );
  }

  /// `SD card (missing)`
  String get sdCardMissing {
    return Intl.message(
      'SD card (missing)',
      name: 'sdCardMissing',
      desc:
          'Download location option when the selected SD card is not inserted. Keep short.',
      args: [],
    );
  }

  /// `Search`
  String get search {
    return Intl.message(
      'Search',
      name: 'search',
      desc:
          '"Search": tooltip on the search button and CarPlay tab title. Keep short.',
      args: [],
    );
  }

  /// `Search again`
  String get searchAgain {
    return Intl.message(
      'Search again',
      name: 'searchAgain',
      desc: 'Button or tooltip that repeats a search. Keep short.',
      args: [],
    );
  }

  /// `Search failed`
  String get searchFailed {
    return Intl.message(
      'Search failed',
      name: 'searchFailed',
      desc: 'Title shown when a search request failed.',
      args: [],
    );
  }

  /// `Search failed. Try again.`
  String get searchFailedTryAgain {
    return Intl.message(
      'Search failed. Try again.',
      name: 'searchFailedTryAgain',
      desc: 'Error in search results when the search request failed.',
      args: [],
    );
  }

  /// `Artists, albums, songs`
  String get searchHintArtistsAlbumsSongs {
    return Intl.message(
      'Artists, albums, songs',
      name: 'searchHintArtistsAlbumsSongs',
      desc: 'Hint in the search field.',
      args: [],
    );
  }

  /// `Searching…`
  String get searching {
    return Intl.message(
      'Searching…',
      name: 'searching',
      desc:
          'Status shown while the app looks for speakers and other devices on the network. Keep short.',
      args: [],
    );
  }

  /// `Holiday touches (snow, Santa hat, snowman, greetings)`
  String get seasonalEffectsSetting {
    return Intl.message(
      'Holiday touches (snow, Santa hat, snowman, greetings)',
      name: 'seasonalEffectsSetting',
      desc:
          'Checkbox label in Settings > Interface: show holiday decorations (snow, Santa hat, snowman, greetings).',
      args: [],
    );
  }

  /// `See all`
  String get seeAll {
    return Intl.message(
      'See all',
      name: 'seeAll',
      desc: 'Link that opens the full list of a section.',
      args: [],
    );
  }

  /// `See all {count}`
  String seeAllCount(int count) {
    return Intl.message(
      'See all $count',
      name: 'seeAllCount',
      desc:
          'Link that opens the full list of a search section. {count} is the number of results.',
      args: [count],
    );
  }

  /// `See less`
  String get seeLess {
    return Intl.message(
      'See less',
      name: 'seeLess',
      desc:
          'Button under the expanded popular songs on the artist page that shortens the list again.',
      args: [],
    );
  }

  /// `See more`
  String get seeMore {
    return Intl.message(
      'See more',
      name: 'seeMore',
      desc:
          'Button under the popular songs on the artist page that shows the full list.',
      args: [],
    );
  }

  /// `Select a playlist`
  String get selectAPlaylist {
    return Intl.message(
      'Select a playlist',
      name: 'selectAPlaylist',
      desc: 'Hint in the dropdown of the Add to playlist sheet. Keep short.',
      args: [],
    );
  }

  /// `Select Library`
  String get selectLibrary {
    return Intl.message(
      'Select Library',
      name: 'selectLibrary',
      desc:
          'Title on the library page where the user chooses which server library to browse. Keep short.',
      args: [],
    );
  }

  /// `{host} uses a self-signed certificate, so its identity cannot be verified automatically.`
  String selfSignedCertificate(String host) {
    return Intl.message(
      '$host uses a self-signed certificate, so its identity cannot be verified automatically.',
      name: 'selfSignedCertificate',
      desc:
          'Text in the certificate trust dialog. {host} is the server\'s host name.',
      args: [host],
    );
  }

  /// `Send the app log`
  String get sendAppLog {
    return Intl.message(
      'Send the app log',
      name: 'sendAppLog',
      desc:
          'Entry title in Settings > Support that shares the app log file (on devices that can share files).',
      args: [],
    );
  }

  /// `Send files…`
  String get sendFiles {
    return Intl.message(
      'Send files…',
      name: 'sendFiles',
      desc:
          'Button that picks music files and sends them to the companion plugin for upload.',
      args: [],
    );
  }

  /// `Send music…`
  String get sendMusic {
    return Intl.message(
      'Send music…',
      name: 'sendMusic',
      desc:
          'Button in companion settings that picks music files to upload to the server.',
      args: [],
    );
  }

  /// `Separate page`
  String get separatePage {
    return Intl.message(
      'Separate page',
      name: 'separatePage',
      desc:
          'Studio Mode lyrics placement option: show lyrics on their own page. Keep short.',
      args: [],
    );
  }

  /// `Server`
  String get server {
    return Intl.message(
      'Server',
      name: 'server',
      desc: 'Small label above the selected server on the TV sign-in screen.',
      args: [],
    );
  }

  /// `Server address`
  String get serverAddress {
    return Intl.message(
      'Server address',
      name: 'serverAddress',
      desc: 'Label of the server URL field.',
      args: [],
    );
  }

  /// `This server is already added.`
  String get serverAlreadyAdded {
    return Intl.message(
      'This server is already added.',
      name: 'serverAlreadyAdded',
      desc:
          'Error when adding a server account that already exists in the app.',
      args: [],
    );
  }

  /// `Server: {name}`
  String serverNamed(String name) {
    return Intl.message(
      'Server: $name',
      name: 'serverNamed',
      desc:
          'Entry in the library picker that switches to another server. {name} is the server name.',
      args: [name],
    );
  }

  /// `Server is not accessible. Check the server URL and your connection.`
  String get serverNotAccessible {
    return Intl.message(
      'Server is not accessible. Check the server URL and your connection.',
      name: 'serverNotAccessible',
      desc: 'Sign-in error when the music server could not be reached.',
      args: [],
    );
  }

  /// `This server speaks more than one API`
  String get serverSpeaksMultipleApis {
    return Intl.message(
      'This server speaks more than one API',
      name: 'serverSpeaksMultipleApis',
      desc:
          'Label above the API choice at login when the server supports several APIs (e.g. Jellyfin and Subsonic).',
      args: [],
    );
  }

  /// `Server URL`
  String get serverUrl {
    return Intl.message(
      'Server URL',
      name: 'serverUrl',
      desc:
          'Field label for the server address (login page, Koito connect form). Keep short.',
      args: [],
    );
  }

  /// `Server URL and API key are required`
  String get serverUrlAndApiKeyRequired {
    return Intl.message(
      'Server URL and API key are required',
      name: 'serverUrlAndApiKeyRequired',
      desc:
          'Login page error when signing in with an API key and either the server URL or the key is empty.',
      args: [],
    );
  }

  /// `Server URL and login are required`
  String get serverUrlAndLoginRequired {
    return Intl.message(
      'Server URL and login are required',
      name: 'serverUrlAndLoginRequired',
      desc:
          'Login validation error when the server address or user name is empty.',
      args: [],
    );
  }

  /// `Server URL is invalid. Try something like 192.168.1.10:8096 or jellyfin.example.com`
  String get serverUrlInvalid {
    return Intl.message(
      'Server URL is invalid. Try something like 192.168.1.10:8096 or jellyfin.example.com',
      name: 'serverUrlInvalid',
      desc:
          'Login validation error with example addresses; keep the examples unchanged.',
      args: [],
    );
  }

  /// `Server URL is required`
  String get serverUrlRequired {
    return Intl.message(
      'Server URL is required',
      name: 'serverUrlRequired',
      desc: 'Login validation error when the server address is empty.',
      args: [],
    );
  }

  /// `Servers`
  String get servers {
    return Intl.message(
      'Servers',
      name: 'servers',
      desc: 'Title of the Servers section in Settings. Keep short.',
      args: [],
    );
  }

  /// `Accounts and addresses`
  String get serversSettingsSummary {
    return Intl.message(
      'Accounts and addresses',
      name: 'serversSettingsSummary',
      desc: 'Short summary line under the Servers entry in the Settings list.',
      args: [],
    );
  }

  /// `{service} rejected the saved {kind, select, apiKey{API key} other{user token}}. Connect again with a new one.`
  String serviceRejectedSavedToken(String kind, String service) {
    return Intl.message(
      '$service rejected the saved ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}. Connect again with a new one.',
      name: 'serviceRejectedSavedToken',
      desc:
          'Error when the scrobbling service stopped accepting the stored key/token. {service} is the service name. {kind} is "apiKey" or "userToken" and picks the wording; translate both branches.',
      args: [kind, service],
    );
  }

  /// `{service} did not accept this {kind, select, apiKey{API key} other{user token}}`
  String serviceRejectedToken(String kind, String service) {
    return Intl.message(
      '$service did not accept this ${Intl.select(kind, {'apiKey': 'API key', 'other': 'user token'})}',
      name: 'serviceRejectedToken',
      desc:
          'Error when the scrobbling service rejected the entered key/token. {service} is the service name. {kind} is "apiKey" or "userToken" and picks the wording; translate both branches.',
      args: [kind, service],
    );
  }

  /// `Set up`
  String get setUp {
    return Intl.message(
      'Set up',
      name: 'setUp',
      desc: 'Button that starts setting up an integration. Keep short.',
      args: [],
    );
  }

  /// `Set up the JellyBox Relay plugin`
  String get setUpRelayPlugin {
    return Intl.message(
      'Set up the JellyBox Relay plugin',
      name: 'setUpRelayPlugin',
      desc:
          'Link in the Jellybox Link settings to instructions for installing the JellyBox Relay plugin on the server (product name).',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message(
      'Settings',
      name: 'settings',
      desc:
          '"Settings": main navigation entry and title of the Settings page. Keep short.',
      args: [],
    );
  }

  /// `Advection`
  String get shaderAdvection {
    return Intl.message(
      'Advection',
      name: 'shaderAdvection',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Slider: how far colours are carried along by the flow (fluid simulation term). Keep short.',
      args: [],
    );
  }

  /// `Clock fps`
  String get shaderClockFps {
    return Intl.message(
      'Clock fps',
      name: 'shaderClockFps',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Frames per second of the animation. Keep short.',
      args: [],
    );
  }

  /// `Cover colours in water`
  String get shaderCoverColors {
    return Intl.message(
      'Cover colours in water',
      name: 'shaderCoverColors',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Slider: how many colours from the album cover are mixed into the water. Keep short.',
      args: [],
    );
  }

  /// `Dissipation`
  String get shaderDissipation {
    return Intl.message(
      'Dissipation',
      name: 'shaderDissipation',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Slider: how quickly ripples fade (fluid simulation term). Keep short.',
      args: [],
    );
  }

  /// `Flow map size`
  String get shaderFlowMapSize {
    return Intl.message(
      'Flow map size',
      name: 'shaderFlowMapSize',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Slider: resolution of the simulated flow, in pixels. Keep short.',
      args: [],
    );
  }

  /// `React to mouse movement`
  String get shaderReactToMouse {
    return Intl.message(
      'React to mouse movement',
      name: 'shaderReactToMouse',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Switch: the water ripples follow the mouse pointer. Keep short.',
      args: [],
    );
  }

  /// `Strength`
  String get shaderStrength {
    return Intl.message(
      'Strength',
      name: 'shaderStrength',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Slider: how strongly the pointer pushes the water. Keep short.',
      args: [],
    );
  }

  /// `Stroke width`
  String get shaderStrokeWidth {
    return Intl.message(
      'Stroke width',
      name: 'shaderStrokeWidth',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Slider: width of the pointer\'s trail in the water. Keep short.',
      args: [],
    );
  }

  /// `Velocity gain`
  String get shaderVelocityGain {
    return Intl.message(
      'Velocity gain',
      name: 'shaderVelocityGain',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Slider: multiplier for the flow speed. Keep short.',
      args: [],
    );
  }

  /// `Velocity smoothing`
  String get shaderVelocitySmoothing {
    return Intl.message(
      'Velocity smoothing',
      name: 'shaderVelocitySmoothing',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Slider: how much the flow speed is smoothed. Keep short.',
      args: [],
    );
  }

  /// `Water colours`
  String get shaderWaterColors {
    return Intl.message(
      'Water colours',
      name: 'shaderWaterColors',
      desc:
          'Label in the Studio Mode "Flow tuning" panel for the fluid background. Switch: tint the water with colours. Keep short.',
      args: [],
    );
  }

  /// `Shadow`
  String get shadow {
    return Intl.message(
      'Shadow',
      name: 'shadow',
      desc:
          'Dropdown label in Settings > Interface: strength of the shadow under panels. Keep short.',
      args: [],
    );
  }

  /// `Share`
  String get share {
    return Intl.message(
      'Share',
      name: 'share',
      desc:
          'Button in the dialog that sends the list of found DLNA devices to the developer. Verb. Keep short.',
      args: [],
    );
  }

  /// `Share this device list with the developer`
  String get shareDeviceListWithDeveloper {
    return Intl.message(
      'Share this device list with the developer',
      name: 'shareDeviceListWithDeveloper',
      desc:
          'Tooltip on the button in the output device picker that sends the list of discovered devices to the developer for debugging.',
      args: [],
    );
  }

  /// `{count, plural, one{Send the details of the DLNA device on your network? It stays private and is only used to build proper support for different manufacturers.} other{Send the details of the {count} DLNA devices on your network? It stays private and is only used to build proper support for different manufacturers.}}`
  String shareDevicesDialogBody(int count) {
    return Intl.plural(
      count,
      one:
          'Send the details of the DLNA device on your network? It stays private and is only used to build proper support for different manufacturers.',
      other:
          'Send the details of the $count DLNA devices on your network? It stays private and is only used to build proper support for different manufacturers.',
      name: 'shareDevicesDialogBody',
      desc:
          'Body of the dialog asking to send discovered DLNA device details. {count} is the number of DLNA devices found; use the plural forms of your language.',
      args: [count],
    );
  }

  /// `Share list`
  String get shareList {
    return Intl.message(
      'Share list',
      name: 'shareList',
      desc:
          'Link in the cast picker that shares the list of found devices with the developer.',
      args: [],
    );
  }

  /// `Share what JellyBox found?`
  String get shareWhatJellyboxFound {
    return Intl.message(
      'Share what JellyBox found?',
      name: 'shareWhatJellyboxFound',
      desc:
          'Title of the dialog asking to send the discovered device list to the developer. JellyBox is the app name.',
      args: [],
    );
  }

  /// `Shared secret`
  String get sharedSecret {
    return Intl.message(
      'Shared secret',
      name: 'sharedSecret',
      desc: 'Label and placeholder of the Last.fm API shared secret field.',
      args: [],
    );
  }

  /// `Show`
  String get show {
    return Intl.message(
      'Show',
      name: 'show',
      desc: 'Generic action that reveals something. Keep short.',
      args: [],
    );
  }

  /// `Show albums as`
  String get showAlbumsAs {
    return Intl.message(
      'Show albums as',
      name: 'showAlbumsAs',
      desc:
          'Dropdown label in Settings > Interface > Artist page: show the artist\'s albums as cards or a list. Keep short.',
      args: [],
    );
  }

  /// `Show all {count} songs`
  String showAllSongs(int count) {
    return Intl.message(
      'Show all $count songs',
      name: 'showAllSongs',
      desc:
          'Button on the Favourites page that opens the full list of liked songs. {count} is the total number of liked songs.',
      args: [count],
    );
  }

  /// `Show the app log`
  String get showAppLog {
    return Intl.message(
      'Show the app log',
      name: 'showAppLog',
      desc:
          'Entry title in Settings > Support that displays the app log (on devices that cannot share files).',
      args: [],
    );
  }

  /// `{count, plural, one{Show 1 hidden live cover} other{Show {count} hidden live covers}}`
  String showHiddenLiveCovers(int count) {
    return Intl.plural(
      count,
      one: 'Show 1 hidden live cover',
      other: 'Show $count hidden live covers',
      name: 'showHiddenLiveCovers',
      desc:
          'Button in Settings > Interface > Live cover art that restores animated covers the user hid. {count} is the number of hidden covers; use the plural forms of your language.',
      args: [count],
    );
  }

  /// `Show in landscape mode`
  String get showInLandscapeMode {
    return Intl.message(
      'Show in landscape mode',
      name: 'showInLandscapeMode',
      desc:
          'Checkbox label in Settings > Interface > Live cover art: play animated covers in the landscape player.',
      args: [],
    );
  }

  /// `Show JellyBox`
  String get showJellybox {
    return Intl.message(
      'Show JellyBox',
      name: 'showJellybox',
      desc:
          'Tray icon menu item (desktop) that brings the hidden JellyBox window back.',
      args: [],
    );
  }

  /// `Show JellyBox title`
  String get showJellyboxTitle {
    return Intl.message(
      'Show JellyBox title',
      name: 'showJellyboxTitle',
      desc:
          'Setting, on by default: shows the large JellyBox title at the top of the home page. When off, the app icon appears next to the Home tab instead.',
      args: [],
    );
  }

  /// `Show less`
  String get showLess {
    return Intl.message(
      'Show less',
      name: 'showLess',
      desc:
          'Link under an expanded album description that shortens it again. Keep short.',
      args: [],
    );
  }

  /// `Show live cover`
  String get showLiveCover {
    return Intl.message(
      'Show live cover',
      name: 'showLiveCover',
      desc:
          'Context menu item that shows the animated (video) album cover again for this album.',
      args: [],
    );
  }

  /// `Show lyrics`
  String get showLyrics {
    return Intl.message(
      'Show lyrics',
      name: 'showLyrics',
      desc:
          'Dropdown label in the Studio Mode settings: where lyrics are shown (left side, right side, separate page). Keep short.',
      args: [],
    );
  }

  /// `Show mini player`
  String get showMiniPlayer {
    return Intl.message(
      'Show mini player',
      name: 'showMiniPlayer',
      desc:
          'TV setting (switch): show the small now-playing bar while browsing.',
      args: [],
    );
  }

  /// `Show moods under playlists section`
  String get showMoodsUnderPlaylists {
    return Intl.message(
      'Show moods under playlists section',
      name: 'showMoodsUnderPlaylists',
      desc:
          'Checkbox label in Settings > Home: list mood playlists in the regular Playlists section instead of in their own Moods row.',
      args: [],
    );
  }

  /// `Show on album page`
  String get showOnAlbumPage {
    return Intl.message(
      'Show on album page',
      name: 'showOnAlbumPage',
      desc:
          'Checkbox label in Settings > Interface > Live cover art: play animated covers on album pages.',
      args: [],
    );
  }

  /// `Show on Playing now`
  String get showOnPlayingNow {
    return Intl.message(
      'Show on Playing now',
      name: 'showOnPlayingNow',
      desc:
          'Checkbox label in Settings > Interface > Live cover art: play animated covers on the Playing now (full player) screen. "Playing now" is the name of that screen.',
      args: [],
    );
  }

  /// `Show quality badges`
  String get showQualityBadges {
    return Intl.message(
      'Show quality badges',
      name: 'showQualityBadges',
      desc:
          'Checkbox in Settings > Interface: shows audio quality badges (e.g. FLAC, 320 kbps) on song rows.',
      args: [],
    );
  }

  /// `This will show quality badges on song rows. Keep in mind that local file quality will be shown if a local file is present. Otherwise server file quality is used.`
  String get showQualityBadgesNote {
    return Intl.message(
      'This will show quality badges on song rows. Keep in mind that local file quality will be shown if a local file is present. Otherwise server file quality is used.',
      name: 'showQualityBadgesNote',
      desc:
          'Help note under Show quality badges: a downloaded copy\'s quality is shown when there is one, otherwise the server file\'s quality.',
      args: [],
    );
  }

  /// `Show recently played row`
  String get showRecentlyPlayedRow {
    return Intl.message(
      'Show recently played row',
      name: 'showRecentlyPlayedRow',
      desc:
          'TV setting (switch): show the "Recently played" row on the home page.',
      args: [],
    );
  }

  /// `Show the code`
  String get showTheCode {
    return Intl.message(
      'Show the code',
      name: 'showTheCode',
      desc: 'Link that shows the pairing code again.',
      args: [],
    );
  }

  /// `Shown`
  String get shown {
    return Intl.message(
      'Shown',
      name: 'shown',
      desc: 'State label of an option that is visible, opposite of hidden.',
      args: [],
    );
  }

  /// `Shuffle`
  String get shuffle {
    return Intl.message(
      'Shuffle',
      name: 'shuffle',
      desc:
          'Android Auto button label for shuffle when it is off (tap to turn on). Keep short.',
      args: [],
    );
  }

  /// `Shuffle on`
  String get shuffleOn {
    return Intl.message(
      'Shuffle on',
      name: 'shuffleOn',
      desc: 'Android Auto button label when shuffle is on. Keep short.',
      args: [],
    );
  }

  /// `Shuffle play`
  String get shufflePlay {
    return Intl.message(
      'Shuffle play',
      name: 'shufflePlay',
      desc:
          'Tooltip on the button on album/playlist pages that plays the songs in random order. Keep short.',
      args: [],
    );
  }

  /// `Sidebar and player`
  String get sidebarAndPlayer {
    return Intl.message(
      'Sidebar and player',
      name: 'sidebarAndPlayer',
      desc:
          'Dropdown label in Settings > Interface for the style of the sidebar and player panels (hard edges / floating). Keep short.',
      args: [],
    );
  }

  /// `Sign in`
  String get signIn {
    return Intl.message(
      'Sign in',
      name: 'signIn',
      desc: 'Submit button on the login page. Verb. Keep short.',
      args: [],
    );
  }

  /// `Sign in again`
  String get signInAgain {
    return Intl.message(
      'Sign in again',
      name: 'signInAgain',
      desc:
          'Status under a saved account whose login expired: the user must sign in again. Keep short.',
      args: [],
    );
  }

  /// `Sign in on your phone`
  String get signInOnYourPhone {
    return Intl.message(
      'Sign in on your phone',
      name: 'signInOnYourPhone',
      desc:
          'Title of the placeholder item in Android Auto when no account is signed in.',
      args: [],
    );
  }

  /// `Sign in to start listening`
  String get signInToStartListening {
    return Intl.message(
      'Sign in to start listening',
      name: 'signInToStartListening',
      desc: 'Subtitle on the home screen widget when the user is signed out.',
      args: [],
    );
  }

  /// `Sign in to your music server`
  String get signInToYourMusicServer {
    return Intl.message(
      'Sign in to your music server',
      name: 'signInToYourMusicServer',
      desc: 'Title of the TV sign-in screen.',
      args: [],
    );
  }

  /// `Sign out`
  String get signOut {
    return Intl.message(
      'Sign out',
      name: 'signOut',
      desc:
          'Navigation item / button that signs out of the music server (TV). Keep short.',
      args: [],
    );
  }

  /// `You will be signed out of this server.`
  String get signedOutOfThisServer {
    return Intl.message(
      'You will be signed out of this server.',
      name: 'signedOutOfThisServer',
      desc:
          'Body of the remove-account confirmation dialog; may be followed by a sentence about deleted downloads.',
      args: [],
    );
  }

  /// `Similar artists`
  String get similarArtists {
    return Intl.message(
      'Similar artists',
      name: 'similarArtists',
      desc: 'Heading of the row of similar artists on an artist page.',
      args: [],
    );
  }

  /// `Singles`
  String get singles {
    return Intl.message(
      'Singles',
      name: 'singles',
      desc: 'Section heading on the artist page for singles. Keep short.',
      args: [],
    );
  }

  /// `Skin`
  String get skin {
    return Intl.message(
      'Skin',
      name: 'skin',
      desc: 'Label of the setting that picks the app skin.',
      args: [],
    );
  }

  /// `Skip`
  String get skip {
    return Intl.message(
      'Skip',
      name: 'skip',
      desc: 'Button: do not import this album. Keep short.',
      args: [],
    );
  }

  /// `Skipped`
  String get skipped {
    return Intl.message(
      'Skipped',
      name: 'skipped',
      desc: 'Status of an imported album the user chose to skip.',
      args: [],
    );
  }

  /// `Sleep timer`
  String get sleepTimer {
    return Intl.message(
      'Sleep timer',
      name: 'sleepTimer',
      desc:
          'Tooltip on the sleep timer button in the player (stop playback after a time). Keep short.',
      args: [],
    );
  }

  /// `at`
  String get sleepTimerAt {
    return Intl.message(
      'at',
      name: 'sleepTimerAt',
      desc:
          'Word in the sleep timer form before a clock time ("stop at 23:30"). Lowercase, part of a sentence built from controls. Keep short.',
      args: [],
    );
  }

  /// `Sleep timer on`
  String get sleepTimerOn {
    return Intl.message(
      'Sleep timer on',
      name: 'sleepTimerOn',
      desc: 'Accessibility label of the sleep timer button while a timer runs.',
      args: [],
    );
  }

  /// `Stop in`
  String get sleepTimerStopIn {
    return Intl.message(
      'Stop in',
      name: 'sleepTimerStopIn',
      desc:
          'Title of the sleep timer form ("stop in N minutes / N tracks / at time"). Keep short.',
      args: [],
    );
  }

  /// `tracks`
  String get sleepTimerTracks {
    return Intl.message(
      'tracks',
      name: 'sleepTimerTracks',
      desc:
          'Word after a number field in the sleep timer form: stop after N tracks (songs). Lowercase. Keep short.',
      args: [],
    );
  }

  /// `Slow`
  String get slow {
    return Intl.message(
      'Slow',
      name: 'slow',
      desc: 'Animation speed option (Slow / Medium / Fast). Keep short.',
      args: [],
    );
  }

  /// `Smaller lyrics`
  String get smallerLyrics {
    return Intl.message(
      'Smaller lyrics',
      name: 'smallerLyrics',
      desc: 'Accessibility label of the lyrics text size toggle.',
      args: [],
    );
  }

  /// `Group`
  String get smartAddGroup {
    return Intl.message(
      'Group',
      name: 'smartAddGroup',
      desc:
          'Button with a plus icon in the smart playlist editor that adds a group of rules (keep short).',
      args: [],
    );
  }

  /// `Rule`
  String get smartAddRule {
    return Intl.message(
      'Rule',
      name: 'smartAddRule',
      desc:
          'Button with a plus icon in the smart playlist editor that adds a rule (keep short).',
      args: [],
    );
  }

  /// `Add a rule to see which songs match.`
  String get smartAddRuleToPreview {
    return Intl.message(
      'Add a rule to see which songs match.',
      name: 'smartAddRuleToPreview',
      desc:
          'Preview area of the smart playlist editor when there are no rules.',
      args: [],
    );
  }

  /// `{count, plural, one{At least 1 song matches} other{At least {count} songs match}}`
  String smartAtLeastMatch(int count) {
    return Intl.plural(
      count,
      one: 'At least 1 song matches',
      other: 'At least $count songs match',
      name: 'smartAtLeastMatch',
      desc:
          'Preview summary in the smart playlist editor when only part of the library was checked. {count} is the number of matching songs found so far.',
      args: [count],
    );
  }

  /// `{count, plural, one{At least 1 song matches, {kept} kept} other{At least {count} songs match, {kept} kept}}`
  String smartAtLeastMatchKept(int count, int kept) {
    return Intl.plural(
      count,
      one: 'At least 1 song matches, $kept kept',
      other: 'At least $count songs match, $kept kept',
      name: 'smartAtLeastMatchKept',
      desc:
          'Preview summary in the smart playlist editor when only part of the library was checked and a limit drops some songs. {count} is the number of matching songs, {kept} how many remain after the limits.',
      args: [count, kept],
    );
  }

  /// `At most`
  String get smartAtMost {
    return Intl.message(
      'At most',
      name: 'smartAtMost',
      desc:
          'Checkbox label in the smart playlist editor. Reads together with a number field and the text \'songs per artist\': \'At most [3] songs per artist\'.',
      args: [],
    );
  }

  /// `and`
  String get smartBetweenAnd {
    return Intl.message(
      'and',
      name: 'smartBetweenAnd',
      desc:
          'Word between two number fields in a smart playlist \'between\' rule: \'Year is between [1990] and [1999]\'.',
      args: [],
    );
  }

  /// `Finish the highlighted rules to see a preview.`
  String get smartFinishRulesToPreview {
    return Intl.message(
      'Finish the highlighted rules to see a preview.',
      name: 'smartFinishRulesToPreview',
      desc:
          'Preview area of the smart playlist editor when some rules are incomplete.',
      args: [],
    );
  }

  /// `Limit`
  String get smartLimit {
    return Intl.message(
      'Limit',
      name: 'smartLimit',
      desc:
          'Section label in the smart playlist editor: cap on songs or minutes.',
      args: [],
    );
  }

  /// `{count, plural, one{1 song matches} other{{count} songs match}}`
  String smartMatch(int count) {
    return Intl.plural(
      count,
      one: '1 song matches',
      other: '$count songs match',
      name: 'smartMatch',
      desc:
          'Preview summary in the smart playlist editor. {count} is the number of matching songs.',
      args: [count],
    );
  }

  /// `all`
  String get smartMatchAll {
    return Intl.message(
      'all',
      name: 'smartMatchAll',
      desc:
          'Choice in the rule-match line of the smart playlist editor: \'Match [all] of these rules\'.',
      args: [],
    );
  }

  /// `any`
  String get smartMatchAny {
    return Intl.message(
      'any',
      name: 'smartMatchAny',
      desc:
          'Choice in the rule-match line of the smart playlist editor: \'Match [any] of these rules\'.',
      args: [],
    );
  }

  /// `{count, plural, one{1 song matches, {kept} kept} other{{count} songs match, {kept} kept}}`
  String smartMatchKept(int count, int kept) {
    return Intl.plural(
      count,
      one: '1 song matches, $kept kept',
      other: '$count songs match, $kept kept',
      name: 'smartMatchKept',
      desc:
          'Preview summary in the smart playlist editor when a limit drops some songs. {count} is the number of matching songs, {kept} how many remain after the limits.',
      args: [count, kept],
    );
  }

  /// `Match`
  String get smartMatchPrefix {
    return Intl.message(
      'Match',
      name: 'smartMatchPrefix',
      desc:
          'Start of the rule-match line in the smart playlist editor: \'Match [all/any] of these rules\'.',
      args: [],
    );
  }

  /// `min`
  String get smartMinutesUnit {
    return Intl.message(
      'min',
      name: 'smartMinutesUnit',
      desc:
          'Unit after a number field in a smart playlist duration rule; short for minutes.',
      args: [],
    );
  }

  /// `of`
  String get smartOfGroup {
    return Intl.message(
      'of',
      name: 'smartOfGroup',
      desc:
          'End of the match line of a rule group in the smart playlist editor: \'Match [all/any] of\' followed by the group\'s rules.',
      args: [],
    );
  }

  /// `of these rules`
  String get smartOfTheseRules {
    return Intl.message(
      'of these rules',
      name: 'smartOfTheseRules',
      desc:
          'End of the rule-match line in the smart playlist editor: \'Match [all/any] of these rules\'.',
      args: [],
    );
  }

  /// `Order`
  String get smartOrder {
    return Intl.message(
      'Order',
      name: 'smartOrder',
      desc:
          'Section label in the smart playlist editor: sort order of the songs.',
      args: [],
    );
  }

  /// `Smart playlist`
  String get smartPlaylist {
    return Intl.message(
      'Smart playlist',
      name: 'smartPlaylist',
      desc: 'Label of a playlist that is built from rules.',
      args: [],
    );
  }

  /// `A playlist in these rules already uses this one.`
  String get smartPlaylistCycle {
    return Intl.message(
      'A playlist in these rules already uses this one.',
      name: 'smartPlaylistCycle',
      desc:
          'Error in the smart playlist editor: a playlist referenced by the rules itself refers back to this smart playlist.',
      args: [],
    );
  }

  /// `Updates: {mode}`
  String smartPlaylistUpdates(String mode) {
    return Intl.message(
      'Updates: $mode',
      name: 'smartPlaylistUpdates',
      desc:
          'Dropdown button on a smart playlist page showing how often it refreshes. {mode} is the refresh option in lower case, e.g. \'daily\' or \'on opening\'.',
      args: [mode],
    );
  }

  /// `Smart playlists`
  String get smartPlaylists {
    return Intl.message(
      'Smart playlists',
      name: 'smartPlaylists',
      desc:
          'Row title on the Playlists browse tab for smart playlists (filled automatically by rules). Keep short.',
      args: [],
    );
  }

  /// `Forgotten favourites`
  String get smartPresetForgottenFavourites {
    return Intl.message(
      'Forgotten favourites',
      name: 'smartPresetForgottenFavourites',
      desc:
          'Name of a smart playlist preset (liked songs not played for a long time); also used as the default playlist name when the preset is picked.',
      args: [],
    );
  }

  /// `Most played this month`
  String get smartPresetMostPlayedThisMonth {
    return Intl.message(
      'Most played this month',
      name: 'smartPresetMostPlayedThisMonth',
      desc:
          'Name of a smart playlist preset (songs played most in the last month); also used as the default playlist name when the preset is picked.',
      args: [],
    );
  }

  /// `Never played`
  String get smartPresetNeverPlayed {
    return Intl.message(
      'Never played',
      name: 'smartPresetNeverPlayed',
      desc:
          'Name of a smart playlist preset (songs never played); also used as the default playlist name when the preset is picked.',
      args: [],
    );
  }

  /// `Top rated`
  String get smartPresetTopRated {
    return Intl.message(
      'Top rated',
      name: 'smartPresetTopRated',
      desc:
          'Name of a smart playlist preset (songs with the highest star rating); also used as the default playlist name when the preset is picked.',
      args: [],
    );
  }

  /// `Couldn't check the library. Try again later.`
  String get smartPreviewFailed {
    return Intl.message(
      'Couldn\'t check the library. Try again later.',
      name: 'smartPreviewFailed',
      desc:
          'Preview area of the smart playlist editor when the preview query failed.',
      args: [],
    );
  }

  /// `These rules cover a large part of the library, so only part of it was checked. Add a genre, artist or date rule to narrow it.`
  String get smartPreviewTruncatedNote {
    return Intl.message(
      'These rules cover a large part of the library, so only part of it was checked. Add a genre, artist or date rule to narrow it.',
      name: 'smartPreviewTruncatedNote',
      desc:
          'Note in the smart playlist editor preview when the rules matched too much of the library.',
      args: [],
    );
  }

  /// `Refresh`
  String get smartRefreshSection {
    return Intl.message(
      'Refresh',
      name: 'smartRefreshSection',
      desc:
          'Section label in the smart playlist editor: how often the playlist is rebuilt.',
      args: [],
    );
  }

  /// `Some rules are incomplete.`
  String get smartRulesIncomplete {
    return Intl.message(
      'Some rules are incomplete.',
      name: 'smartRulesIncomplete',
      desc:
          'Error in the smart playlist editor when saving with unfinished rules.',
      args: [],
    );
  }

  /// `These rules cover a large part of the library, so only part of it was checked. Narrow them in Edit rules.`
  String get smartRulesTruncatedNote {
    return Intl.message(
      'These rules cover a large part of the library, so only part of it was checked. Narrow them in Edit rules.',
      name: 'smartRulesTruncatedNote',
      desc:
          'Note on a smart playlist page when the rules matched too much of the library. \'Edit rules\' is the name of a button; translate it the same way.',
      args: [],
    );
  }

  /// `songs per artist`
  String get smartSongsPerArtist {
    return Intl.message(
      'songs per artist',
      name: 'smartSongsPerArtist',
      desc:
          'Text after the number field in the smart playlist editor: \'At most [3] songs per artist\'.',
      args: [],
    );
  }

  /// `Start from`
  String get smartStartFrom {
    return Intl.message(
      'Start from',
      name: 'smartStartFrom',
      desc:
          'Section label in the smart playlist editor above preset chips to start a new playlist from.',
      args: [],
    );
  }

  /// `times in the last`
  String get smartTimesInTheLast {
    return Intl.message(
      'times in the last',
      name: 'smartTimesInTheLast',
      desc:
          'Text between two fields in a smart playlist play-count rule: \'Plays is more than [5] times in the last [3] [months]\'.',
      args: [],
    );
  }

  /// `Someone else`
  String get someoneElse {
    return Intl.message(
      'Someone else',
      name: 'someoneElse',
      desc:
          'Option in the add-profile dialog to sign in as a user not shown in the list (keep short).',
      args: [],
    );
  }

  /// `Something answers here, but it is not a JellyBox Companion.`
  String get somethingAnswersNotCompanion {
    return Intl.message(
      'Something answers here, but it is not a JellyBox Companion.',
      name: 'somethingAnswersNotCompanion',
      desc:
          'Error when a different service answers at the entered companion address. "JellyBox Companion" is the name of a separate desktop helper app; keep it untranslated.',
      args: [],
    );
  }

  /// `Uff! Something went wrong...`
  String get somethingWentWrong {
    return Intl.message(
      'Uff! Something went wrong...',
      name: 'somethingWentWrong',
      desc:
          'Generic error snackbar (e.g. when removing a song from a playlist fails). "Uff!" is a casual exclamation; adapt it naturally.',
      args: [],
    );
  }

  /// `Song`
  String get song {
    return Intl.message(
      'Song',
      name: 'song',
      desc:
          'Subtitle "Song" marking a song result in Android Auto when the artist is unknown. Noun. Keep short.',
      args: [],
    );
  }

  /// `Song • {artist}`
  String songWithArtist(String artist) {
    return Intl.message(
      'Song • $artist',
      name: 'songWithArtist',
      desc:
          'Subtitle of a song result in Android Auto. {artist} is the artist name; the bullet • separates the two.',
      args: [artist],
    );
  }

  /// `Songs`
  String get songs {
    return Intl.message(
      'Songs',
      name: 'songs',
      desc:
          '"Songs": browse tab, CarPlay/Android Auto tab and search section title. Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{{count} song} other{{count} songs}}`
  String songsCount(int count) {
    return Intl.plural(
      count,
      one: '$count song',
      other: '$count songs',
      name: 'songsCount',
      desc:
          'Song count on playlist and mix pages. {count} is the number of songs.',
      args: [count],
    );
  }

  /// `Sort`
  String get sort {
    return Intl.message(
      'Sort',
      name: 'sort',
      desc: 'Tooltip on the sort button. Verb/noun. Keep short.',
      args: [],
    );
  }

  /// `A to Z`
  String get sortAToZ {
    return Intl.message(
      'A to Z',
      name: 'sortAToZ',
      desc:
          'Sort direction label: names ascending. Shown lowercase in the Tiles skin.',
      args: [],
    );
  }

  /// `Sort by`
  String get sortBy {
    return Intl.message(
      'Sort by',
      name: 'sortBy',
      desc: 'Title of the sort menu (CarPlay, TV browse page). Keep short.',
      args: [],
    );
  }

  /// `First to last`
  String get sortFirstToLast {
    return Intl.message(
      'First to last',
      name: 'sortFirstToLast',
      desc: 'Sort direction label: playlist order as stored.',
      args: [],
    );
  }

  /// `Last to first`
  String get sortLastToFirst {
    return Intl.message(
      'Last to first',
      name: 'sortLastToFirst',
      desc: 'Sort direction label: playlist order reversed.',
      args: [],
    );
  }

  /// `Z to A`
  String get sortZToA {
    return Intl.message(
      'Z to A',
      name: 'sortZToA',
      desc: 'Sort direction label: names descending.',
      args: [],
    );
  }

  /// `By {field} · {direction}`
  String sortedByField(String field, String direction) {
    return Intl.message(
      'By $field · $direction',
      name: 'sortedByField',
      desc:
          'Status line on a browse list. {field} is the sort field name, {direction} a direction label such as "A to Z".',
      args: [field, direction],
    );
  }

  /// `Sounds like`
  String get soundsLike {
    return Intl.message(
      'Sounds like',
      name: 'soundsLike',
      desc:
          'Search category label for songs that sound similar to the query (AudioMuse-AI sonic search). Keep short.',
      args: [],
    );
  }

  /// `{count, plural, one{1 star} other{{count} stars}}`
  String starsCount(int count) {
    return Intl.plural(
      count,
      one: '1 star',
      other: '$count stars',
      name: 'starsCount',
      desc: 'A star rating. {count} is the number of stars.',
      args: [count],
    );
  }

  /// `Start album mix`
  String get startAlbumMix {
    return Intl.message(
      'Start album mix',
      name: 'startAlbumMix',
      desc:
          'Context menu action on an album: start a mix (generated playlist) of songs similar to this album. Keep short.',
      args: [],
    );
  }

  /// `Start artist mix`
  String get startArtistMix {
    return Intl.message(
      'Start artist mix',
      name: 'startArtistMix',
      desc:
          'Context menu action on an artist: start a mix of songs similar to this artist. Keep short.',
      args: [],
    );
  }

  /// `Start genre mix`
  String get startGenreMix {
    return Intl.message(
      'Start genre mix',
      name: 'startGenreMix',
      desc:
          'Context menu action on a genre: start a mix of songs from this genre. Keep short.',
      args: [],
    );
  }

  /// `Start genre radio`
  String get startGenreRadio {
    return Intl.message(
      'Start genre radio',
      name: 'startGenreRadio',
      desc:
          'Context menu action on a genre (servers with sound search): start an endless genre-based radio. Keep short.',
      args: [],
    );
  }

  /// `Start song mix`
  String get startSongMix {
    return Intl.message(
      'Start song mix',
      name: 'startSongMix',
      desc:
          'Context menu action on a song: start a mix of songs similar to this one. Keep short.',
      args: [],
    );
  }

  /// `Starting…`
  String get starting {
    return Intl.message(
      'Starting…',
      name: 'starting',
      desc: 'Button label while playback is starting.',
      args: [],
    );
  }

  /// `Stop download`
  String get stopDownload {
    return Intl.message(
      'Stop download',
      name: 'stopDownload',
      desc:
          'Tooltip on the download button while a download is in progress: cancel it. Keep short.',
      args: [],
    );
  }

  /// `Stop playing`
  String get stopPlaying {
    return Intl.message(
      'Stop playing',
      name: 'stopPlaying',
      desc:
          'Title of the sleep timer choices; followed by options such as "in 15 minutes".',
      args: [],
    );
  }

  /// `Stop preview`
  String get stopPreview {
    return Intl.message(
      'Stop preview',
      name: 'stopPreview',
      desc:
          'Context menu item that stops the audio preview of a catalogue track.',
      args: [],
    );
  }

  /// `Stop timer`
  String get stopTimer {
    return Intl.message(
      'Stop timer',
      name: 'stopTimer',
      desc:
          'Button in the sleep timer form that cancels a running timer. Keep short.',
      args: [],
    );
  }

  /// `Storage`
  String get storage {
    return Intl.message(
      'Storage',
      name: 'storage',
      desc: 'Heading above the storage figures on the downloads page.',
      args: [],
    );
  }

  /// `{free} free of {total}.`
  String storageFreeOfTotal(String free, String total) {
    return Intl.message(
      '$free free of $total.',
      name: 'storageFreeOfTotal',
      desc:
          'Unused. Storage space line. {free} and {total} are formatted sizes, e.g. "12 GB" free of "64 GB".',
      args: [free, total],
    );
  }

  /// `Streaming quality`
  String get streamingQuality {
    return Intl.message(
      'Streaming quality',
      name: 'streamingQuality',
      desc:
          'Dropdown label in Settings > Connection: maximum bitrate when streaming (devices without mobile data). Keep short.',
      args: [],
    );
  }

  /// `Songs above the limit are converted by your server. Changes apply from the next song.`
  String get streamingQualityLimitNote {
    return Intl.message(
      'Songs above the limit are converted by your server. Changes apply from the next song.',
      name: 'streamingQualityLimitNote',
      desc:
          'Help note under the streaming quality settings: songs above the limit are converted (transcoded) by the server.',
      args: [],
    );
  }

  /// `Streaming quality on cellular`
  String get streamingQualityOnCellular {
    return Intl.message(
      'Streaming quality on cellular',
      name: 'streamingQualityOnCellular',
      desc:
          'Dropdown label in Settings > Connection: maximum streaming bitrate on mobile data. Keep short.',
      args: [],
    );
  }

  /// `Streaming quality on Wi-Fi`
  String get streamingQualityOnWifi {
    return Intl.message(
      'Streaming quality on Wi-Fi',
      name: 'streamingQualityOnWifi',
      desc:
          'Dropdown label in Settings > Connection: maximum streaming bitrate on Wi-Fi. Keep short.',
      args: [],
    );
  }

  /// `Studio Mode`
  String get studioMode {
    return Intl.message(
      'Studio Mode',
      name: 'studioMode',
      desc:
          '"Studio Mode": name of the full-screen player view; group header in Settings > Player and tooltip on the button that opens it. Product feature name; translate or keep consistently. Keep short.',
      args: [],
    );
  }

  /// `Make player full screen when Studio Mode enabled`
  String get studioModeFullscreenSetting {
    return Intl.message(
      'Make player full screen when Studio Mode enabled',
      name: 'studioModeFullscreenSetting',
      desc:
          'Checkbox label in the Studio Mode settings (desktop): make the window full screen when Studio Mode opens.',
      args: [],
    );
  }

  /// `Applies while Studio Mode is open.`
  String get studioModeKeepScreenOnNote {
    return Intl.message(
      'Applies while Studio Mode is open.',
      name: 'studioModeKeepScreenOnNote',
      desc:
          'Help note under Keep the screen on: it only applies while Studio Mode is open.',
      args: [],
    );
  }

  /// `Studio mode`
  String get studioModeTooltip {
    return Intl.message(
      'Studio mode',
      name: 'studioModeTooltip',
      desc:
          'Tooltip on the player bar button that opens Studio Mode (full-screen player). Keep short.',
      args: [],
    );
  }

  /// `Successfully added to playlist`
  String get successfullyAddedToPlaylist {
    return Intl.message(
      'Successfully added to playlist',
      name: 'successfullyAddedToPlaylist',
      desc: 'Snackbar after a song was added to a playlist.',
      args: [],
    );
  }

  /// `Successfully deleted album`
  String get successfullyDeletedAlbum {
    return Intl.message(
      'Successfully deleted album',
      name: 'successfullyDeletedAlbum',
      desc: 'Snackbar after a downloaded album was removed from the device.',
      args: [],
    );
  }

  /// `Successfully deleted playlist`
  String get successfullyDeletedPlaylist {
    return Intl.message(
      'Successfully deleted playlist',
      name: 'successfullyDeletedPlaylist',
      desc: 'Snackbar after a downloaded playlist was removed from the device.',
      args: [],
    );
  }

  /// `Support`
  String get support {
    return Intl.message(
      'Support',
      name: 'support',
      desc:
          '"Support": navigation entry and Settings section with help, contact and donation options. Noun. Keep short.',
      args: [],
    );
  }

  /// `JellyBox support`
  String get supportEmailSubject {
    return Intl.message(
      'JellyBox support',
      name: 'supportEmailSubject',
      desc:
          'Subject line of the support email the app prepares. JellyBox is the app name.',
      args: [],
    );
  }

  /// `Questions, problems or ideas? Get in touch. Please try to report as much details as possible - that will help me to identify issue and help you with resolving it.`
  String get supportIntro {
    return Intl.message(
      'Questions, problems or ideas? Get in touch. Please try to report as much details as possible - that will help me to identify issue and help you with resolving it.',
      name: 'supportIntro',
      desc:
          'Intro text at the top of the Support page; the developer speaks in first person.',
      args: [],
    );
  }

  /// `Email, app log, Discord, GitHub`
  String get supportSettingsSummary {
    return Intl.message(
      'Email, app log, Discord, GitHub',
      name: 'supportSettingsSummary',
      desc:
          'Short summary line under the Support entry in the Settings list. Discord and GitHub are product names.',
      args: [],
    );
  }

  /// `Swipe or tap "all" to see the other results.`
  String get swipeOrTapAllForOtherResults {
    return Intl.message(
      'Swipe or tap "all" to see the other results.',
      name: 'swipeOrTapAllForOtherResults',
      desc: 'Hint on a phone when the chosen search filter has no results.',
      args: [],
    );
  }

  /// `On`
  String get switchOn {
    return Intl.message(
      'On',
      name: 'switchOn',
      desc:
          'State text next to a switch that is turned on. Counterpart of "off". Keep very short.',
      args: [],
    );
  }

  /// `Switch profile`
  String get switchProfile {
    return Intl.message(
      'Switch profile',
      name: 'switchProfile',
      desc:
          'Button/menu item that opens the profile picker to change user (TV). Keep short.',
      args: [],
    );
  }

  /// `Switch server`
  String get switchServer {
    return Intl.message(
      'Switch server',
      name: 'switchServer',
      desc:
          'Button in the offline banner that opens the server switcher. Keep short.',
      args: [],
    );
  }

  /// `Switch user`
  String get switchUser {
    return Intl.message(
      'Switch user',
      name: 'switchUser',
      desc:
          'Desktop sidebar button (and its tooltip when the sidebar is collapsed) that opens the profile picker to switch to another account.',
      args: [],
    );
  }

  /// `Sync`
  String get sync {
    return Intl.message(
      'Sync',
      name: 'sync',
      desc:
          'Group header in Settings > Connection above content refresh options. Noun (synchronisation). Keep short.',
      args: [],
    );
  }

  /// `Sync everything again`
  String get syncEverythingAgain {
    return Intl.message(
      'Sync everything again',
      name: 'syncEverythingAgain',
      desc: 'Button that forces a full resync with Jellybox Link.',
      args: [],
    );
  }

  /// `Sync now`
  String get syncNow {
    return Intl.message(
      'Sync now',
      name: 'syncNow',
      desc: 'Link that checks downloaded playlists for changes now.',
      args: [],
    );
  }

  /// `Synced`
  String get synced {
    return Intl.message(
      'Synced',
      name: 'synced',
      desc: 'Marker on the lyrics view when the lyrics follow the music.',
      args: [],
    );
  }

  /// `Syncing everything again. This can take a minute.`
  String get syncingEverythingAgain {
    return Intl.message(
      'Syncing everything again. This can take a minute.',
      name: 'syncingEverythingAgain',
      desc: 'Snackbar after the user asks Jellybox Link to resync all data.',
      args: [],
    );
  }

  /// `System`
  String get system {
    return Intl.message(
      'System',
      name: 'system',
      desc: 'Language option: use the device\'s system language. Keep short.',
      args: [],
    );
  }

  /// `Tap the code to copy it`
  String get tapCodeToCopy {
    return Intl.message(
      'Tap the code to copy it',
      name: 'tapCodeToCopy',
      desc:
          'Hint under the Quick Connect code: tap it to copy to the clipboard.',
      args: [],
    );
  }

  /// `Tap to connect`
  String get tapToConnect {
    return Intl.message(
      'Tap to connect',
      name: 'tapToConnect',
      desc:
          'Subtitle of the "Continuity not available" entry in the Play on picker: tap to connect to Jellybox Link. Keep short.',
      args: [],
    );
  }

  /// `Jellybox counts app launches and sends crash reports to help fix bugs. Nothing about your library or listening is collected.`
  String get telemetryNote {
    return Intl.message(
      'Jellybox counts app launches and sends crash reports to help fix bugs. Nothing about your library or listening is collected.',
      name: 'telemetryNote',
      desc:
          'Help note in Settings > About explaining what anonymous analytics and crash reports collect.',
      args: [],
    );
  }

  /// `Opt out of analytics and crash reports`
  String get telemetryOptOutSetting {
    return Intl.message(
      'Opt out of analytics and crash reports',
      name: 'telemetryOptOutSetting',
      desc:
          'Checkbox label in Settings > About: turn off anonymous analytics and crash reports.',
      args: [],
    );
  }

  /// `TheAudioDB album`
  String get theAudioDbAlbum {
    return Intl.message(
      'TheAudioDB album',
      name: 'theAudioDbAlbum',
      desc:
          'Label of an external link to the album on TheAudioDB (a music database website; keep the name). Keep short.',
      args: [],
    );
  }

  /// `TheAudioDB artist`
  String get theAudioDbArtist {
    return Intl.message(
      'TheAudioDB artist',
      name: 'theAudioDbArtist',
      desc:
          'Label of an external link to the artist on TheAudioDB. Keep short.',
      args: [],
    );
  }

  /// `30 second preview`
  String get thirtySecondPreview {
    return Intl.message(
      '30 second preview',
      name: 'thirtySecondPreview',
      desc: 'Status under a catalogue track that has a preview.',
      args: [],
    );
  }

  /// `This action needs a connection`
  String get thisActionNeedsAConnection {
    return Intl.message(
      'This action needs a connection',
      name: 'thisActionNeedsAConnection',
      desc:
          'Snackbar when the user tries something that needs the server while offline.',
      args: [],
    );
  }

  /// `this artist`
  String get thisArtist {
    return Intl.message(
      'this artist',
      name: 'thisArtist',
      desc:
          'Used inside the Lidarr monitoring notice when the artist name is unknown.',
      args: [],
    );
  }

  /// `This device`
  String get thisDevice {
    return Intl.message(
      'This device',
      name: 'thisDevice',
      desc:
          'Name of the local playback output in the output device picker (play on this phone/computer rather than casting). Keep short.',
      args: [],
    );
  }

  /// `This TV`
  String get thisTv {
    return Intl.message(
      'This TV',
      name: 'thisTv',
      desc: 'Device row in the TV "Play on" dialog meaning the TV itself.',
      args: [],
    );
  }

  /// `Time`
  String get time {
    return Intl.message(
      'Time',
      name: 'time',
      desc:
          'Tab in the sleep timer dialog: stop playback at a chosen clock time. Keep short.',
      args: [],
    );
  }

  /// `Title`
  String get title {
    return Intl.message(
      'Title',
      name: 'title',
      desc: 'Sort option: sort songs by title (song name). Noun. Keep short.',
      args: [],
    );
  }

  /// `Top result`
  String get topResult {
    return Intl.message(
      'Top result',
      name: 'topResult',
      desc: 'Heading above the best search match.',
      args: [],
    );
  }

  /// `Top tracks`
  String get topTracks {
    return Intl.message(
      'Top tracks',
      name: 'topTracks',
      desc: 'Heading above an artist\'s most popular songs.',
      args: [],
    );
  }

  /// `Track artists`
  String get trackArtists {
    return Intl.message(
      'Track artists',
      name: 'trackArtists',
      desc:
          'Option of artistOnAlbums: show the artists of the album\'s individual tracks instead of the album artist. Keep short.',
      args: [],
    );
  }

  /// `Track info`
  String get trackInfo {
    return Intl.message(
      'Track info',
      name: 'trackInfo',
      desc: 'Menu entry that shows details of the current song.',
      args: [],
    );
  }

  /// `{count, plural, one{1 track} other{{count} tracks}}`
  String tracksCount(int count) {
    return Intl.plural(
      count,
      one: '1 track',
      other: '$count tracks',
      name: 'tracksCount',
      desc:
          'Number of tracks in an imported album, shown in a details line. {count} is the track count.',
      args: [count],
    );
  }

  /// `Trust`
  String get trust {
    return Intl.message(
      'Trust',
      name: 'trust',
      desc:
          'Button in the untrusted certificate dialog that accepts the server\'s certificate. Verb. Keep short.',
      args: [],
    );
  }

  /// `JellyBox will trust {host} from now on, even if its certificate changes. Only continue if this is your server.`
  String trustFromNowOn(String host) {
    return Intl.message(
      'JellyBox will trust $host from now on, even if its certificate changes. Only continue if this is your server.',
      name: 'trustFromNowOn',
      desc:
          'Warning in the certificate dialog. {host} is the server\'s host name. JellyBox is the app name.',
      args: [host],
    );
  }

  /// `Try again`
  String get tryAgain {
    return Intl.message(
      'Try again',
      name: 'tryAgain',
      desc:
          '"Try again" button after a failure (TV link dialog, Companion album import). Keep short.',
      args: [],
    );
  }

  /// `Try fewer letters, or check the spelling.`
  String get tryFewerLetters {
    return Intl.message(
      'Try fewer letters, or check the spelling.',
      name: 'tryFewerLetters',
      desc: 'Body shown when a search has no results.',
      args: [],
    );
  }

  /// `Tunnel`
  String get tunnel {
    return Intl.message(
      'Tunnel',
      name: 'tunnel',
      desc:
          'Connection type label in the Jellybox Link settings: connected through the remote access tunnel (relay). Keep short.',
      args: [],
    );
  }

  /// `Remote access is set up and the tunnel is ready.`
  String get tunnelReady {
    return Intl.message(
      'Remote access is set up and the tunnel is ready.',
      name: 'tunnelReady',
      desc:
          'Status in the Jellybox Link settings: remote access is set up and working.',
      args: [],
    );
  }

  /// `Turn off`
  String get turnOff {
    return Intl.message(
      'Turn off',
      name: 'turnOff',
      desc:
          'Action on the manual offline banner that switches offline mode off. Keep short.',
      args: [],
    );
  }

  /// `TV`
  String get tv {
    return Intl.message(
      'TV',
      name: 'tv',
      desc:
          'Group header in Settings > Interface above TV mode options. Keep short.',
      args: [],
    );
  }

  /// `Other devices see this name in the continuity device picker. Leave it empty to use "{defaultName}".`
  String tvDeviceNameNote(String defaultName) {
    return Intl.message(
      'Other devices see this name in the continuity device picker. Leave it empty to use "$defaultName".',
      name: 'tvDeviceNameNote',
      desc:
          'Explanation in the TV "Device name" dialog. {defaultName} is the automatic device name used when the field is empty.',
      args: [defaultName],
    );
  }

  /// `Like albums and playlists to see them here`
  String get tvFavouritesEmpty {
    return Intl.message(
      'Like albums and playlists to see them here',
      name: 'tvFavouritesEmpty',
      desc: 'Empty-state text of the Favourites shelf on the TV home page.',
      args: [],
    );
  }

  /// `Hold OK on a profile to remove it from this TV.`
  String get tvHoldToRemoveProfile {
    return Intl.message(
      'Hold OK on a profile to remove it from this TV.',
      name: 'tvHoldToRemoveProfile',
      desc:
          'Hint under the TV profile picker: long-pressing the remote OK button on a profile removes it.',
      args: [],
    );
  }

  /// `On your phone or computer, open Settings → Connection, click "Link a TV" and type this code.`
  String get tvLinkInstructions {
    return Intl.message(
      'On your phone or computer, open Settings → Connection, click "Link a TV" and type this code.',
      name: 'tvLinkInstructions',
      desc:
          'Instructions in the TV Jellybox Link dialog. "Settings", "Connection" and "Link a TV" must match the names of those screens/buttons in the app.',
      args: [],
    );
  }

  /// `Enter your account details with the remote.`
  String get tvLoginAccountHint {
    return Intl.message(
      'Enter your account details with the remote.',
      name: 'tvLoginAccountHint',
      desc: 'Hint on the TV sign-in screen when entering login and password.',
      args: [],
    );
  }

  /// `Enter your server address with the remote, or pick a server found on your network.`
  String get tvLoginServerHint {
    return Intl.message(
      'Enter your server address with the remote, or pick a server found on your network.',
      name: 'tvLoginServerHint',
      desc: 'Hint on the TV sign-in screen while choosing a server.',
      args: [],
    );
  }

  /// `TV mode`
  String get tvMode {
    return Intl.message(
      'TV mode',
      name: 'tvMode',
      desc:
          'Dropdown label in Settings > Interface: use the TV-optimised layout (Auto / Enabled / Disabled). Keep short.',
      args: [],
    );
  }

  /// `Auto turns it on in Plasma Bigscreen. Restart JellyBox to apply.`
  String get tvModeNote {
    return Intl.message(
      'Auto turns it on in Plasma Bigscreen. Restart JellyBox to apply.',
      name: 'tvModeNote',
      desc:
          'Help note under TV mode. Plasma Bigscreen is a product name (a Linux TV desktop); JellyBox is the app name.',
      args: [],
    );
  }

  /// `{name} is now connected to your account.`
  String tvNowConnected(String name) {
    return Intl.message(
      '$name is now connected to your account.',
      name: 'tvNowConnected',
      desc:
          'Shown after linking a TV with a code. {name} is the TV\'s device name.',
      args: [name],
    );
  }

  /// `Quick Connect lets you approve this TV from a phone or computer where you are already signed in, so you do not have to type a password with the remote.`
  String get tvQuickConnectHint {
    return Intl.message(
      'Quick Connect lets you approve this TV from a phone or computer where you are already signed in, so you do not have to type a password with the remote.',
      name: 'tvQuickConnectHint',
      desc:
          'Hint on the TV sign-in screen when the server supports Quick Connect. "Quick Connect" is a Jellyfin feature name.',
      args: [],
    );
  }

  /// `Type a code on your phone`
  String get typeCodeOnYourPhone {
    return Intl.message(
      'Type a code on your phone',
      name: 'typeCodeOnYourPhone',
      desc:
          'Detail text under the "Connect" Jellybox Link row in TV settings: connecting works by entering a code on a phone.',
      args: [],
    );
  }

  /// `Type to search your library.`
  String get typeToSearchLibrary {
    return Intl.message(
      'Type to search your library.',
      name: 'typeToSearchLibrary',
      desc: 'Shown on the empty search page.',
      args: [],
    );
  }

  /// `Unavailable track`
  String get unavailableTrack {
    return Intl.message(
      'Unavailable track',
      name: 'unavailableTrack',
      desc:
          'Placeholder title for a song in another device\'s queue that this server could not find.',
      args: [],
    );
  }

  /// `Unknown album`
  String get unknownAlbum {
    return Intl.message(
      'Unknown album',
      name: 'unknownAlbum',
      desc: 'Fallback title for an imported album without a title tag.',
      args: [],
    );
  }

  /// `Unlike`
  String get unlike {
    return Intl.message(
      'Unlike',
      name: 'unlike',
      desc: 'Accessibility label of the button that removes a like.',
      args: [],
    );
  }

  /// `Unmute`
  String get unmute {
    return Intl.message(
      'Unmute',
      name: 'unmute',
      desc:
          'Tooltip on the volume button when sound is muted. Verb. Keep short.',
      args: [],
    );
  }

  /// `Unpair`
  String get unpair {
    return Intl.message(
      'Unpair',
      name: 'unpair',
      desc:
          'Button that removes the pairing with the companion plugin. Keep short.',
      args: [],
    );
  }

  /// `Unpin`
  String get unpin {
    return Intl.message(
      'Unpin',
      name: 'unpin',
      desc: 'Action that removes a pinned item.',
      args: [],
    );
  }

  /// `Unpin from home`
  String get unpinFromHome {
    return Intl.message(
      'Unpin from home',
      name: 'unpinFromHome',
      desc:
          'Mobile context menu item that removes the item from the pins on the home page.',
      args: [],
    );
  }

  /// `Unpin from sidebar`
  String get unpinFromSidebar {
    return Intl.message(
      'Unpin from sidebar',
      name: 'unpinFromSidebar',
      desc:
          'Desktop context menu item that removes the item from the pinned items in the sidebar.',
      args: [],
    );
  }

  /// `Untrusted certificate`
  String get untrustedCertificate {
    return Intl.message(
      'Untrusted certificate',
      name: 'untrustedCertificate',
      desc:
          'Title of the dialog shown when the server\'s HTTPS certificate cannot be verified.',
      args: [],
    );
  }

  /// `{host} uses a certificate that cannot be verified automatically.`
  String unverifiableCertificate(String host) {
    return Intl.message(
      '$host uses a certificate that cannot be verified automatically.',
      name: 'unverifiableCertificate',
      desc:
          'Text in the certificate trust dialog. {host} is the server\'s host name.',
      args: [host],
    );
  }

  /// `Up next`
  String get upNext {
    return Intl.message(
      'Up next',
      name: 'upNext',
      desc: 'Title of the play queue shown in Android Auto.',
      args: [],
    );
  }

  /// `Up to`
  String get upTo {
    return Intl.message(
      'Up to',
      name: 'upTo',
      desc:
          'Prefix before a star rating limit in a smart playlist rule, as in "Up to 3 stars".',
      args: [],
    );
  }

  /// `JellyBox {version} is available`
  String updateAvailable(String version) {
    return Intl.message(
      'JellyBox $version is available',
      name: 'updateAvailable',
      desc:
          'Banner text when a new app version exists. {version} is the version number; JellyBox is the app name.',
      args: [version],
    );
  }

  /// `just now`
  String get updatedJustNow {
    return Intl.message(
      'just now',
      name: 'updatedJustNow',
      desc:
          'Smart playlist bar: when the songs were last recalculated, less than a minute ago.',
      args: [],
    );
  }

  /// `Updated {when}`
  String updatedWhen(String when) {
    return Intl.message(
      'Updated $when',
      name: 'updatedWhen',
      desc:
          'When a smart playlist was last refreshed. {when} is a relative time such as "2 hours ago".',
      args: [when],
    );
  }

  /// `yesterday`
  String get updatedYesterday {
    return Intl.message(
      'yesterday',
      name: 'updatedYesterday',
      desc:
          'Smart playlist bar: when the songs were last recalculated, one day ago.',
      args: [],
    );
  }

  /// `Upload failed.`
  String get uploadFailed {
    return Intl.message(
      'Upload failed.',
      name: 'uploadFailed',
      desc: 'Error shown when uploading files to the companion plugin failed.',
      args: [],
    );
  }

  /// `Uploading {sent} of {total}`
  String uploadingProgress(String sent, String total) {
    return Intl.message(
      'Uploading $sent of $total',
      name: 'uploadingProgress',
      desc:
          'Upload progress. {sent} and {total} are formatted sizes like \'12.5 MB\'.',
      args: [sent, total],
    );
  }

  /// `Use original`
  String get useOriginalCover {
    return Intl.message(
      'Use original',
      name: 'useOriginalCover',
      desc:
          'Button in the playlist cover editor that removes the custom cover and goes back to the original artwork.',
      args: [],
    );
  }

  /// `Use your own fanart.tv keys`
  String get useOwnFanartKeys {
    return Intl.message(
      'Use your own fanart.tv keys',
      name: 'useOwnFanartKeys',
      desc:
          'Button that opens the form to enter the user\'s own fanart.tv API keys.',
      args: [],
    );
  }

  /// `Use video covers when available`
  String get useVideoCoversSetting {
    return Intl.message(
      'Use video covers when available',
      name: 'useVideoCoversSetting',
      desc:
          'Checkbox label in the Studio Mode settings: use animated video covers as the background when available.',
      args: [],
    );
  }

  /// `{userName} on {serverName}`
  String userOnServer(String userName, String serverName) {
    return Intl.message(
      '$userName on $serverName',
      name: 'userOnServer',
      desc:
          'Account name in the remove-account dialog when several users share a server. {userName} is the user name, {serverName} the server display name.',
      args: [userName, serverName],
    );
  }

  /// `User token`
  String get userToken {
    return Intl.message(
      'User token',
      name: 'userToken',
      desc:
          'Field label in the ListenBrainz connect form for the user token (ListenBrainz access key). Keep short.',
      args: [],
    );
  }

  /// `Using Jellybox Link with your personal key`
  String get usingLinkWithPersonalKey {
    return Intl.message(
      'Using Jellybox Link with your personal key',
      name: 'usingLinkWithPersonalKey',
      desc:
          'Status in fanart.tv settings: requests go through the Jellybox Link service with the user\'s personal key.',
      args: [],
    );
  }

  /// `Using your own project key`
  String get usingOwnProjectKey {
    return Intl.message(
      'Using your own project key',
      name: 'usingOwnProjectKey',
      desc:
          'Status in fanart.tv settings: the app uses the user\'s own fanart.tv project key.',
      args: [],
    );
  }

  /// `Version {version} ({build})`
  String versionBuildLabel(String version, String build) {
    return Intl.message(
      'Version $version ($build)',
      name: 'versionBuildLabel',
      desc:
          'App version in Settings > About. {version} is the version number, {build} the build number.',
      args: [version, build],
    );
  }

  /// `Version {version}`
  String versionLabel(String version) {
    return Intl.message(
      'Version $version',
      name: 'versionLabel',
      desc: 'App version in Settings > About. {version} is the version number.',
      args: [version],
    );
  }

  /// `View on`
  String get viewOn {
    return Intl.message(
      'View on',
      name: 'viewOn',
      desc:
          'Context menu entry that opens a submenu of external websites (MusicBrainz, Discogs, ...) to view the item on. Followed by the site names. Keep short.',
      args: [],
    );
  }

  /// `View on MusicBrainz`
  String get viewOnMusicBrainz {
    return Intl.message(
      'View on MusicBrainz',
      name: 'viewOnMusicBrainz',
      desc:
          'Small link on the album page that opens the release on the MusicBrainz website.',
      args: [],
    );
  }

  /// `View on {source}`
  String viewOnSource(String source) {
    return Intl.message(
      'View on $source',
      name: 'viewOnSource',
      desc:
          'Link that opens the album on the catalog service\'s website. {source} is the catalog service name.',
      args: [source],
    );
  }

  /// `Volume`
  String get volume {
    return Intl.message(
      'Volume',
      name: 'volume',
      desc: 'Accessibility label of the volume slider.',
      args: [],
    );
  }

  /// `Volume normalization`
  String get volumeNormalization {
    return Intl.message(
      'Volume normalization',
      name: 'volumeNormalization',
      desc:
          'Dropdown label in Settings > Player for volume normalisation (levelling loudness between songs). Keep short.',
      args: [],
    );
  }

  /// `Turns loud songs down so everything plays at a similar volume. Uses the loudness your server measured: Jellyfin 10.9 or newer, or ReplayGain tags on Navidrome. Per album keeps the volume differences inside an album. This device only, not when casting.`
  String get volumeNormalizationNote {
    return Intl.message(
      'Turns loud songs down so everything plays at a similar volume. Uses the loudness your server measured: Jellyfin 10.9 or newer, or ReplayGain tags on Navidrome. Per album keeps the volume differences inside an album. This device only, not when casting.',
      name: 'volumeNormalizationNote',
      desc:
          'Help note under Volume normalization. Jellyfin and Navidrome are server product names; ReplayGain is a technical term.',
      args: [],
    );
  }

  /// `Wait for the current downloads to finish first`
  String get waitForDownloadsToFinish {
    return Intl.message(
      'Wait for the current downloads to finish first',
      name: 'waitForDownloadsToFinish',
      desc:
          'Snackbar when the user tries to change the download location while downloads are running.',
      args: [],
    );
  }

  /// `Waiting…`
  String get waiting {
    return Intl.message(
      'Waiting…',
      name: 'waiting',
      desc: 'Status of a queued album import.',
      args: [],
    );
  }

  /// `Waiting for approval`
  String get waitingForApproval {
    return Intl.message(
      'Waiting for approval',
      name: 'waitingForApproval',
      desc:
          'Status in the Quick Connect dialog while waiting for the code to be approved on another device.',
      args: [],
    );
  }

  /// `Waking up…`
  String get wakingUp {
    return Intl.message(
      'Waking up…',
      name: 'wakingUp',
      desc:
          'Subtitle of a device in the Play on picker while the app wakes it up to hand playback over. Keep short.',
      args: [],
    );
  }

  /// `What Link sees`
  String get whatLinkSees {
    return Intl.message(
      'What Link sees',
      name: 'whatLinkSees',
      desc:
          'Button and sheet title explaining which data the Jellybox Link service can see. \'Link\' is short for the product name Jellybox Link.',
      args: [],
    );
  }

  /// `What's new`
  String get whatsNew {
    return Intl.message(
      'What\'s new',
      name: 'whatsNew',
      desc:
          'Title of the panel showing app news and release notes. Keep short.',
      args: [],
    );
  }

  /// `While charging`
  String get whileCharging {
    return Intl.message(
      'While charging',
      name: 'whileCharging',
      desc:
          'Option of Keep the screen on: only while the device is charging. Keep short.',
      args: [],
    );
  }

  /// `Who is it?`
  String get whoIsIt {
    return Intl.message(
      'Who is it?',
      name: 'whoIsIt',
      desc:
          'Heading of the add-profile dialog above the list of users on the chosen server.',
      args: [],
    );
  }

  /// `Who's listening?`
  String get whosListening {
    return Intl.message(
      'Who\'s listening?',
      name: 'whosListening',
      desc:
          'Title of the profile chooser (TV) and button in Settings > Servers to switch user profile. Keep short.',
      args: [],
    );
  }

  /// `Wi-Fi`
  String get wifi {
    return Intl.message(
      'Wi-Fi',
      name: 'wifi',
      desc:
          'Unused. "Wi-Fi" network type label. Keep the usual local spelling of Wi-Fi. Keep short.',
      args: [],
    );
  }

  /// `Window`
  String get window {
    return Intl.message(
      'Window',
      name: 'window',
      desc:
          'Group header in Settings > General (desktop) above app window options. Keep short.',
      args: [],
    );
  }

  /// `Working…`
  String get working {
    return Intl.message(
      'Working…',
      name: 'working',
      desc: 'Button label while a request is running.',
      args: [],
    );
  }

  /// `Year`
  String get year {
    return Intl.message(
      'Year',
      name: 'year',
      desc: 'Field name in the smart playlist rule editor and sort menu.',
      args: [],
    );
  }

  /// `Yes`
  String get yes {
    return Intl.message(
      'Yes',
      name: 'yes',
      desc: '"Yes" button in confirmation dialogs. Keep short.',
      args: [],
    );
  }

  /// `You're offline.`
  String get youAreOffline {
    return Intl.message(
      'You\'re offline.',
      name: 'youAreOffline',
      desc: 'Shown in place of a list that needs a connection.',
      args: [],
    );
  }

  /// `You may also like`
  String get youMayAlsoLike {
    return Intl.message(
      'You may also like',
      name: 'youMayAlsoLike',
      desc: 'Heading of a row of similar albums on the album page. Keep short.',
      args: [],
    );
  }

  /// `Your device`
  String get yourDevice {
    return Intl.message(
      'Your device',
      name: 'yourDevice',
      desc:
          'Subtitle of one of the user\'s other devices in the Play on picker (continuity) when it is online and idle. Keep short.',
      args: [],
    );
  }

  /// `Your fanart.tv keys`
  String get yourFanartKeys {
    return Intl.message(
      'Your fanart.tv keys',
      name: 'yourFanartKeys',
      desc:
          'Title of the form for the user\'s own fanart.tv API keys. fanart.tv is a product name.',
      args: [],
    );
  }

  /// `Your liked songs`
  String get yourLikedSongs {
    return Intl.message(
      'Your liked songs',
      name: 'yourLikedSongs',
      desc: 'Subtitle under the "Liked songs" title on the TV playlist page.',
      args: [],
    );
  }

  /// `Your most played songs, last 30 days`
  String get yourMostPlayedLast30Days {
    return Intl.message(
      'Your most played songs, last 30 days',
      name: 'yourMostPlayedLast30Days',
      desc:
          'Subtitle under the "On repeat" playlist title on the TV playlist page.',
      args: [],
    );
  }

  /// `You're offline`
  String get youreOffline {
    return Intl.message(
      'You\'re offline',
      name: 'youreOffline',
      desc: 'Title of the TV offline screen.',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'de'),
      Locale.fromSubtags(languageCode: 'fr'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}

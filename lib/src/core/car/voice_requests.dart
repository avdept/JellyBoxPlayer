import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/car/car_content.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_toggles.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

enum VoiceFocus { any, artist, album, playlist, song }

enum VoiceResult { done, notFound, signedOut, offline, nothingPlaying, failed }

class VoiceQuery {
  const VoiceQuery({
    this.name = '',
    this.artist = '',
    this.album = '',
    this.focus = VoiceFocus.any,
  });

  final String name;
  final String artist;
  final String album;
  final VoiceFocus focus;

  bool get isEmpty =>
      name.trim().isEmpty && artist.trim().isEmpty && album.trim().isEmpty;
}

class VoiceMatch {
  const VoiceMatch(this.type, this.entry, {this.songContext});

  final String type;
  final CarEntry entry;
  final String? songContext;
}

class VoiceRequests {
  VoiceRequests(this._ref, this._content);

  static const playlistLimit = 500;

  final ProviderContainer _ref;
  final CarContent _content;

  Future<VoiceResult> play(VoiceQuery query, {bool shuffle = false}) async {
    if (query.isEmpty) {
      final result = await _playAnything();
      if (result == VoiceResult.done && shuffle) await _shuffle();
      return result;
    }
    if (!_content.isSignedIn) return VoiceResult.signedOut;
    final match = await find(query);
    if (match == null) return VoiceResult.notFound;
    return playItem(
      match.type,
      match.entry.id,
      songContext: match.songContext,
      shuffle: shuffle,
    );
  }

  Future<VoiceResult> playItem(
    String type,
    String id, {
    String? songContext,
    bool shuffle = false,
  }) async {
    await _content.play(type, id, songContext: songContext);
    if (shuffle) await _shuffle();
    return VoiceResult.done;
  }

  Future<VoiceMatch?> find(VoiceQuery query) async {
    final album = query.album.trim();
    final artist = query.artist.trim();
    var term = query.name.trim();
    var focus = query.focus;
    if (term.isEmpty) {
      term = album.isNotEmpty ? album : artist;
      if (focus == VoiceFocus.any) {
        focus = album.isNotEmpty ? VoiceFocus.album : VoiceFocus.artist;
      }
    }
    if (term.isEmpty) return null;

    if (focus == VoiceFocus.any || focus == VoiceFocus.playlist) {
      final named = _namedSet(term);
      if (named != null) return named;
    }

    final results = await _content.search(term);
    final byArtist = term == artist ? '' : artist;
    return _pick(results, focus, term, byArtist) ??
        (focus == VoiceFocus.any
            ? null
            : _pick(results, VoiceFocus.any, term, byArtist)) ??
        await _downloaded(term);
  }

  VoiceMatch? _namedSet(String term) {
    final playlist = _content
        .userPlaylists()
        .where((e) => _same(e.title, term))
        .firstOrNull;
    if (playlist != null) return VoiceMatch('playlist', playlist);
    final mix = _content.mixes().where((e) => _same(e.title, term)).firstOrNull;
    return mix == null ? null : VoiceMatch('mix', mix);
  }

  VoiceMatch? _pick(
    CarSearchResults results,
    VoiceFocus focus,
    String term,
    String artist,
  ) {
    bool exact(CarEntry e) => _same(e.title, term);
    bool byArtist(CarEntry e) =>
        artist.isEmpty || _contains(e.subtitle, artist);

    CarEntry? best(List<CarEntry> entries, {bool filter = true}) {
      final matching = filter ? entries.where(byArtist).toList() : entries;
      return matching.where(exact).firstOrNull ??
          matching.firstOrNull ??
          entries.firstOrNull;
    }

    VoiceMatch? set(String type, CarEntry? entry) =>
        entry == null ? null : VoiceMatch(type, entry);

    VoiceMatch? song(CarEntry? entry) => entry == null
        ? null
        : VoiceMatch(
            'song',
            entry,
            songContext: CarContent.searchContext,
          );

    switch (focus) {
      case VoiceFocus.artist:
        return set('artist', best(results.artists, filter: false));
      case VoiceFocus.album:
        return set('album', best(results.albums));
      case VoiceFocus.playlist:
        return set('playlist', best(results.playlists, filter: false));
      case VoiceFocus.song:
        return song(best(results.songs));
      case VoiceFocus.any:
        final exactMatch =
            set('artist', results.artists.where(exact).firstOrNull) ??
            set(
              'album',
              results.albums.where((e) => exact(e) && byArtist(e)).firstOrNull,
            ) ??
            set('playlist', results.playlists.where(exact).firstOrNull);
        if (exactMatch != null) return exactMatch;
        final songMatch = song(best(results.songs));
        if (songMatch != null) return songMatch;
        return set('artist', results.artists.firstOrNull) ??
            set('album', results.albums.firstOrNull) ??
            set('playlist', results.playlists.firstOrNull);
    }
  }

  Future<VoiceMatch?> _downloaded(String term) async {
    final downloads = (await _content.downloads()).all;
    final entry =
        downloads.where((e) => _same(e.title, term)).firstOrNull ??
        downloads.where((e) => _contains(e.title, term)).firstOrNull;
    return entry == null ? null : VoiceMatch('download', entry);
  }

  Future<VoiceResult> _playAnything() async {
    if (_ref.read(playbackProvider).songs.isNotEmpty) {
      await _ref.read(playbackProvider.notifier).resume();
      return VoiceResult.done;
    }
    if (!_content.isSignedIn) return VoiceResult.signedOut;
    final setId =
        _content.mixes().firstOrNull?.id ??
        _ref.read(likedSongsPlaylistProvider)?.id;
    if (setId == null) return VoiceResult.notFound;
    await _content.play('mix', setId);
    return VoiceResult.done;
  }

  Future<void> _shuffle() async {
    if (_ref.read(playbackProvider).shuffleEnabled) return;
    await _ref.read(playbackProvider.notifier).setShuffle(enabled: true);
  }

  Future<VoiceResult> setLiked({required bool liked}) async {
    if (_currentSong == null) return VoiceResult.nothingPlaying;
    if (_ref.read(isOfflineProvider)) return VoiceResult.offline;
    final saved = await PlaybackToggles(_ref).setFavourite(favourite: liked);
    return saved ? VoiceResult.done : VoiceResult.failed;
  }

  Future<LibraryItem?> findPlaylist(String name) async {
    if (!_content.isSignedIn || name.trim().isEmpty) return null;
    final playlists = await _serverPlaylists();
    return playlists.where((p) => _same(p.name, name)).firstOrNull ??
        playlists.where((p) => _contains(p.name, name)).firstOrNull;
  }

  Future<VoiceResult> addCurrentSong(String playlistName) async {
    final song = _currentSong;
    if (song == null || song.isRadioStream) return VoiceResult.nothingPlaying;
    if (!_content.isSignedIn) return VoiceResult.signedOut;
    if (_ref.read(isOfflineProvider)) return VoiceResult.offline;
    final playlist = await findPlaylist(playlistName);
    if (playlist == null) return VoiceResult.notFound;
    try {
      await _ref
          .read(mediaServerClientProvider)
          .addPlaylistItems(playlistId: playlist.id, itemIds: [song.id]);
    } on Object {
      return VoiceResult.failed;
    }
    _ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
    return VoiceResult.done;
  }

  Future<List<String>> playlistNames() async {
    if (!_content.isSignedIn) return const [];
    final server = await _serverPlaylists();
    final names = <String>{
      for (final entry in _content.userPlaylists()) entry.title,
      for (final entry in _content.mixes()) entry.title,
      for (final item in server) item.name,
    };
    return names.where((n) => n.trim().isNotEmpty).toList();
  }

  Future<List<LibraryItem>> _serverPlaylists() async {
    try {
      final page = await _ref
          .read(mediaServerClientProvider)
          .getPlaylists(const LibraryQuery(limit: playlistLimit));
      return page.items;
    } on Object {
      return const [];
    }
  }

  LibraryItem? get _currentSong {
    final state = _ref.read(playbackProvider);
    final index = state.currentMediaIndex;
    return index == null ? null : state.songs.elementAtOrNull(index);
  }

  static String _key(String value) => value.toLowerCase().replaceAll(
    RegExp(r'[^\p{L}\p{N}]+', unicode: true),
    '',
  );

  static bool _same(String a, String b) {
    final key = _key(a);
    return key.isNotEmpty && key == _key(b);
  }

  static bool _contains(String text, String part) {
    final key = _key(part);
    return key.isNotEmpty && _key(text).contains(key);
  }
}

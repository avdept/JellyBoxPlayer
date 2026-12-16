import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/instant_mix_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/providers/shuffle_all.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:optional_features/genre_playlists.dart';

const _setSongsLimit = 300;
const _favouriteSongsLimit = 500;

enum SetPlaybackResult {
  started,
  empty,
  busy,
}

class SetPlaybackNotifier extends StateNotifier<String?> {
  SetPlaybackNotifier(this._ref, {Random? random})
    : _random = random ?? Random(),
      super(null);

  final Ref _ref;
  final Random _random;

  Future<SetPlaybackResult> playItem(LibraryItem item) {
    if (isLikedSongsId(item.id)) return playFavouriteSongs(item);
    if (isInstantMixId(item.id)) {
      final mix = _ref.read(instantMixesProvider.notifier).byId(item.id);
      return mix == null
          ? Future.value(SetPlaybackResult.empty)
          : playInstantMix(mix);
    }
    return switch (item.kind) {
      ItemKind.album => playAlbum(item),
      ItemKind.artist => playArtist(item),
      ItemKind.genre => playGenre(item),
      ItemKind.playlist when isGeneratedPlaylistId(item.id) =>
        playGeneratedPlaylist(item),
      ItemKind.playlist => playPlaylist(item),
      ItemKind.song || ItemKind.library || ItemKind.unknown => Future.value(
        SetPlaybackResult.busy,
      ),
    };
  }

  Future<SetPlaybackResult> playAlbum(LibraryItem album) => _play(
    setItem: album,
    fetchSongs: () => albumSongs(album.id),
  );

  Future<List<LibraryItem>> albumSongs(String albumId) async {
    if (!_ref.read(isOfflineProvider)) {
      try {
        final resp = await _ref
            .read(mediaServerClientProvider)
            .getSongs(albumId);
        return _byIndexNumber(resp.items);
      } on Object {}
    }
    final downloaded = await _ref
        .read(downloadDatabaseProvider)
        .getDownloadedSongs(albumId);
    return _byIndexNumber(downloaded.map((s) => s.item).toList());
  }

  List<LibraryItem> _byIndexNumber(List<LibraryItem> songs) =>
      [...songs]..sort(LibraryItem.compareAlbumOrder);

  Future<SetPlaybackResult> playArtist(LibraryItem artist) =>
      _play(setItem: artist, fetchSongs: () => artistSongs(artist.id));

  Future<List<LibraryItem>> artistSongs(String artistId) async {
    final resp = await _ref
        .read(mediaServerClientProvider)
        .getSongsOfSet(
          LibraryQuery(
            artistIds: [artistId],
            sort: ItemSort.albumOrder,
            limit: _setSongsLimit,
          ),
        );
    return resp.items;
  }

  Future<SetPlaybackResult> resume(ResumePoint point) {
    final item = point.item;
    if (isInstantMixId(item.id)) {
      _ref.read(instantMixesProvider.notifier).touch(item.id);
    }
    return _play(
      setItem: item,
      fetchSongs: () => _songsOf(item),
      startAt: point,
    );
  }

  Future<List<LibraryItem>> _songsOf(LibraryItem set) => switch (set.kind) {
    ItemKind.album => albumSongs(set.id),
    ItemKind.artist => artistSongs(set.id),
    ItemKind.playlist when isLikedSongsId(set.id) => favouriteSongs(),
    ItemKind.playlist => _orderedPlaylistSongs(set.id),
    _ => Future.value(const []),
  };

  Future<List<LibraryItem>> _orderedPlaylistSongs(String playlistId) async {
    final songs = await playlistSongs(playlistId);
    return _ref.read(playlistSongOrderProvider(playlistId)).apply(songs);
  }

  Future<SetPlaybackResult> playGenre(LibraryItem genre) => _play(
    setItem: genre,
    fetchSongs: () async {
      final resp = await _ref
          .read(mediaServerClientProvider)
          .getSongsOfSet(
            LibraryQuery(
              libraryId: _ref.read(currentLibraryProvider).valueOrNull.queryId,
              genreIds: [genre.id],
              sort: ItemSort.random,
              limit: _setSongsLimit,
            ),
          );
      return resp.items;
    },
  );

  Future<SetPlaybackResult> playInstantMix(InstantMix mix) {
    _ref.read(instantMixesProvider.notifier).touch(mix.item.id);
    return _play(
      setItem: mix.item,
      fetchSongs: () async => mix.songs,
      keepPlaying: mix.seed.kind == ItemKind.song ? mix.seed.id : null,
    );
  }

  Future<SetPlaybackResult> playGeneratedPlaylist(LibraryItem playlist) =>
      _play(
        setItem: playlist,
        fetchSongs: () => generatedPlaylistSongs(playlist.id),
      );

  Future<List<LibraryItem>> generatedPlaylistSongs(String playlistId) =>
      _ref.read(playlistSongsSourceProvider).songsOf(playlistId);

  Future<SetPlaybackResult> playPlaylist(LibraryItem playlist) => _play(
    setItem: playlist,
    fetchSongs: () => playlistSongs(playlist.id),
  );

  Future<List<LibraryItem>> playlistSongs(String playlistId) async {
    final source = _ref.read(playlistSongsSourceProvider);
    if (!_ref.read(isOfflineProvider)) {
      try {
        return await source.songsOf(playlistId);
      } on Object {}
    }
    return source.downloadedSnapshot(playlistId);
  }

  Future<SetPlaybackResult> playSongs(
    LibraryItem setItem,
    List<LibraryItem> songs,
  ) => _play(setItem: setItem, fetchSongs: () async => songs);

  Future<SetPlaybackResult> shufflePlay(
    LibraryItem setItem,
    Future<List<LibraryItem>> Function() fetchSongs,
  ) => _play(
    setItem: setItem,
    fetchSongs: () async => [...await fetchSongs()]..shuffle(_random),
    shuffleModeOff: true,
  );

  Future<SetPlaybackResult> shuffleAll() {
    final libraryId = _ref.read(currentLibraryProvider).valueOrNull?.id;
    return _play(
      setItem: shuffleAllSet(libraryId),
      fetchSongs: () => randomLibrarySongs(
        _ref.read(mediaServerClientProvider),
        libraryId: libraryId,
        limit: shuffleAllLimit,
      ),
      shuffleModeOff: true,
    );
  }

  Future<SetPlaybackResult> playFavouriteSongs(LibraryItem placeholder) =>
      _play(setItem: placeholder, fetchSongs: favouriteSongs);

  Future<List<LibraryItem>> favouriteSongs() async {
    if (!_ref.read(isOfflineProvider)) {
      try {
        final resp = await _ref
            .read(mediaServerClientProvider)
            .getAllSongs(
              LibraryQuery(
                libraryId: _ref
                    .read(currentLibraryProvider)
                    .valueOrNull
                    .queryId,
                sort: likedSongsSortField(
                  _ref.read(serverCapabilitiesProvider),
                ).itemSort,
                direction: SortDirection.descending,
                filters: const {ItemFilterFlag.favorite},
                limit: _favouriteSongsLimit,
              ),
            );
        return resp.items;
      } on Object {}
    }
    final liked = _ref.read(likedSongsPlaylistProvider);
    if (liked == null) return const [];
    return _ref.read(playlistSongsSourceProvider).downloadedSnapshot(liked.id);
  }

  Future<SetPlaybackResult> _play({
    required LibraryItem setItem,
    required Future<List<LibraryItem>> Function() fetchSongs,
    String? keepPlaying,
    bool shuffleModeOff = false,
    ResumePoint? startAt,
  }) async {
    if (state != null) return SetPlaybackResult.busy;
    state = setItem.id;
    try {
      final songs = await fetchSongs();
      if (songs.isEmpty) return SetPlaybackResult.empty;
      final playback = _ref.read(playbackProvider.notifier);
      if (shuffleModeOff && _ref.read(playbackProvider).shuffleEnabled) {
        playback.adoptShuffle(enabled: false);
      }
      final start = startAt == null
          ? null
          : songs.firstWhereOrNull((song) => song.id == startAt.songId);
      if (start != null) {
        await playback.play(
          start,
          songs,
          setItem,
          sourceId: setItem.id,
          initialPosition: startAt!.position,
          resuming: true,
        );
        return SetPlaybackResult.started;
      }
      if (keepPlaying != null &&
          _currentSongId() == keepPlaying &&
          await playback.replaceUpcoming(
            songs,
            setItem,
            sourceId: setItem.id,
          )) {
        return SetPlaybackResult.started;
      }
      await playback.play(songs.first, songs, setItem, sourceId: setItem.id);
      return SetPlaybackResult.started;
    } finally {
      state = null;
    }
  }

  String? _currentSongId() => _ref.read(barSongProvider)?.id;
}

final setPlaybackProvider = StateNotifierProvider<SetPlaybackNotifier, String?>(
  SetPlaybackNotifier.new,
);

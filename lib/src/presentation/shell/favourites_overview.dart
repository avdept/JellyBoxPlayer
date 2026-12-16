import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

enum FavouritesState { offline, loading, empty, ready }

typedef FavouritesOverview = ({
  FavouritesState state,
  List<LibraryItem> albums,
  List<LibraryItem> artists,
  List<LibraryItem> playlists,
  List<LibraryItem> songs,
  int totalSongs,
  bool hasMoreSongs,
  VoidCallback onSongUpdated,
});

FavouritesOverview favouritesOverview(WidgetRef ref) {
  final isOffline = ref.watch(isOfflineProvider);
  final albums =
      ref.watch(favouriteAlbumsProvider).valueOrNull ?? const <LibraryItem>[];
  final artists =
      ref.watch(favouriteArtistsProvider).valueOrNull ?? const <LibraryItem>[];
  final playlists =
      ref.watch(favouritePlaylistsProvider).valueOrNull ??
      const <LibraryItem>[];
  final songsPage =
      ref.watch(favouriteSongsProvider).valueOrNull ?? const LibraryPage();
  final songs = songsPage.items;

  final isLoading =
      ref.watch(favouriteAlbumsProvider).isLoading ||
      ref.watch(favouriteArtistsProvider).isLoading ||
      ref.watch(favouritePlaylistsProvider).isLoading ||
      ref.watch(favouriteSongsProvider).isLoading;
  final isEmpty =
      albums.isEmpty && artists.isEmpty && playlists.isEmpty && songs.isEmpty;

  return (
    state: isOffline
        ? FavouritesState.offline
        : !isEmpty
        ? FavouritesState.ready
        : isLoading
        ? FavouritesState.loading
        : FavouritesState.empty,
    albums: albums,
    artists: artists,
    playlists: playlists,
    songs: songs,
    totalSongs: songsPage.totalRecordCount,
    hasMoreSongs: songsPage.totalRecordCount > songs.length,
    onSongUpdated: () => ref.invalidate(favouriteSongsProvider),
  );
}

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/library/release_type_sections.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/home_sections_provider.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';

final sessionRatingsProvider = StateProvider<Map<String, int>>((ref) {
  ref.watch(currentUserProvider);
  return const {};
});

int shownRating(WidgetRef ref, LibraryItem item) =>
    ref.watch(sessionRatingsProvider)[item.id] ?? item.userData.rating;

bool canRateFromMenu(WidgetRef ref, LibraryItem item) =>
    (item.kind == ItemKind.song || item.kind == ItemKind.album) &&
    ref.read(ratingsEnabledProvider);

typedef PlaylistAddResult = ({int added, bool failed});

enum SaveAsPlaylistResult { saved, empty, failed }

class LibraryActions {
  const LibraryActions(this._ref);

  final Ref _ref;

  static const _playlistReleaseTypes = {'album', 'ep', 'single'};
  static const _albumSongsConcurrency = 4;

  Future<LibraryItem> setFavourite(
    LibraryItem item, {
    required bool favourite,
  }) async {
    await _ref
        .read(mediaServerClientProvider)
        .setFavorite(item.id, favorite: favourite);
    switch (item.kind) {
      case ItemKind.album:
        _ref.invalidate(favouriteAlbumsProvider);
      case ItemKind.artist:
        _ref.invalidate(favouriteArtistsProvider);
      case ItemKind.playlist:
        _ref.invalidate(favouritePlaylistsProvider);
      case ItemKind.song:
        _ref.invalidate(favouriteSongsProvider);
      case _:
        break;
    }
    _ref.read(favouritesChangedProvider.notifier).state++;
    return item.copyWith(
      userData: item.userData.copyWith(isFavorite: favourite),
    );
  }

  Future<LibraryItem> toggleFavourite(LibraryItem item) =>
      setFavourite(item, favourite: !item.userData.isFavorite);

  Future<LibraryItem> rate(LibraryItem item, int rating) async {
    await _ref.read(mediaServerClientProvider).setRating(item.id, rating);
    _ref
        .read(sessionRatingsProvider.notifier)
        .update((ratings) => {...ratings, item.id: rating});
    return item.copyWith(userData: item.userData.copyWith(rating: rating));
  }

  Future<LibraryItem> lookup(String id, {required ItemKind kind}) =>
      _ref.read(mediaServerClientProvider).getItem(id, kind: kind);

  Future<List<List<LibraryItem>>> playlistBatchesFor(LibraryItem item) async {
    final playback = _ref.read(setPlaybackProvider.notifier);
    return switch (item.kind) {
      ItemKind.artist => _artistAlbumSongs(item),
      ItemKind.song => [
        [item],
      ],
      ItemKind.album => [await playback.albumSongs(item.id)],
      ItemKind.playlist => [await playback.playlistSongs(item.id)],
      _ => const [],
    };
  }

  Future<PlaylistAddResult> addToPlaylist(
    LibraryItem playlist,
    List<List<LibraryItem>> batches,
  ) async {
    final client = _ref.read(mediaServerClientProvider);
    var added = 0;
    try {
      for (final songs in batches) {
        if (songs.isEmpty) continue;
        await client.addPlaylistItems(
          playlistId: playlist.id,
          itemIds: [for (final song in songs) song.id],
        );
        added += songs.length;
      }
    } on Object {
      if (added > 0) _ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
      return (added: added, failed: true);
    }
    if (added > 0) _ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
    return (added: added, failed: false);
  }

  Future<void> removeFromPlaylist(String playlistId, String entryId) async {
    await _ref
        .read(mediaServerClientProvider)
        .removePlaylistItem(playlistId: playlistId, entryId: entryId);
    _ref.read(downloadSyncProvider).syncPlaylist(playlistId);
  }

  Future<String?> createPlaylist(String name, {required bool isPublic}) => _ref
      .read(mediaServerClientProvider)
      .createPlaylist(
        PlaylistData(
          name: name,
          userId: _ref.read(currentUserProvider)!.userId,
          isPublic: isPublic,
        ),
      );

  Future<SaveAsPlaylistResult> saveAsPlaylist(
    ({String id, String name}) source,
    String name, {
    required bool isPublic,
  }) async {
    final client = _ref.read(mediaServerClientProvider);
    String? createdId;
    try {
      final songs = await _ref
          .read(playlistSongsSourceProvider)
          .songsOf(source.id);
      if (songs.isEmpty) return SaveAsPlaylistResult.empty;
      createdId = await createPlaylist(name, isPublic: isPublic);
      if (createdId == null) throw StateError('no playlist id');
      await client.replacePlaylistItems(
        playlistId: createdId,
        itemIds: [for (final song in songs) song.id],
      );
      await _copyCover(source, createdId, name);
      _ref
        ..invalidate(playlistsProvider)
        ..invalidate(homePlaylistsProvider);
      return SaveAsPlaylistResult.saved;
    } on Object catch (error) {
      debugPrint('[SmartPlaylists] save as playlist failed: $error');
      if (createdId case final id?) {
        await client.deletePlaylist(id).catchError((Object _) {});
      }
      return SaveAsPlaylistResult.failed;
    }
  }

  Future<void> _copyCover(
    ({String id, String name}) source,
    String playlistId,
    String name,
  ) async {
    final covers = _ref.read(playlistCoversProvider.notifier);
    try {
      await covers.restored;
      final design = covers.designOf(source.id);
      if (design == null) return;
      await covers.save(
        playlistId,
        design.title == source.name ? design.copyWith(title: name) : design,
      );
    } on Object catch (error) {
      debugPrint('[SmartPlaylists] copying the cover failed: $error');
    }
  }

  Future<List<LibraryItem>> allFavouriteSongs({
    ItemSort? sort,
    bool descending = true,
  }) => fetchAllFavouriteSongs(
    _ref.read(mediaServerClientProvider),
    libraryId: _ref.read(currentLibraryProvider).valueOrNull.queryId,
    sort: sort,
    direction: sortDirectionOf(descending: descending),
  );

  Future<void> deletePlaylist(String playlistId) async {
    await _ref.read(mediaServerClientProvider).deletePlaylist(playlistId);
    _ref.invalidate(playlistsProvider);
  }

  Future<List<List<LibraryItem>>> _artistAlbumSongs(LibraryItem artist) async {
    final page = await _ref
        .read(mediaServerClientProvider)
        .getAlbums(
          LibraryQuery(
            sort: ItemSort.releaseDate,
            direction: SortDirection.descending,
            artistIds: [artist.id],
          ),
        );
    final albums = [
      for (final section in releaseTypeSections(page.items))
        if (_playlistReleaseTypes.contains(section.primary)) ...section.albums,
    ];
    final playback = _ref.read(setPlaybackProvider.notifier);
    return [
      for (final chunk in albums.slices(_albumSongsConcurrency))
        ...await Future.wait([
          for (final album in chunk) playback.albumSongs(album.id),
        ]),
    ];
  }
}

final libraryActionsProvider = Provider<LibraryActions>(LibraryActions.new);

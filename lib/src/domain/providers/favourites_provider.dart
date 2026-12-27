import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/has_session_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

const favouritesLimit = 100;

LibraryItem likedSongsPlaylistFor(String userId) =>
    UserPlaylist.likedSongs.itemFor(userId);

bool isLikedSongsId(String id) => EphemeralPlaylistId.isLikedSongs(id);

final favouritesChangedProvider = StateProvider<int>((ref) => 0);

void markFavouritesChanged(Ref ref) =>
    ref.read(favouritesChangedProvider.notifier).state++;

final Provider<LibraryItem?> likedSongsPlaylistProvider = Provider((ref) {
  final userId = ref.watch(currentUserProvider)?.userId;
  return userId == null ? null : likedSongsPlaylistFor(userId);
});

const _favouriteFilter = {ItemFilterFlag.favorite};
const allFavouritesPageSize = 200;

EntityFilter likedSongsSortField(MediaServerCapabilities capabilities) =>
    capabilities.likedTimestamp
    ? EntityFilter.dateLiked
    : EntityFilter.dateCreated;

Filter defaultLikedSongsFilter(MediaServerCapabilities capabilities) =>
    Filter(orderBy: likedSongsSortField(capabilities), desc: true);

Future<List<LibraryItem>> fetchAllFavouriteSongs(
  MediaServerClient client, {
  String? libraryId,
  ItemSort? sort,
  SortDirection direction = SortDirection.descending,
}) async {
  final order = sort ?? likedSongsSortField(client.capabilities).itemSort;
  final stable = order != ItemSort.random;
  final songs = <LibraryItem>[];
  final seen = <String>{};
  var startIndex = 0;
  while (true) {
    final page = await client.getAllSongs(
      LibraryQuery(
        libraryId: libraryId,
        sort: stable ? order : ItemSort.dateCreated,
        direction: stable ? direction : SortDirection.descending,
        filters: _favouriteFilter,
        startIndex: startIndex,
        limit: allFavouritesPageSize,
      ),
    );
    var added = 0;
    for (final song in page.items) {
      if (seen.add(song.id)) {
        songs.add(song);
        added++;
      }
    }
    startIndex += page.items.length;
    if (added == 0 || page.items.length < allFavouritesPageSize) break;
    if (page.totalRecordCount > 0 && startIndex >= page.totalRecordCount) {
      break;
    }
  }
  return songs;
}

List<LibraryItem> mergeLikedOrder(
  List<String> localIds,
  List<LibraryItem> songs,
) {
  final local = localIds.toSet();
  final byId = {for (final song in songs) song.id: song};
  return [
    for (final song in songs)
      if (!local.contains(song.id)) song,
    for (final id in localIds)
      if (byId[id] case final song?) song,
  ];
}

final AutoDisposeFutureProvider<List<LibraryItem>> favouriteAlbumsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null || !ref.watch(hasSessionProvider)) return const [];

      final page = await api.getAlbums(
        LibraryQuery(
          libraryId: ref.watch(currentLibraryProvider).valueOrNull.queryId,
          filters: _favouriteFilter,
          limit: favouritesLimit,
        ),
      );
      return page.items;
    });

final AutoDisposeFutureProvider<List<LibraryItem>> favouriteArtistsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null || !ref.watch(hasSessionProvider)) return const [];

      final page = await api.getArtists(
        const LibraryQuery(filters: _favouriteFilter, limit: favouritesLimit),
      );
      return page.items;
    });

final AutoDisposeFutureProvider<List<LibraryItem>> favouritePlaylistsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null || !ref.watch(hasSessionProvider)) return const [];

      if (!ref.watch(serverCapabilitiesProvider).playlistFavourites) {
        return const [];
      }

      final page = await api.getPlaylists(
        const LibraryQuery(filters: _favouriteFilter, limit: favouritesLimit),
      );
      return page.items;
    });

final AutoDisposeProvider<AsyncValue<List<LibraryItem>>>
homeFavouritesProvider = Provider.autoDispose((ref) {
  final playlists = ref.watch(favouritePlaylistsProvider);
  final albums = ref.watch(favouriteAlbumsProvider);
  for (final part in [playlists, albums]) {
    if (part.hasError && !part.isLoading) {
      return AsyncError(part.error!, part.stackTrace ?? StackTrace.empty);
    }
  }
  if (playlists.hasValue && albums.hasValue) {
    return AsyncData([...playlists.requireValue, ...albums.requireValue]);
  }
  return const AsyncLoading();
});

final AutoDisposeFutureProvider<LibraryPage> favouriteSongsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null || !ref.watch(hasSessionProvider))
        return const LibraryPage();

      return api.getAllSongs(
        LibraryQuery(
          libraryId: ref.watch(currentLibraryProvider).valueOrNull.queryId,
          filters: _favouriteFilter,
          limit: favouritesLimit,
        ),
      );
    });

class FavouriteSongsNotifier
    extends AutoDisposeFamilyAsyncNotifier<ItemsPage, Filter> {
  late MediaServerClient _api;
  String? _libraryId;
  String? _userId;

  @override
  FutureOr<ItemsPage> build(Filter arg) async {
    if (ref.watch(isOfflineProvider)) throw const OfflineException();
    _api = ref.watch(mediaServerClientProvider);
    _libraryId = ref.watch(currentLibraryProvider).valueOrNull.queryId;
    _userId = ref.watch(hasSessionProvider)
        ? ref.watch(currentUserProvider)?.userId
        : null;
    return _fetch(startPage: const ItemsPage());
  }

  Future<ItemsPage> _fetch({
    int startIndex = 0,
    ItemsPage startPage = const ItemsPage(),
  }) async {
    final userId = _userId;
    if (userId == null || !ref.watch(hasSessionProvider)) return startPage;

    final page = await _api.getAllSongs(
      LibraryQuery(
        libraryId: _libraryId,
        sort: arg.orderBy.itemSort,
        direction: sortDirectionOf(descending: arg.desc),
        filters: _favouriteFilter,
        startIndex: startIndex,
      ),
    );
    final loaded = {for (final song in startPage.items) song.id};
    return startPage.copyWith(
      items: [
        ...startPage.items,
        for (final song in page.items)
          if (loaded.add(song.id)) song,
      ],
      currentPage: startPage.currentPage + 1,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = await AsyncValue.guard(
      () => _fetch(
        startIndex: current.currentPage * current.totalPerPage,
        startPage: current,
      ),
    );
  }

  void updateItem(LibraryItem updated) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.id == updated.id) updated else item,
        ],
      ),
    );
  }
}

final favouriteSongsListProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      FavouriteSongsNotifier,
      ItemsPage,
      Filter
    >(FavouriteSongsNotifier.new);

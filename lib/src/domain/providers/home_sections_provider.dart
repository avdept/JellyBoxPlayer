import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/has_session_provider.dart';
import 'package:jplayer/src/domain/providers/instant_mix_provider.dart';
import 'package:jplayer/src/domain/providers/mood_playlists_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

const homeSectionLimit = 20;

final AutoDisposeFutureProvider<List<LibraryItem>>
recentlyPlayedAlbumsProvider = FutureProvider.autoDispose((ref) async {
  if (ref.watch(isOfflineProvider)) throw const OfflineException();
  final api = ref.watch(mediaServerClientProvider);
  final userId = ref.watch(currentUserProvider)?.userId;
  if (userId == null || !ref.watch(hasSessionProvider)) return const [];

  return api.getRecentlyPlayedAlbums(
    libraryId: ref.watch(currentLibraryProvider).valueOrNull.queryId,
    limit: homeSectionLimit,
  );
});

final AutoDisposeProvider<AsyncValue<List<LibraryItem>>>
recentlyPlayedItemsProvider = Provider.autoDispose((ref) {
  final mixes = ref.watch(libraryInstantMixesProvider);
  return ref
      .watch(recentlyPlayedAlbumsProvider)
      .whenData((albums) => [for (final mix in mixes) mix.item, ...albums]);
});

final AutoDisposeFutureProvider<List<LibraryItem>>
frequentlyPlayedAlbumsProvider = FutureProvider.autoDispose((ref) async {
  if (ref.watch(isOfflineProvider)) throw const OfflineException();
  final api = ref.watch(mediaServerClientProvider);
  final userId = ref.watch(currentUserProvider)?.userId;
  if (userId == null || !ref.watch(hasSessionProvider)) return const [];

  return api.getMostPlayedAlbums(
    libraryId: ref.watch(currentLibraryProvider).valueOrNull.queryId,
    limit: homeSectionLimit,
  );
});

final AutoDisposeFutureProvider<List<LibraryItem>> recentlyAddedAlbumsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null || !ref.watch(hasSessionProvider)) return const [];

      return api.getLatestAlbums(
        libraryId: ref.watch(currentLibraryProvider).valueOrNull.queryId,
        limit: homeSectionLimit,
      );
    });

final AutoDisposeFutureProvider<List<LibraryItem>> recentReleasesProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null || !ref.watch(hasSessionProvider)) return const [];

      return api.getRecentReleases(
        libraryId: ref.watch(currentLibraryProvider).valueOrNull.queryId,
        limit: homeSectionLimit,
      );
    });

final AutoDisposeFutureProvider<List<LibraryItem>> homePlaylistsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null || !ref.watch(hasSessionProvider)) return const [];

      final sort = ref.watch(homePlaylistSortProvider);
      if (ref.watch(moodsHiddenFromPlaylistsProvider)) {
        final all = await fetchAllPlaylists(
          api,
          sort: sort.orderBy.itemSort,
          direction: sortDirectionOf(descending: sort.desc),
        );
        return all
            .where((playlist) => !playlist.isMood)
            .take(homeSectionLimit)
            .toList();
      }
      final page = await api.getPlaylists(
        LibraryQuery(
          sort: sort.orderBy.itemSort,
          direction: sortDirectionOf(descending: sort.desc),
          limit: homeSectionLimit,
        ),
      );
      return page.items;
    });

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/has_session_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

const allPlaylistsPageSize = 1000;

Future<List<LibraryItem>> fetchAllPlaylists(
  MediaServerClient client, {
  ItemSort sort = ItemSort.name,
  SortDirection direction = SortDirection.ascending,
}) async {
  final all = <LibraryItem>[];
  while (true) {
    final page = await client.getPlaylists(
      LibraryQuery(
        sort: sort,
        direction: direction,
        startIndex: all.length,
        limit: allPlaylistsPageSize,
      ),
    );
    all.addAll(page.items);
    if (page.items.length < allPlaylistsPageSize) return all;
  }
}

final moodsHiddenFromPlaylistsProvider = Provider<bool>(
  (ref) => !ref.watch(settingProvider(AppSetting.moodsWithPlaylists)),
);

final AutoDisposeFutureProvider<List<LibraryItem>> moodPlaylistsProvider =
    FutureProvider.autoDispose((ref) async {
      if (!ref.watch(moodsHiddenFromPlaylistsProvider)) return const [];
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null || !ref.watch(hasSessionProvider)) return const [];
      final all = await fetchAllPlaylists(api);
      return [
        for (final playlist in all)
          if (playlist.isMood) playlist,
      ];
    });

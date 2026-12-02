import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/data/backend/smart_song_catalog.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/play_history_database_provider.dart';
import 'package:jplayer/src/data/providers/smart_playlist_database_provider.dart';
import 'package:jplayer/src/data/storages/play_history_signals.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlist_refresher.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlists_notifier.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

final smartPlaylistsProvider =
    StateNotifierProvider<SmartPlaylistsNotifier, List<SmartPlaylist>>(
      (ref) => SmartPlaylistsNotifier(
        ref.watch(smartPlaylistDatabaseProvider),
        onChanged: (id) => ref.read(downloadSyncProvider).syncPlaylist(id),
        onRemoved: (id) async {
          if (await ref
              .read(downloadDatabaseProvider)
              .isPlaylistDownloaded(id)) {
            await ref.read(downloadManagerProvider).deletePlaylist(id);
          }
        },
      ),
    );

final smartPlaylistProvider = Provider.family<SmartPlaylist?, String>(
  (ref, id) =>
      ref.watch(smartPlaylistsProvider).firstWhereOrNull((p) => p.id == id),
);

final smartPlaylistItemsProvider = Provider<List<LibraryItem>>(
  (ref) => [
    for (final playlist in ref.watch(smartPlaylistsProvider)) playlist.item,
  ],
);

final smartPlaylistRefresherProvider = Provider<SmartPlaylistRefresher>((ref) {
  final notifier = ref.watch(smartPlaylistsProvider.notifier);
  final client = ref.watch(mediaServerClientProvider);
  final signals = PlayHistorySignals(ref.watch(playHistoryDatabaseProvider));
  return SmartPlaylistRefresher(
    definition: (id) async {
      await notifier.restored;
      return notifier.byId(id);
    },
    database: ref.watch(smartPlaylistDatabaseProvider),
    evaluator: (playlists, libraryId) => SmartEvaluator(
      catalog: ServerSongCatalog(
        client,
        signals: signals,
        playlists: playlists,
        libraryId: libraryId,
      ),
      signals: signals,
      playlists: playlists,
    ),
    otherPlaylistSongs: (id) =>
        ref.read(playlistSongsSourceProvider).songsOf(id),
    libraryId: () => ref.read(currentLibraryProvider).valueOrNull?.id,
    isOffline: () => ref.read(isOfflineProvider),
  );
});

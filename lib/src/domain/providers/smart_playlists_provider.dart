import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/backend/smart_song_catalog.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/play_history_database_provider.dart';
import 'package:jplayer/src/data/providers/smart_playlist_database_provider.dart';
import 'package:jplayer/src/data/storages/play_history_signals.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlist_prefetch.dart';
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

final ProviderFamily<SmartPlaylist?, String> smartPlaylistProvider =
    Provider.family<SmartPlaylist?, String>(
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
    evaluator: (playlists, libraryId) {
      final ratings = {
        for (final set in RatedSet.values)
          set: ServerRatings(client, set, libraryId: libraryId),
      };
      return SmartEvaluator(
        catalog: ServerSongCatalog(
          client,
          signals: signals,
          playlists: playlists,
          ratings: ratings,
          libraryId: libraryId,
        ),
        signals: signals,
        playlists: playlists,
        ratings: ratings,
      );
    },
    otherPlaylistSongs: (id) =>
        ref.read(playlistSongsSourceProvider).songsOf(id),
    libraryId: () => ref.read(currentLibraryProvider).valueOrNull.queryId,
    isOffline: () => ref.read(isOfflineProvider),
  );
});

final smartPlaylistPrefetchProvider = Provider<SmartPlaylistPrefetch>((ref) {
  final notifier = ref.watch(smartPlaylistsProvider.notifier);
  final refresher = ref.watch(smartPlaylistRefresherProvider);
  final prefetch = SmartPlaylistPrefetch(
    playlists: () async {
      await notifier.restored;
      return ref.read(smartPlaylistsProvider);
    },
    refresh: refresher.contents,
    canRun: () =>
        !ref.read(isOfflineProvider) &&
        !ref.read(manualOfflineProvider) &&
        ref.read(currentUserProvider) != null &&
        ref.read(currentLibraryProvider).hasValue,
  );
  void run() => unawaited(prefetch.run());

  ref
    ..listen<bool>(isOfflineProvider, (previous, next) {
      if (previous != next && !next) run();
    })
    ..listen<String?>(
      currentLibraryProvider.select((library) => library.valueOrNull.queryId),
      (previous, next) {
        if (previous != next && next != null) run();
      },
    );
  final startup = Timer(const Duration(seconds: 20), run);
  final periodic = Timer.periodic(const Duration(minutes: 30), (_) => run());
  final lifecycle = AppLifecycleListener(onResume: run);
  ref.onDispose(() {
    startup.cancel();
    periodic.cancel();
    lifecycle.dispose();
  });
  return prefetch;
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/downloaded_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';

final standaloneDownloadedSongsProvider = FutureProvider<List<DownloadedSong>>((
  ref,
) {
  ref.watch(downloadsRevisionProvider);
  return ref.watch(downloadDatabaseProvider).getStandaloneSongs();
});

final downloadedBytesProvider = FutureProvider<int>((ref) {
  ref.watch(downloadsRevisionProvider);
  return ref.watch(downloadDatabaseProvider).downloadedBytes();
});

final FutureProviderFamily<int, bool> downloadedPlaylistBytesProvider =
    FutureProvider.family<int, bool>((ref, smart) async {
      ref.watch(downloadsRevisionProvider);
      final playlists = await ref.watch(downloadedPlaylistsProvider.future);
      return ref.watch(downloadDatabaseProvider).playlistBytes([
        for (final playlist in playlists)
          if (EphemeralPlaylistId.isSmart(playlist.item.id) == smart)
            playlist.item.id,
      ]);
    });

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';

enum DownloadToggle { started, removed, skipped }

class DownloadActions {
  const DownloadActions(this._ref);

  final Ref _ref;

  Future<bool> isDownloaded(LibraryItem item) {
    final database = _ref.read(downloadDatabaseProvider);
    return switch (item.kind) {
      ItemKind.song => database.isSongDownloaded(item.id),
      ItemKind.album => database.isAlbumDownloaded(item.id),
      ItemKind.playlist => database.isPlaylistDownloaded(item.id),
      _ => Future.value(false),
    };
  }

  Future<bool> isPlaylistDownloaded(String playlistId) =>
      _ref.read(downloadDatabaseProvider).isPlaylistDownloaded(playlistId);

  Future<DownloadToggle> toggle(
    LibraryItem item, {
    required bool downloading,
    required bool Function() blockedOffline,
  }) async {
    final manager = _ref.read(downloadManagerProvider);
    switch (item.kind) {
      case ItemKind.song:
        if (await isDownloaded(item)) {
          await manager.deleteSong(item.id);
          return DownloadToggle.removed;
        }
        await manager.downloadSong(item);
      case ItemKind.album:
        if (downloading || await isDownloaded(item)) {
          await manager.deleteAlbum(item.id);
          return DownloadToggle.removed;
        }
        if (blockedOffline()) return DownloadToggle.skipped;
        final page = await _ref
            .read(mediaServerClientProvider)
            .getSongs(item.id);
        await manager.downloadAlbum(item, page.items);
      case ItemKind.playlist:
        if (downloading || await isDownloaded(item)) {
          await manager.deletePlaylist(item.id);
          return DownloadToggle.removed;
        }
        if (blockedOffline()) return DownloadToggle.skipped;
        final songs = await _ref
            .read(playlistSongsSourceProvider)
            .songsOf(item.id);
        await manager.downloadPlaylist(item, songs);
      case _:
        return DownloadToggle.skipped;
    }
    return DownloadToggle.started;
  }
}

final downloadActionsProvider = Provider<DownloadActions>(DownloadActions.new);

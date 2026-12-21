import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_actions_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/library_actions_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';

enum KeepDownload { keep, remove }

const keepDownloadTitle = 'Keep the download?';

String keepDownloadMessage(String name) =>
    '"On opening" playlists change on every open, so their downloads '
    "can't be updated. You can keep the songs of \"$name\" "
    'that are on this device now, or remove them.';

String deleteSmartPlaylistMessage({required bool downloaded}) => downloaded
    ? 'Its rules and its downloads on this device are deleted. '
          'The songs stay in your library.'
    : 'Its rules are deleted. The songs stay in your library.';

const saveSmartAsPlaylistNote =
    'Saves the current songs as a normal playlist on your server. '
    'It does not change when this smart playlist updates.';

String? saveAsPlaylistFailure(SaveAsPlaylistResult result) => switch (result) {
  SaveAsPlaylistResult.saved => null,
  SaveAsPlaylistResult.empty => 'This playlist has no songs yet.',
  SaveAsPlaylistResult.failed => "Couldn't save the playlist to your server.",
};

Future<SmartPlaylist?> storedSmartPlaylist(
  WidgetRef ref,
  String playlistId,
) async {
  final notifier = ref.read(smartPlaylistsProvider.notifier);
  await notifier.restored;
  return notifier.byId(playlistId);
}

Future<bool> deleteSmartPlaylistAfter(
  WidgetRef ref,
  LibraryItem playlist, {
  required Future<bool> Function({required bool downloaded}) confirm,
}) async {
  final downloaded = await ref
      .read(downloadActionsProvider)
      .isPlaylistDownloaded(playlist.id);
  if (!await confirm(downloaded: downloaded)) return false;
  if (downloaded) {
    await ref.read(downloadManagerProvider).deletePlaylist(playlist.id);
  }
  await ref.read(smartPlaylistsProvider.notifier).delete(playlist.id);
  await ref
      .read(playlistCoversProvider.notifier)
      .remove(playlist.id)
      .catchError((Object _) {});
  return true;
}

Future<bool> allowLiveRefresh(
  WidgetRef ref,
  SmartPlaylist playlist, {
  required Future<KeepDownload?> Function() ask,
}) async {
  final downloaded = await ref
      .read(downloadActionsProvider)
      .isPlaylistDownloaded(playlist.id);
  if (!downloaded) return true;
  switch (await ask()) {
    case null:
      return false;
    case KeepDownload.keep:
      return true;
    case KeepDownload.remove:
      await ref.read(downloadManagerProvider).deletePlaylist(playlist.id);
      return true;
  }
}

Future<SaveAsPlaylistResult> saveSmartAsServerPlaylist(
  WidgetRef ref,
  SmartPlaylist playlist,
  String name, {
  required bool isPublic,
}) => ref
    .read(libraryActionsProvider)
    .saveAsPlaylist(
      (id: playlist.id, name: playlist.name),
      name,
      isPublic: isPublic,
    );

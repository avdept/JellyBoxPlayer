import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_actions_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/library_actions_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';

enum KeepDownload { keep, remove }

String get keepDownloadTitle => S.current.keepTheDownloadQuestion;

String keepDownloadMessage(String name) =>
    S.current.keepOnOpeningDownloadNote(name);

String deleteSmartPlaylistMessage({required bool downloaded}) => downloaded
    ? S.current.deleteSmartPlaylistDownloadedNote
    : S.current.deleteSmartPlaylistNote;

String get saveSmartAsPlaylistNote => S.current.saveAsPlaylistNote;

String? saveAsPlaylistFailure(SaveAsPlaylistResult result) => switch (result) {
  SaveAsPlaylistResult.saved => null,
  SaveAsPlaylistResult.empty => S.current.playlistNoSongsYet,
  SaveAsPlaylistResult.failed => S.current.couldNotSavePlaylistToServer,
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

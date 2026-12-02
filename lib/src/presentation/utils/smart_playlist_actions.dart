import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/widgets/adaptive_dialog_action.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_editor.dart';

Future<SmartPlaylist?> editSmartPlaylist(
  BuildContext context,
  WidgetRef ref,
  String playlistId,
) async {
  final notifier = ref.read(smartPlaylistsProvider.notifier);
  await notifier.restored;
  final existing = notifier.byId(playlistId);
  if (existing == null || !context.mounted) return null;
  return showSmartPlaylistEditor(context, existing: existing);
}

Future<bool> deleteSmartPlaylist(
  BuildContext context,
  WidgetRef ref,
  LibraryItem playlist,
) async {
  final downloaded = await ref
      .read(downloadDatabaseProvider)
      .isPlaylistDownloaded(playlist.id);
  if (!context.mounted) return false;
  final confirmed = await showAppDialog<bool>(
    context,
    builder: (context) => AlertDialog.adaptive(
      title: Text('Delete "${playlist.name}"?'),
      content: Text(
        downloaded
            ? 'Its rules and its downloads on this device are deleted. '
                  'The songs stay in your library.'
            : 'Its rules are deleted. The songs stay in your library.',
      ),
      actions: [
        AdaptiveDialogAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        AdaptiveDialogAction(
          onPressed: () => Navigator.of(context).pop(true),
          isDestructiveAction: true,
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (!(confirmed ?? false)) return false;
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

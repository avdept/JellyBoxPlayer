import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/device_type.dart';
import 'package:jplayer/src/presentation/widgets/adaptive_dialog_action.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/save_as_playlist_form.dart';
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

Future<bool> confirmEveryTimeRefresh(
  BuildContext context,
  WidgetRef ref,
  SmartPlaylist playlist,
) async {
  final downloaded = await ref
      .read(downloadDatabaseProvider)
      .isPlaylistDownloaded(playlist.id);
  if (!downloaded) return true;
  if (!context.mounted) return false;
  const title = 'Keep the download?';
  final message =
      '"Every time" playlists change on every open, so their downloads '
      "can't be updated. You can keep the songs of \"${playlist.name}\" "
      'that are on this device now, or remove them.';
  final desktop = DeviceType.fromScreenSize(
    MediaQuery.sizeOf(context),
  ).isDesktop;
  final choice = !desktop
      ? await showFormModal<_KeepOrRemove>(
          context,
          builder: (_) => _KeepOrRemoveSheet(title: title, message: message),
        )
      : await showAppDialog<_KeepOrRemove>(
          context,
          builder: (context) =>
              Theme.of(context).platform == TargetPlatform.macOS
              ? CupertinoAlertDialog(
                  title: const Text(title),
                  content: Text(message),
                  actions: [
                    CupertinoDialogAction(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    CupertinoDialogAction(
                      onPressed: () =>
                          Navigator.of(context).pop(_KeepOrRemove.keep),
                      isDefaultAction: true,
                      child: const Text('Keep download'),
                    ),
                    CupertinoDialogAction(
                      onPressed: () =>
                          Navigator.of(context).pop(_KeepOrRemove.remove),
                      isDestructiveAction: true,
                      child: const Text('Remove download'),
                    ),
                  ],
                )
              : _KeepOrRemoveDialog(title: title, message: message),
        );
  switch (choice) {
    case null:
      return false;
    case _KeepOrRemove.keep:
      return true;
    case _KeepOrRemove.remove:
      await ref.read(downloadManagerProvider).deletePlaylist(playlist.id);
      return true;
  }
}

enum _KeepOrRemove { keep, remove }

class _KeepOrRemoveDialog extends StatelessWidget {
  const _KeepOrRemoveDialog({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final error = Theme.of(context).colorScheme.error;
    void pop([_KeepOrRemove? choice]) => Navigator.of(context).pop(choice);
    return AlertDialog(
      title: Text(title),
      content: SizedBox(width: width * 0.6 - 48, child: Text(message)),
      actions: [
        OverflowBar(
          spacing: 8,
          children: [
            TextButton(
              onPressed: pop,
              style: ModalFormActions.buttonStyle(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => pop(_KeepOrRemove.remove),
              style: ModalFormActions.buttonStyle(
                context,
              ).copyWith(foregroundColor: WidgetStatePropertyAll(error)),
              child: const Text('Remove download'),
            ),
            TextButton(
              onPressed: () => pop(_KeepOrRemove.keep),
              style: ModalFormActions.buttonStyle(context, primary: true),
              child: const Text('Keep download'),
            ),
          ],
        ),
      ],
    );
  }
}

class _KeepOrRemoveSheet extends StatelessWidget {
  const _KeepOrRemoveSheet({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    void pop([_KeepOrRemove? choice]) => Navigator.of(context).pop(choice);
    ButtonStyle style({bool primary = false}) =>
        ModalFormActions.buttonStyle(context, primary: primary).copyWith(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 12),
          ),
        );
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModalFormHeader(title),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.from(context).secondaryText,
            ),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => pop(_KeepOrRemove.keep),
            style: style(primary: true),
            child: const Text('Keep download'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => pop(_KeepOrRemove.remove),
            style: style().copyWith(
              foregroundColor: WidgetStatePropertyAll(error),
            ),
            child: const Text('Remove download'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: pop,
            style: style(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

Future<void> saveSmartAsPlaylist(
  BuildContext context,
  WidgetRef ref,
  String playlistId,
) async {
  final notifier = ref.read(smartPlaylistsProvider.notifier);
  await notifier.restored;
  final playlist = notifier.byId(playlistId);
  if (playlist == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final saved = await showFormModal<bool>(
    context,
    builder: (_) => SaveAsPlaylistForm(playlist: playlist),
  );
  if (saved ?? false) {
    messenger?.showSnackBar(
      SnackBar(content: Text('Saved "${playlist.name}" to your server')),
    );
  }
}

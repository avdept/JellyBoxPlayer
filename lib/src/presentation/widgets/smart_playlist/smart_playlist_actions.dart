import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/smart_playlist_actions.dart';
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
  final existing = await storedSmartPlaylist(ref, playlistId);
  if (existing == null || !context.mounted) return null;
  return showSmartPlaylistEditor(context, existing: existing);
}

Future<bool> deleteSmartPlaylist(
  BuildContext context,
  WidgetRef ref,
  LibraryItem playlist,
) async {
  return deleteSmartPlaylistAfter(
    ref,
    playlist,
    confirm: ({required downloaded}) async {
      if (!context.mounted) return false;
      final confirmed = await showAppDialog<bool>(
        context,
        builder: (context) => AlertDialog.adaptive(
          title: Text(S.current.deleteNameQuestion(playlist.name)),
          content: Text(deleteSmartPlaylistMessage(downloaded: downloaded)),
          actions: [
            AdaptiveDialogAction(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.current.cancel),
            ),
            AdaptiveDialogAction(
              onPressed: () => Navigator.of(context).pop(true),
              isDestructiveAction: true,
              child: Text(S.current.delete),
            ),
          ],
        ),
      );
      return confirmed ?? false;
    },
  );
}

Future<bool> confirmEveryTimeRefresh(
  BuildContext context,
  WidgetRef ref,
  SmartPlaylist playlist,
) async {
  final title = keepDownloadTitle;
  final message = keepDownloadMessage(playlist.name);
  return allowLiveRefresh(
    ref,
    playlist,
    ask: () async {
      if (!context.mounted) return null;
      final desktop = DeviceType.fromScreenSize(
        MediaQuery.sizeOf(context),
      ).isDesktop;
      return !desktop
          ? await showFormModal<KeepDownload>(
              context,
              builder: (_) =>
                  _KeepOrRemoveSheet(title: title, message: message),
            )
          : await showAppDialog<KeepDownload>(
              context,
              builder: (context) =>
                  Theme.of(context).platform == TargetPlatform.macOS
                  ? CupertinoAlertDialog(
                      title: Text(title),
                      content: Text(message),
                      actions: [
                        CupertinoDialogAction(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(S.current.cancel),
                        ),
                        CupertinoDialogAction(
                          onPressed: () =>
                              Navigator.of(context).pop(KeepDownload.keep),
                          isDefaultAction: true,
                          child: Text(S.current.keepDownload),
                        ),
                        CupertinoDialogAction(
                          onPressed: () =>
                              Navigator.of(context).pop(KeepDownload.remove),
                          isDestructiveAction: true,
                          child: Text(S.current.removeDownload),
                        ),
                      ],
                    )
                  : _KeepOrRemoveDialog(title: title, message: message),
            );
    },
  );
}

class _KeepOrRemoveDialog extends StatelessWidget {
  const _KeepOrRemoveDialog({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final error = Theme.of(context).colorScheme.error;
    void pop([KeepDownload? choice]) => Navigator.of(context).pop(choice);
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
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () => pop(KeepDownload.remove),
              style: ModalFormActions.buttonStyle(
                context,
              ).copyWith(foregroundColor: WidgetStatePropertyAll(error)),
              child: Text(S.of(context).removeDownload),
            ),
            TextButton(
              onPressed: () => pop(KeepDownload.keep),
              style: ModalFormActions.buttonStyle(context, primary: true),
              child: Text(S.of(context).keepDownload),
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
    void pop([KeepDownload? choice]) => Navigator.of(context).pop(choice);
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
            onPressed: () => pop(KeepDownload.keep),
            style: style(primary: true),
            child: Text(S.of(context).keepDownload),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => pop(KeepDownload.remove),
            style: style().copyWith(
              foregroundColor: WidgetStatePropertyAll(error),
            ),
            child: Text(S.of(context).removeDownload),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: pop,
            style: style(),
            child: Text(S.of(context).cancel),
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
  final playlist = await storedSmartPlaylist(ref, playlistId);
  if (playlist == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final saved = await showFormModal<bool>(
    context,
    builder: (_) => SaveAsPlaylistForm(playlist: playlist),
  );
  if (saved ?? false) {
    messenger?.showSnackBar(
      SnackBar(content: Text(S.current.savedNameToServer(playlist.name))),
    );
  }
}

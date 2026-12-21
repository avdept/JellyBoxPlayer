import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/collection_download.dart';
import 'package:jplayer/src/presentation/utils/bold_name_span.dart';
import 'package:jplayer/src/presentation/widgets/adaptive_dialog_action.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

class CollectionDownloadButtonKeys {
  const CollectionDownloadButtonKeys({
    required this.download,
    required this.delete,
    required this.confirmationDialog,
  });

  final Key download;
  final Key delete;
  final Key confirmationDialog;
}

class CollectionDownloadButton extends StatelessWidget {
  const CollectionDownloadButton({
    required this.item,
    required this.songs,
    this.canDownload = true,
    this.testKeys,
    super.key,
  });

  final LibraryItem item;
  final Future<List<LibraryItem>> Function() songs;
  final bool canDownload;
  final CollectionDownloadButtonKeys? testKeys;

  @override
  Widget build(BuildContext context) => CollectionDownload(
    item: item,
    songs: songs,
    canDownload: canDownload,
    confirmRemove: _confirmRemove,
    notifier: _snackBars,
    builder: _button,
  );

  Widget _button(BuildContext context, CollectionDownloadLook look) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    if (look.busy) {
      return HoverIconButton(
        key: testKeys?.delete,
        onPressed: look.onPressed,
        tooltip: S.of(context).stopDownload,
        icon: SizedBox.square(
          dimension: 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: look.progress,
                strokeWidth: 2,
                backgroundColor: onPrimary.withValues(alpha: 0.24),
              ),
              Icon(JPlayer.trash_2, size: 12, color: onPrimary),
            ],
          ),
        ),
      );
    }
    return HoverIconButton(
      key: look.downloaded ? testKeys?.delete : testKeys?.download,
      onPressed: look.onPressed,
      tooltip: !look.downloaded
          ? S.of(context).download
          : canDownload
          ? S.of(context).removeDownload
          : S.of(context).removeDownloadNotUpdated,
      icon: Icon(look.downloaded ? JPlayer.trash_2 : JPlayer.download),
    );
  }

  Future<bool?> _confirmRemove(BuildContext context, LibraryItem item) =>
      showAppDialog<bool>(
        context,
        builder: (context) => AlertDialog.adaptive(
          key: testKeys?.confirmationDialog,
          title: Text.rich(
            boldNameSpan(
              S.of(context).deleteDownloadedNameQuestion(item.name),
              item.name,
            ),
            textAlign: TextAlign.center,
          ),
          actions: [
            AdaptiveDialogAction(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.of(context).no),
            ),
            AdaptiveDialogAction(
              onPressed: () => Navigator.of(context).pop(true),
              isDestructiveAction: true,
              child: Text(S.of(context).yes),
            ),
          ],
        ),
      );

  static void Function(String message) _snackBars(BuildContext context) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    return (message) =>
        messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

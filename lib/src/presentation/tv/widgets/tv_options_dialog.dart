import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/shell/item_actions.dart';
import 'package:jplayer/src/presentation/tv/tv_tokens.dart';
import 'package:jplayer/src/presentation/tv/widgets/tv_focusable.dart';

const tvContextMenuEntries = <ContextMenuEntry>{
  ContextMenuEntry.play,
  ContextMenuEntry.finishedListening,
  ContextMenuEntry.playNext,
  ContextMenuEntry.addToQueue,
  ContextMenuEntry.like,
  ContextMenuEntry.goToAlbum,
};

const tvItemDialogs = ItemActionDialogs(notifier: _snackBars);

void Function(String message) _snackBars(BuildContext context) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  return (message) => messenger?.showSnackBar(SnackBar(content: Text(message)));
}

Future<void> showTvItemOptions(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item, {
  required ContextMenuScope scope,
  Future<void> Function(LibraryItem item)? onLike,
  bool finishedListening = false,
}) async {
  final actions = itemActions(
    context,
    ref,
    item,
    scope: scope,
    onLike: onLike,
    finishedListening: finishedListening,
    dialogs: tvItemDialogs,
  ).where((a) => tvContextMenuEntries.contains(a.entry) && a.run != null);
  if (actions.isEmpty) return;

  final chosen = await showDialog<ItemAction>(
    context: context,
    builder: (context) => TvOptionsDialog(
      title: item.name,
      subtitle: item.kind == ItemKind.album
          ? item.artistLine(ref.read(artistDisplayProvider))
          : item.artistLabel,
      actions: actions.toList(),
    ),
  );
  if (chosen != null) await chosen.run!();
}

class TvOptionsDialog extends StatelessWidget {
  const TvOptionsDialog({
    required this.title,
    required this.actions,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<ItemAction> actions;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TvTokens.caption,
                ),
              const SizedBox(height: 14),
              for (final (index, action) in actions.indexed)
                TvOptionRow(
                  icon: switch (action.icon) {
                    ItemGlyph(:final icon) => Icon(icon),
                    ItemSvg() => const Icon(Icons.explore_outlined),
                  },
                  label: Text(action.label),
                  autofocus: index == 0,
                  onSelect: () => Navigator.of(context).pop(action),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class TvOptionRow extends StatelessWidget {
  const TvOptionRow({
    required this.icon,
    required this.label,
    required this.onSelect,
    this.autofocus = false,
    this.trailing,
    super.key,
  });

  final Widget icon;
  final Widget label;
  final VoidCallback onSelect;
  final bool autofocus;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      onSelect: onSelect,
      autofocus: autofocus,
      scrollOnFocus: false,
      builder: (context, focused) {
        return AnimatedContainer(
          duration: TvTokens.focusDuration,
          curve: TvTokens.focusCurve,
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: focused ? TvTokens.listFocus(context) : Colors.transparent,
            borderRadius: TvTokens.cardRadius,
          ),
          child: IconTheme.merge(
            data: const IconThemeData(size: 20, color: Colors.white),
            child: Row(
              children: [
                icon,
                const SizedBox(width: 14),
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(fontSize: 15, color: Colors.white),
                    child: label,
                  ),
                ),
                if (trailing case final trailing?) ...[
                  const SizedBox(width: 14),
                  trailing,
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/downloaded_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/widgets/app_dropdown.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_actions.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_rule_rows.dart';

class SmartPlaylistBar extends ConsumerWidget {
  const SmartPlaylistBar({
    required this.playlistId,
    required this.snapshot,
    required this.refreshing,
    required this.onRefresh,
    super.key,
  });

  final String playlistId;
  final SmartSnapshot? snapshot;
  final bool refreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref.watch(smartPlaylistProvider(playlistId));
    if (playlist == null) return const SizedBox.shrink();
    final colors = AppColors.from(context);
    final secondary = TextStyle(fontSize: 13, color: colors.secondaryText);
    final snapshot = this.snapshot;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (snapshot != null) ...[
              Icon(Icons.schedule, size: 16, color: colors.secondaryText),
              Text(
                smartUpdatedLabel(snapshot.refreshedAt, now: DateTime.now()),
                style: secondary,
              ),
            ],
            AppDropdown<SmartRefresh>(
              value: playlist.refresh,
              entries: [
                for (final refresh in SmartRefresh.values)
                  AppDropdownEntry(
                    value: refresh,
                    label: smartRefreshLabel(refresh),
                  ),
              ],
              onChanged: (refresh) => unawaited(() async {
                if (refresh == playlist.refresh) return;
                if (refresh == SmartRefresh.live &&
                    !await confirmEveryTimeRefresh(context, ref, playlist)) {
                  return;
                }
                await ref
                    .read(smartPlaylistsProvider.notifier)
                    .edit(playlist.id, refresh: refresh);
              }()),
              buttonBuilder: (opened) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '· ${S.of(context).smartPlaylistUpdates(smartRefreshLabel(playlist.refresh).toLowerCase())}',
                      style: secondary,
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      size: 18,
                      color: colors.secondaryText,
                    ),
                  ],
                ),
              ),
            ),
            HoverIconButton(
              tooltip: S.of(context).refreshNow,
              style: smartCompactButton,
              onPressed: refreshing ? null : onRefresh,
              icon: refreshing
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
            ),
            HoverIconButton(
              tooltip: S.of(context).saveAsPlaylist,
              style: smartCompactButton,
              onPressed: () =>
                  unawaited(saveSmartAsPlaylist(context, ref, playlist.id)),
              icon: const Icon(Icons.playlist_add),
            ),
            HoverIconButton(
              tooltip: S.of(context).editRules,
              style: smartCompactButton,
              onPressed: () =>
                  unawaited(editSmartPlaylist(context, ref, playlist.id)),
              icon: const Icon(Icons.tune),
            ),
            HoverIconButton(
              tooltip: S.of(context).deleteSmartPlaylist,
              style: smartCompactButton,
              onPressed: () =>
                  unawaited(deleteSmartPlaylist(context, ref, playlist.item)),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        if (snapshot != null && snapshot.truncated)
          Text(
            S.of(context).smartRulesTruncatedNote,
            style: secondary,
          ),
        if (!playlist.downloadable)
          _FrozenDownloadNote(playlistId: playlist.id, style: secondary),
      ],
    );
  }
}

class _FrozenDownloadNote extends ConsumerWidget {
  const _FrozenDownloadNote({required this.playlistId, required this.style});

  final String playlistId;
  final TextStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final download = ref.watch(
      downloadedPlaylistsProvider.select(
        (downloads) => downloads.valueOrNull
            ?.where((download) => download.item.id == playlistId)
            .firstOrNull,
      ),
    );
    if (download == null) return const SizedBox.shrink();
    final date = DateFormat.MMMd().format(download.downloadDate);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          S.of(context).onOpeningDownloadFrozenNote(date),
          style: style,
        ),
        TextButton(
          onPressed: () => unawaited(
            ref.read(downloadManagerProvider).deletePlaylist(playlistId),
          ),
          child: Text(S.of(context).removeDownload),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/smart_playlist_actions.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/widgets/app_dropdown.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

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
    final playlist = ref.watch(
      smartPlaylistsProvider.select(
        (list) => list.firstWhereOrNull((p) => p.id == playlistId),
      ),
    );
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
            const Icon(Icons.auto_awesome, size: 16),
            if (snapshot != null)
              Text(
                smartUpdatedLabel(snapshot.refreshedAt, now: DateTime.now()),
                style: secondary,
              ),
            AppDropdown<SmartRefresh>(
              value: playlist.refresh,
              entries: [
                for (final refresh in SmartRefresh.values)
                  AppDropdownEntry(
                    value: refresh,
                    label: smartRefreshLabel(refresh),
                  ),
              ],
              onChanged: (refresh) => unawaited(
                ref
                    .read(smartPlaylistsProvider.notifier)
                    .edit(playlist.id, refresh: refresh),
              ),
              buttonBuilder: (opened) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '· Updates: ${smartRefreshLabel(playlist.refresh).toLowerCase()}',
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
              tooltip: 'Refresh now',
              style: _compact,
              onPressed: refreshing ? null : onRefresh,
              icon: refreshing
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
            ),
            HoverIconButton(
              tooltip: 'Edit rules',
              style: _compact,
              onPressed: () =>
                  unawaited(editSmartPlaylist(context, ref, playlist.id)),
              icon: const Icon(Icons.tune),
            ),
            HoverIconButton(
              tooltip: 'Delete smart playlist',
              style: _compact,
              onPressed: () =>
                  unawaited(deleteSmartPlaylist(context, ref, playlist.item)),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        if (snapshot != null && snapshot.truncated)
          Text(
            'These rules cover a large part of the library, so only part of '
            'it was checked. Narrow them in Edit rules.',
            style: secondary,
          ),
      ],
    );
  }
}

final ButtonStyle _compact = IconButton.styleFrom(
  visualDensity: VisualDensity.compact,
);

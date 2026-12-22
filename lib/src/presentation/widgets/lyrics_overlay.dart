import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/kit/synced_lyrics.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/loading_icon.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';

class LyricsLookupIndicator extends StatelessWidget {
  const LyricsLookupIndicator({required this.icon, super.key});

  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return LoadingIcon(
      icon: icon,
      spinner: SpinKitWave(
        size: (IconTheme.of(context).size ?? 24) * 0.5,
        itemCount: 4,
        color: Colors.red,
      ),
    );
  }
}

class LyricsView extends StatelessWidget {
  const LyricsView({
    this.padding = const EdgeInsets.symmetric(vertical: 24),
    this.color = Colors.white,
    super.key,
  });

  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => SyncedLyrics(
    padding: padding,
    color: color,
    loading: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Center(child: TextLinesShimmer(count: 7)),
    ),
  );
}

class LyricsOverlay extends ConsumerWidget {
  const LyricsOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVisible = ref.watch(lyricsShownProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: isVisible
          ? const _LyricsPanel(key: ValueKey(true))
          : const SizedBox.expand(key: ValueKey(false)),
    );
  }
}

class _LyricsPanel extends ConsumerWidget {
  const _LyricsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(barSongProvider);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: ColoredBox(
          color: Colors.black.withOpacity(0.45),
          child: SafeArea(
            child: Column(
              children: [
                _header(context, ref, song),
                const Expanded(
                  child: LyricsView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, WidgetRef ref, LibraryItem? song) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(32, 16, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  if (song?.artistLabel case final artist?
                      when artist.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 15,
                        height: 1.2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            HoverIconButton(
              onPressed: () {
                ref.read(lyricsVisibleProvider.notifier).state = false;
                ref
                    .read(appSettingsProvider.notifier)
                    .setEnabled(AppSetting.studioModeLyrics, value: true);
                ref.read(studioModeVisibleProvider.notifier).state = true;
              },
              color: Colors.white,
              iconSize: 24,
              tooltip: S.of(context).studioMode,
              icon: const Icon(Icons.fullscreen),
            ),
            HoverIconButton(
              onPressed: () =>
                  ref.read(lyricsVisibleProvider.notifier).state = false,
              color: Colors.white,
              iconSize: 24,
              tooltip: S.of(context).closeLyrics,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      );
}

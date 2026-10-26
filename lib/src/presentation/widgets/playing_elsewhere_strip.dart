import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/floating_panels.dart';
import 'package:jplayer/src/presentation/widgets/playback_target_picker.dart';

class PlayingElsewhereStrip extends ConsumerWidget {
  const PlayingElsewhereStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = DeviceType.fromScreenSize(
      MediaQuery.sizeOf(context),
    ).isDesktop;
    if (!isDesktop) return const SizedBox.shrink();

    final renderer = ref.watch(remoteRendererProvider);
    final shown = renderer != null;
    final theme = Theme.of(context);
    final colors = AppColors.from(context);

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: !shown
          ? const SizedBox(width: double.infinity)
          : PlaybackTargetMenuAnchor(
              builder: (open) => Material(
                color: colors.tint,
                borderRadius: FloatingPanels.enabled(context)
                    ? FloatingPanels.radiusOf(context).copyWith(
                        topLeft: Radius.zero,
                        topRight: Radius.zero,
                      )
                    : null,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  mouseCursor: WidgetStateMouseCursor.clickable,
                  onTap: open,
                  child: SizedBox(
                    height: 26,
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          Icons.speaker_group_outlined,
                          size: 16,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          S.of(context).playingOn(renderer.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/animated_cover_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/widgets/animated_cover_video.dart';
import 'package:jplayer/src/presentation/widgets/live_cover_menu.dart';
import 'package:just_audio_background/just_audio_background.dart';

class PlayerAnimatedCover extends ConsumerWidget {
  const PlayerAnimatedCover({
    required this.song,
    required this.setting,
    required this.child,
    this.enabled = true,
    super.key,
  });

  final MediaItem? song;
  final AppSetting setting;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = enabled
        ? ref
              .watch(
                playerAnimatedCoverProvider((
                  setting: setting,
                  artist: song?.artist,
                  album: song?.album,
                )),
              )
              .valueOrNull
        : null;
    final hidden = url != null && ref.watch(animatedCoverHiddenProvider(url));
    return LiveCoverMenuRegion(
      url: url,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          if (url != null && !hidden)
            LayoutBuilder(
              builder: (context, constraints) =>
                  AnimatedCoverVideo(url: url, maxWidth: constraints.maxWidth),
            ),
        ],
      ),
    );
  }
}

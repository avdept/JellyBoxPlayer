import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/song_quality_provider.dart';
import 'package:jplayer/src/presentation/shell/audio_quality.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';

class AudioQualityBadge extends StatelessWidget {
  const AudioQualityBadge({
    this.codec,
    this.bitRate,
    this.sampleRate,
    this.label,
    this.backgroundColor,
    this.textColor,
    this.fontSize = 10,
    super.key,
  });

  static String labelFor({String? codec, int? bitRate, int? sampleRate}) =>
      audioQualityLabel(codec: codec, bitRate: bitRate, sampleRate: sampleRate);

  final String? codec;
  final int? bitRate;
  final int? sampleRate;
  final String? label;
  final Color? backgroundColor;
  final Color? textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final label =
        this.label ??
        labelFor(codec: codec, bitRate: bitRate, sampleRate: sampleRate);

    if (label.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.from(context).subtle(0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: textColor,
          height: 1.2,
        ),
      ),
    );
  }
}

class NowPlayingQualityBadge extends ConsumerWidget {
  const NowPlayingQualityBadge({
    this.backgroundColor,
    this.textColor,
    this.fontSize = 10,
    super.key,
  });

  final Color? backgroundColor;
  final Color? textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(barSongProvider);
    if (song == null) return const SizedBox.shrink();
    final quality = ref.watch(songQualityProvider(song));
    return AudioQualityBadge(
      codec: quality?.codec,
      bitRate: quality?.bitRate,
      sampleRate: quality?.sampleRate,
      backgroundColor: backgroundColor,
      textColor: textColor,
      fontSize: fontSize,
    );
  }
}

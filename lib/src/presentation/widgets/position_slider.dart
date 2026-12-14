import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/seasonal_effects_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/smooth_position.dart';
import 'package:jplayer/src/presentation/widgets/snow_surface.dart';
import 'package:jplayer/src/presentation/widgets/snowman.dart';

class PositionSlider extends ConsumerStatefulWidget {
  const PositionSlider({super.key}) : _followsBar = false;

  const PositionSlider.bar({super.key}) : _followsBar = true;

  final bool _followsBar;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PositionSliderState();
}

class _PositionSliderState extends ConsumerState<PositionSlider> {
  // final _sliderKey = GlobalKey(debugLabel: 'slider');
  // bool isUserInteracting = false;
  // double? temporaryUserPosition;

  @override
  Widget build(BuildContext context) {
    final snowman = ref.watch(
      seasonalEffectProvider(SeasonalEffect.snowman),
    );
    if (widget._followsBar) {
      final progress = ref.watch(barProgressProvider);
      return Offstage(
        offstage: progress.stopped,
        child: SeekBar(
          duration: progress.duration,
          position: progress.position,
          bufferedPosition: progress.buffered,
          playing: ref.watch(barPlayingProvider),
          snowman: snowman,
          onChangeEnd: ref.read(barControlsProvider).seek,
        ),
      );
    }

    final playbackState = ref.watch(playbackProvider);

    return Offstage(
      offstage: playbackState.status == PlaybackStatus.stopped,
      child: SeekBar(
        duration: playbackState.totalDuration ?? Duration.zero,
        // Workaround for a bug where negative positions are passed which triggers an assert that stops the debugger
        // Tracked in #79
        position: playbackState.position >= Duration.zero
            ? playbackState.position
            : Duration.zero,
        bufferedPosition: playbackState.cacheProgress,
        playing: playbackState.status == PlaybackStatus.playing,
        snowman: snowman,
        onChangeEnd: (value) => ref.read(playbackProvider.notifier).seek(value),
      ),
    );
    // return GestureDetector(
    //   onHorizontalDragDown: (details) {
    //     final sliderWidth = _sliderKey.currentContext?.size?.width;
    //     if (sliderWidth == null) return;
    //   },
    //   onHorizontalDragUpdate: (details) {
    //     final sliderWidth = _sliderKey.currentContext?.size?.width;
    //     if (sliderWidth == null) return;
    //   },
    //   behavior: HitTestBehavior.opaque,
    //   child: Slider(
    //     key: _sliderKey,
    //     value: isUserInteracting
    //         ? temporaryUserPosition!
    //         : min(playbackState.position.inSeconds.toDouble(), playbackState.totalDuration?.inSeconds.toDouble() ?? 0),
    //     max: playbackState.totalDuration?.inSeconds.toDouble() ?? 0,
    //     onChangeEnd: (value) {
    //       setState(() {
    //         isUserInteracting = false;
    //         temporaryUserPosition = null;
    //       });
    //       print("Seek to: ${value.toInt()}");
    //       ref.read(playbackProvider.notifier).seek(Duration(seconds: value.toInt()));
    //     },
    //     onChanged: (value) => {
    //       setState(() {
    //         temporaryUserPosition = value;
    //       }),
    //     },
    //     onChangeStart: (value) => {
    //       setState(() {
    //         isUserInteracting = true;
    //         temporaryUserPosition = value;
    //       }),
    //     },
    //   ),
    // );
  }
}

class SeekBar extends StatefulWidget {
  const SeekBar({
    required this.duration,
    required this.position,
    required this.bufferedPosition,
    super.key,
    this.playing = false,
    this.snowman = false,
    this.onChanged,
    this.onChangeEnd,
  });
  final Duration duration;
  final Duration position;
  final Duration bufferedPosition;
  final bool playing;
  final bool snowman;
  final ValueChanged<Duration>? onChanged;
  final ValueChanged<Duration>? onChangeEnd;

  @override
  SeekBarState createState() => SeekBarState();
}

class SeekBarState extends State<SeekBar> {
  static const _hoverThumbRadius = 8.0;
  static const _snowmanSize = 28.0;

  double? _dragValue;
  double? _hoverX;
  double _thumbFraction = 0;
  double _width = 0;
  late SliderThemeData _sliderThemeData;
  final _hoverTooltip = OverlayPortalController();
  final _hoverLink = LayerLink();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _sliderThemeData = SliderTheme.of(context).copyWith(
      trackHeight: 2,
    );
  }

  double _trackThumb(double width, double value) {
    final total = widget.duration.inMilliseconds;
    _width = width;
    _thumbFraction = total <= 0 ? 0 : (value / total).clamp(0.0, 1.0);
    return value;
  }

  double get _trackInset {
    final overlay =
        (_sliderThemeData.overlayShape ?? const RoundSliderOverlayShape())
            .getPreferredSize(true, false)
            .width;
    const thumb = RoundSliderThumbShape(enabledThumbRadius: _hoverThumbRadius);
    return max(overlay, thumb.getPreferredSize(true, false).width) / 2;
  }

  void _onHover(PointerHoverEvent event) {
    setState(() => _hoverX = event.localPosition.dx);
    if (!_hoverTooltip.isShowing) _hoverTooltip.show();
  }

  void _onExit(PointerExitEvent _) {
    setState(() => _hoverX = null);
    if (_hoverTooltip.isShowing) _hoverTooltip.hide();
  }

  Rect _snowTrack(Size size) => Rect.fromLTWH(
    _trackInset,
    size.height / 2 - 1,
    max(0, size.width - _trackInset * 2),
    2,
  );

  double? _thumbX() => _width <= 0
      ? null
      : _trackInset + _thumbFraction * max(0, _width - _trackInset * 2);

  @override
  Widget build(BuildContext context) {
    return SnowSurface(
      area: _snowTrack,
      catchScale: 2,
      touchable: false,
      child: _bar(),
    );
  }

  Widget _bar() {
    return MouseRegion(
      onHover: _onHover,
      onExit: _onExit,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            SliderTheme(
              data: _sliderThemeData.copyWith(
                thumbShape: SliderComponentShape.noThumb,
                activeTrackColor: AppColors.from(context).trackBuffered,
                inactiveTrackColor: AppColors.from(context).track,
              ),
              child: ExcludeSemantics(
                child: Slider(
                  max: widget.duration.inMilliseconds.toDouble(),
                  value: min(
                    widget.bufferedPosition.inMilliseconds.toDouble(),
                    widget.duration.inMilliseconds.toDouble(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _dragValue = value;
                    });
                    if (widget.onChanged != null) {
                      widget.onChanged!(Duration(milliseconds: value.round()));
                    }
                  },
                  onChangeEnd: (value) {
                    if (widget.onChangeEnd != null) {
                      widget.onChangeEnd!(
                        Duration(milliseconds: value.round()),
                      );
                    }
                    _dragValue = null;
                  },
                ),
              ),
            ),
            SliderTheme(
              data: _sliderThemeData.copyWith(
                inactiveTrackColor: Colors.transparent,
                thumbShape: widget.snowman
                    ? SliderComponentShape.noThumb
                    : const RoundSliderThumbShape(
                        enabledThumbRadius: _hoverThumbRadius,
                      ),
              ),
              child: SmoothPosition(
                position: widget.position,
                duration: widget.duration,
                playing: widget.playing && _dragValue == null,
                builder: (context, position) => _withSnowman(
                  Slider(
                    max: widget.duration.inMilliseconds.toDouble(),
                    value: _trackThumb(
                      constraints.maxWidth,
                      min(
                        _dragValue ?? position.inMicroseconds / 1000,
                        widget.duration.inMilliseconds.toDouble(),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _dragValue = value;
                      });
                      if (widget.onChanged != null) {
                        widget.onChanged!(
                          Duration(milliseconds: value.round()),
                        );
                      }
                    },
                    onChangeEnd: (value) {
                      if (widget.onChangeEnd != null) {
                        widget.onChangeEnd!(
                          Duration(milliseconds: value.round()),
                        );
                      }
                      setState(() => _dragValue = null);
                    },
                  ),
                ),
              ),
            ),
            _hoverPreview(constraints.maxWidth),
          ],
        ),
      ),
    );
  }

  Widget _withSnowman(Widget slider) {
    if (!widget.snowman) return slider;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        slider,
        Positioned(
          left: (_thumbX() ?? 0) - _snowmanSize / 2,
          width: _snowmanSize,
          top: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(
                  0,
                  (0.5 - Snowman.baseLine) * _snowmanSize,
                ),
                child: const Snowman(size: _snowmanSize),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _hoverPreview(double width) {
    final hoverX = _hoverX;
    final durationMs = widget.duration.inMilliseconds;
    final inset = _trackInset;
    final trackWidth = width - inset * 2;
    final active = hoverX != null && durationMs > 0 && trackWidth > 0;

    final fraction = !active
        ? 0.0
        : _dragValue != null
        ? (_dragValue! / durationMs).clamp(0.0, 1.0)
        : ((hoverX - inset) / trackWidth).clamp(0.0, 1.0);
    final target = Duration(milliseconds: (durationMs * fraction).round());
    final colors = Theme.of(context).colorScheme;
    final thumbColor = _sliderThemeData.thumbColor ?? colors.primary;
    final showsGhost = active && _dragValue == null;

    return Positioned(
      left: inset + max(trackWidth, 0) * fraction - _hoverThumbRadius,
      width: _hoverThumbRadius * 2,
      top: 0,
      bottom: 0,
      child: IgnorePointer(
        child: Center(
          child: CompositedTransformTarget(
            link: _hoverLink,
            child: OverlayPortal(
              controller: _hoverTooltip,
              overlayChildBuilder: (context) => Align(
                alignment: Alignment.topLeft,
                child: CompositedTransformFollower(
                  link: _hoverLink,
                  targetAnchor: Alignment.topCenter,
                  followerAnchor: Alignment.bottomCenter,
                  offset: const Offset(0, -6),
                  child: IgnorePointer(
                    child: active
                        ? _HoverTimeBubble(label: formatPlaybackTime(target))
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              child: Container(
                width: _hoverThumbRadius * 2,
                height: _hoverThumbRadius * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: showsGhost
                      ? thumbColor.withValues(alpha: 0.45)
                      : Colors.transparent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Duration get _remaining => widget.duration - widget.position;
}

class _HoverTimeBubble extends StatelessWidget {
  const _HoverTimeBubble({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: Themes.tooltipDecoration(context),
    child: Padding(
      padding: Themes.tooltipPadding,
      child: Text(
        label,
        style: Themes.tooltipTextStyle(context).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
  );
}

import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/domain/providers/volume_provider.dart';
import 'package:jplayer/src/presentation/shell/device_volume.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

IconData volumeIcon(VolumeLoudness loudness) => switch (loudness) {
  VolumeLoudness.silent => Icons.volume_off_rounded,
  VolumeLoudness.low => Icons.volume_mute_rounded,
  VolumeLoudness.medium => Icons.volume_down_rounded,
  VolumeLoudness.high => Icons.volume_up_rounded,
};

const _buttonSize = 44.0;
const _sliderLength = 150.0;
const _sliderPadding = 14.0;
const _hideDelay = Duration(milliseconds: 150);
const _wheelSettleDelay = Duration(milliseconds: 100);
const _wheelLevelPerPixel = 0.0004;

class VolumeControl extends ConsumerStatefulWidget {
  const VolumeControl({this.size = _buttonSize, this.color, super.key});

  final double size;
  final Color? color;

  @override
  ConsumerState<VolumeControl> createState() => _VolumeControlState();
}

class _VolumeControlState extends ConsumerState<VolumeControl>
    with _VolumeLevel {
  final _portalController = OverlayPortalController();
  final _link = LayerLink();
  Timer? _hideTimer;
  Timer? _wheelTimer;
  bool _expanded = false;

  void _show() {
    _hideTimer?.cancel();
    if (_expanded) return;
    setState(() => _expanded = true);
    _portalController.show();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_hideDelay, () {
      if (!mounted || !_expanded) return;
      setState(() => _expanded = false);
      _portalController.hide();
    });
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final delta = -event.scrollDelta.dy * _wheelLevelPerPixel;
    if (delta == 0) return;
    _setLevel(_level + delta, settle: false);
    _wheelTimer?.cancel();
    _wheelTimer = Timer(_wheelSettleDelay, () {
      if (mounted) _setLevel(_level);
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _wheelTimer?.cancel();
    super.dispose();
  }

  Color _tint(ThemeData theme) => widget.color ?? theme.colorScheme.onPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final volume = _watchVolume();

    return OverlayPortal(
      controller: _portalController,
      overlayChildBuilder: (context) => Align(
        alignment: Alignment.topLeft,
        child: CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.bottomCenter,
          followerAnchor: Alignment.bottomCenter,
          child: _capsule(theme, volume),
        ),
      ),
      child: CompositedTransformTarget(
        link: _link,
        child: MouseRegion(
          onEnter: (_) => _show(),
          onExit: (_) => _scheduleHide(),
          child: Opacity(
            opacity: _expanded ? 0 : 1,
            child: _muteButton(_tint(theme), volume),
          ),
        ),
      ),
    );
  }

  Widget _capsule(ThemeData theme, VolumeState volume) => MouseRegion(
    onEnter: (_) => _show(),
    onExit: (_) => _scheduleHide(),
    child: Listener(
      onPointerSignal: _onPointerSignal,
      child: SizedBox(
        width: widget.size,
        height: _sliderLength + widget.size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.size / 2),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: ColoredBox(
              color: AppColors.from(context).scrim,
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: _sliderPadding),
                      child: _slider(AppColors.from(context).onScrim, volume),
                    ),
                  ),
                  _muteButton(AppColors.from(context).onScrim, volume),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _slider(Color tint, VolumeState volume) => RotatedBox(
    quarterTurns: 3,
    child: SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 4,
        activeTrackColor: tint,
        inactiveTrackColor: tint.withOpacity(0.25),
        thumbColor: tint,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
      ),
      child: Slider(
        value: volume.effectiveLevel,
        onChanged: (value) => _setLevel(value, settle: false),
        onChangeEnd: _setLevel,
      ),
    ),
  );

  Widget _muteButton(Color tint, VolumeState volume) => HoverIconButton(
    onPressed: _toggleMute,
    style: ButtonStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      minimumSize: WidgetStatePropertyAll(Size.square(widget.size)),
      maximumSize: WidgetStatePropertyAll(Size.square(widget.size)),
    ),
    color: tint,
    iconSize: widget.size * 0.55,
    icon: Icon(_iconFor(volume)),
  );
}

mixin _VolumeLevel<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  DeviceVolumeNotifier get _volume => ref.read(deviceVolumeProvider.notifier);

  double get _level => ref.read(deviceVolumeProvider).level;

  VolumeState _watchVolume() => ref.watch(deviceVolumeProvider);

  void _setLevel(double value, {bool settle = true}) =>
      unawaited(_volume.setLevel(value, settle: settle));

  void _toggleMute() => unawaited(_volume.toggleMute());

  IconData _iconFor(VolumeState volume) =>
      volumeIcon(volumeLoudness(volume.effectiveLevel));
}

class DeviceVolumeSlider extends StatelessWidget {
  const DeviceVolumeSlider({this.padding = EdgeInsets.zero, super.key});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = theme.colorScheme.primary;
    return DeviceVolume(
      builder: (context, volume) => Padding(
        padding: padding,
        child: Row(
          children: [
            HoverIconButton(
              onPressed: volume.onMute,
              tooltip: volume.silent
                  ? S.of(context).unmute
                  : S.of(context).mute,
              iconSize: 20,
              color: theme.colorScheme.onSurface,
              icon: Icon(volumeIcon(volume.loudness)),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: tint,
                  inactiveTrackColor: tint.withValues(alpha: 0.25),
                  thumbColor: tint,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 7,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
                  ),
                ),
                child: Slider(
                  value: volume.level,
                  onChanged: volume.onChanged,
                  onChangeEnd: volume.onChangeEnd,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

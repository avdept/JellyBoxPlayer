import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/active_output_provider.dart';
import 'package:jplayer/src/presentation/shell/device_volume.dart';
import 'package:jplayer/src/presentation/shell/play_on.dart';
import 'package:jplayer/src/presentation/themes/color_scheme_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/add_renderer_form.dart';
import 'package:jplayer/src/presentation/widgets/adaptive_dialog_action.dart';
import 'package:jplayer/src/presentation/widgets/anchored_dropdown.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/frosted_panel.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/jellybox_cloud_settings.dart';
import 'package:jplayer/src/presentation/widgets/marquee_text.dart';
import 'package:jplayer/src/presentation/widgets/volume_control.dart';

const _menuWidth = 320.0;
const _menuMaxHeight = 360.0;

class PlaybackTargetButton extends ConsumerStatefulWidget {
  const PlaybackTargetButton({
    super.key,
    this.size,
    this.color,
    this.activeColor,
    this.showsDeviceName = false,
  });

  final double? size;
  final Color? color;
  final Color? activeColor;
  final bool showsDeviceName;

  @override
  ConsumerState<PlaybackTargetButton> createState() =>
      _PlaybackTargetButtonState();
}

class PlaybackTargetMenuAnchor extends StatefulWidget {
  const PlaybackTargetMenuAnchor({required this.builder, super.key});

  final Widget Function(VoidCallback open) builder;

  @override
  State<PlaybackTargetMenuAnchor> createState() =>
      _PlaybackTargetMenuAnchorState();
}

class _PlaybackTargetMenuAnchorState extends State<PlaybackTargetMenuAnchor> {
  final _dropdown = AnchoredDropdownController();

  void _open() {
    final isDesktop = DeviceType.fromScreenSize(
      MediaQuery.sizeOf(context),
    ).isDesktop;
    if (isDesktop) {
      _dropdown.toggle();
    } else {
      unawaited(PlaybackTargetMenu.showSheet(context));
    }
  }

  @override
  Widget build(BuildContext context) => AnchoredDropdown(
    controller: _dropdown,
    direction: DropDirection.up,
    menuBuilder: (context) => PlaybackTargetMenu(onDone: _dropdown.close),
    child: widget.builder(_open),
  );
}

class _PlaybackTargetButtonState extends ConsumerState<PlaybackTargetButton> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = ref.watch(playbackTargetProvider);
    final casting = target.kind != PlaybackTargetKind.local;

    final idleColor = widget.color ?? theme.colorScheme.onPrimary;
    final activeColor =
        widget.activeColor ?? ref.watch<Color>(accentColorProvider);

    final box = widget.size;
    final glyph = box == null ? IconTheme.of(context).size ?? 24 : box * 0.55;

    final device = ref.watch(activeOutputProvider);

    return PlaybackTargetMenuAnchor(
      builder: (open) => widget.showsDeviceName && device != null
          ? _deviceName(
              theme,
              device.name,
              activeOutputIcon(device),
              activeColor,
              open,
            )
          : _icon(
              casting: casting,
              target: target,
              box: box,
              glyph: glyph,
              idleColor: idleColor,
              activeColor: activeColor,
              open: open,
            ),
    );
  }

  Widget _deviceName(
    ThemeData theme,
    String name,
    IconData icon,
    Color color,
    VoidCallback open,
  ) => Semantics(
    button: true,
    label: S.of(context).playingOnChooseDevice(name),
    child: InkWell(
      mouseCursor: WidgetStateMouseCursor.clickable,
      onTap: open,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: MarqueeText(
                  name,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _icon({
    required bool casting,
    required PlaybackTarget target,
    required double? box,
    required double glyph,
    required Color idleColor,
    required Color activeColor,
    required VoidCallback open,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      HoverIconButton(
        tooltip: casting
            ? S.of(context).playingOn(target.name)
            : S.of(context).playOnADevice,
        style: box == null
            ? null
            : ButtonStyle(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: WidgetStatePropertyAll(Size.square(box)),
                maximumSize: WidgetStatePropertyAll(Size.square(box)),
              ),
        iconSize: glyph,
        color: idleColor,
        selectedColor: activeColor,
        icon: const Icon(Icons.cast),
        selectedIcon: const Icon(Icons.cast_connected),
        isSelected: casting,
        onPressed: open,
      ),
      Positioned(
        top: 0,
        right: 0,
        child: IgnorePointer(
          child: _BetaBadge(
            scale: glyph / 24,
            background: activeColor,
            foreground: idleColor,
          ),
        ),
      ),
    ],
  );
}

class _BetaBadge extends StatelessWidget {
  const _BetaBadge({
    required this.scale,
    required this.background,
    required this.foreground,
  });

  final double scale;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final fontSize = 9 * scale;
    final letterSpacing = 0.4 * scale;
    final padding = 4 * scale;

    return Container(
      height: fontSize + 4 * scale,
      alignment: Alignment.center,
      padding: EdgeInsets.only(
        left: padding + letterSpacing / 2,
        right: padding,
        top: fontSize * 0.2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4 * scale),
      ),
      child: Text(
        S.of(context).betaBadge,
        textAlign: TextAlign.center,
        strutStyle: StrutStyle(
          fontSize: fontSize,
          height: 1,
          forceStrutHeight: true,
        ),
        style: TextStyle(
          fontSize: fontSize,
          height: 1,
          letterSpacing: letterSpacing,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
    );
  }
}

class PlaybackTargetMenu extends ConsumerWidget {
  const PlaybackTargetMenu({
    required this.onDone,
    this.inSheet = false,
    super.key,
  });

  final VoidCallback onDone;
  final bool inSheet;

  static Future<void> showSheet(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        builder: (sheetContext) => dismissOnEscape(
          sheetContext,
          PlaybackTargetMenu(
            inSheet: true,
            onDone: () => Navigator.of(sheetContext).pop(),
          ),
        ),
      );

  static Future<bool?> _confirmShare(BuildContext context, int count) =>
      showAppDialog<bool>(
        context,
        builder: (context) => _ShareDevicesDialog(count: count),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) => PlayOnHost(
    onDone: onDone,
    confirmShare: _confirmShare,
    connectCloud: connectJellyboxCloud,
    addRenderer: addRendererByAddress,
    builder: (context, model) => _frame(context, ref, model),
  );

  Widget _frame(BuildContext context, WidgetRef ref, PlayOnModel model) {
    final theme = Theme.of(context);
    final width = math.min(_menuWidth, MediaQuery.sizeOf(context).width - 24);
    final list = SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 8, right: 8),
            child: Row(
              children: [
                Text(S.of(context).playOn, style: theme.textTheme.titleSmall),
                const Spacer(),
                if (model.scanning)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  IconButton(
                    tooltip: S.of(context).scanAgain,
                    iconSize: 18,
                    icon: const Icon(Icons.refresh),
                    onPressed: model.onRescan,
                  ),
                IconButton(
                  tooltip: S.of(context).shareDeviceListWithDeveloper,
                  iconSize: 18,
                  icon: const Icon(Icons.upload),
                  onPressed: model.onShare,
                ),
              ],
            ),
          ),
          for (final entry in model.entries) _entry(context, entry),
        ],
      ),
    );

    final palette = ref.watch(artworkSchemeProvider).valueOrNull;

    if (inSheet) {
      return FrostedPanel(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            child: list,
          ),
        ),
      );
    }

    return Theme(
      data: palette == null ? theme : theme.copyWith(colorScheme: palette),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 32,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: FrostedPanel(
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width,
              minWidth: width,
              maxHeight: _menuMaxHeight,
            ),
            child: list,
          ),
        ),
      ),
    );
  }

  static Widget _entry(BuildContext context, PlayOnEntry entry) =>
      switch (entry) {
        PlayOnTarget() => _TargetTile(entry),
        PlayOnVolume() => const DeviceVolumeSlider(
          padding: EdgeInsets.only(left: 12, right: 16, bottom: 4),
        ),
        PlayOnSpeakerVolume(:final speakerId) => _SpeakerVolumeSlider(
          speakerId,
        ),
        PlayOnCaption(:final text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Text(text, style: Theme.of(context).textTheme.labelSmall),
        ),
        PlayOnGroup(:final highlighted, :final entries) => _ClusterCard(
          highlighted: highlighted,
          children: [for (final child in entries) _entry(context, child)],
        ),
        PlayOnEmpty(:final text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      };
}

class _TargetTile extends StatelessWidget {
  const _TargetTile(this.target);

  final PlayOnTarget target;

  @override
  Widget build(BuildContext context) {
    final PlayOnTarget(
      :icon,
      :badge,
      :image,
      :title,
      :subtitle,
      :selected,
      :busy,
    ) = target;
    final tap = target.onTap;
    final onTap = tap == null ? null : () => tap(context);
    final action = switch (target.action) {
      null => null,
      PlayOnAction(kind: PlayOnActionKind.join, :final onPressed) =>
        _TileAction.join(onPressed: onPressed),
      PlayOnAction(kind: PlayOnActionKind.leave, :final onPressed) =>
        _TileAction.leave(onPressed: onPressed),
      PlayOnAction(kind: PlayOnActionKind.forget, :final onPressed) =>
        _TileAction.forget(onPressed: onPressed),
    };
    final theme = Theme.of(context);
    final disabled = onTap == null && !busy;
    final tint = disabled
        ? theme.disabledColor
        : (selected ? theme.colorScheme.primary : null);

    final tile = ListTile(
      dense: true,
      enabled: !disabled,
      hoverColor: theme.colorScheme.onSurface.withValues(alpha: 0.06),
      leading: _TileIcon(icon: icon, image: image, badge: badge, tint: tint),
      title: Text(title, style: TextStyle(color: tint)),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
      trailing: busy
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : action ??
                (selected
                    ? Icon(
                        Icons.check,
                        size: 18,
                        color: theme.colorScheme.primary,
                      )
                    : null),
      onTap: onTap,
    );

    return Material(type: MaterialType.transparency, child: tile);
  }
}

class _TileAction extends StatelessWidget {
  _TileAction.join({required this.onPressed})
    : icon = Icons.add_circle_outline_rounded,
      tooltip = S.current.joinGroup;

  _TileAction.leave({required this.onPressed})
    : icon = Icons.remove_circle_outline_rounded,
      tooltip = S.current.leaveGroup;

  _TileAction.forget({required this.onPressed})
    : icon = Icons.delete_outline_rounded,
      tooltip = S.current.removeDevice;

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return HoverIconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: 20,
      color: Theme.of(context).colorScheme.onSurface,
      icon: Icon(icon),
    );
  }
}

class _ClusterCard extends StatelessWidget {
  const _ClusterCard({required this.children, required this.highlighted});

  final List<Widget> children;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = highlighted ? scheme.primary : scheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: tint.withValues(alpha: highlighted ? 0.06 : 0.04),
          border: Border.all(
            color: tint.withValues(alpha: highlighted ? 0.35 : 0.12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _SpeakerVolumeSlider extends StatelessWidget {
  const _SpeakerVolumeSlider(this.speakerId);

  final String speakerId;

  @override
  Widget build(BuildContext context) {
    final tint = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);
    return SpeakerVolume(
      speakerId: speakerId,
      builder: (context, volume) => Padding(
        padding: const EdgeInsets.only(left: 20, right: 16, bottom: 2),
        child: Row(
          children: [
            Icon(Icons.volume_down_rounded, size: 16, color: tint),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  activeTrackColor: tint,
                  inactiveTrackColor: tint.withValues(alpha: 0.25),
                  thumbColor: tint,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 5,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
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

class _TileIcon extends StatelessWidget {
  const _TileIcon({
    required this.icon,
    required this.badge,
    required this.tint,
    this.image,
  });

  final IconData icon;
  final IconData? badge;
  final Uri? image;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(icon, color: tint, size: 20);
    final picture = image;
    final glyph = picture == null
        ? fallback
        : SizedBox.square(
            dimension: 20,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface.withValues(
                  alpha: 0.14,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Image.network(
                  '$picture',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => fallback,
                ),
              ),
            ),
          );
    final mark = badge;
    if (mark == null) return glyph;

    return SizedBox.square(
      dimension: 20,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          glyph,
          Positioned(
            right: -4,
            bottom: -4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(1),
                child: Icon(mark, size: 11, color: tint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareDevicesDialog extends StatelessWidget {
  const _ShareDevicesDialog({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => AlertDialog.adaptive(
    title: Text(S.of(context).shareWhatJellyboxFound),
    content: Text(S.of(context).shareDevicesDialogBody(count)),
    actions: [
      AdaptiveDialogAction(
        onPressed: () => Navigator.pop(context, false),
        child: Text(S.of(context).notNow),
      ),
      AdaptiveDialogAction(
        onPressed: () => Navigator.pop(context, true),
        isDefaultAction: true,
        child: Text(S.of(context).share),
      ),
    ],
  );
}

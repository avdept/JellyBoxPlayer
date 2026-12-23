import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/library_actions_provider.dart';
import 'package:jplayer/src/presentation/shell/item_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/playlist_picker_sheet.dart';
import 'package:jplayer/src/presentation/widgets/rating_stars.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_actions.dart'
    as smart_actions;

export 'package:jplayer/src/presentation/shell/item_actions.dart'
    show
        ContextMenuEntry,
        ContextMenuScope,
        contextMenuEntries,
        contextMenuLayout,
        hasContextMenu;

class ContextMenuAction {
  const ContextMenuAction({
    required this.entry,
    required this.icon,
    required this.label,
    this.run,
    this.children = const [],
  });

  final ContextMenuEntry entry;
  final Widget icon;
  final Widget label;
  final Future<void> Function()? run;
  final List<ContextMenuAction> children;

  bool get isSubmenu => children.isNotEmpty;

  Widget get menuIcon =>
      Padding(padding: const EdgeInsetsDirectional.only(end: 4), child: icon);

  Widget toMenuItem(MenuController root) => isSubmenu
      ? _HoverSubmenu(action: this, root: root)
      : MenuItemButton(
          leadingIcon: menuIcon,
          onPressed: () {
            root.close();
            run?.call().ignore();
          },
          child: label,
        );

  ListTile toListTile(BuildContext context, {VoidCallback? onSelected}) =>
      ListTile(
        leading: icon,
        title: label,
        trailing: isSubmenu ? const Icon(Icons.chevron_right) : null,
        onTap: () {
          onSelected?.call();
          isSubmenu
              ? unawaited(showContextMenuSheet(context, actions: children))
              : run?.call().ignore();
        },
      );
}

class _HoverSubmenu extends StatefulWidget {
  const _HoverSubmenu({required this.action, required this.root});

  final ContextMenuAction action;
  final MenuController root;

  @override
  State<_HoverSubmenu> createState() => _HoverSubmenuState();
}

class _HoverSubmenuState extends State<_HoverSubmenu> {
  final _controller = MenuController();
  Timer? _closeTimer;
  var _openLeft = false;
  double _panelWidth = _menuMinWidth;

  void _handleHover(bool hovering) {
    _closeTimer?.cancel();
    if (hovering) return _measureSide();
    _closeTimer = Timer(_submenuCloseDelay, () {
      if (mounted && _controller.isOpen) _controller.close();
    });
  }

  void _measureSide() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final right = box.localToGlobal(Offset(box.size.width, 0)).dx;
    final openLeft = right + _panelWidth > MediaQuery.sizeOf(context).width;
    if (openLeft != _openLeft) setState(() => _openLeft = openLeft);
  }

  @override
  Widget build(BuildContext context) => SubmenuButton(
    controller: _controller,
    onHover: _handleHover,
    onOpen: _measureSide,
    leadingIcon: widget.action.menuIcon,
    trailingIcon: const Icon(Icons.arrow_right),
    menuStyle: _openLeft
        ? _submenuStyle.copyWith(alignment: AlignmentDirectional.topStart)
        : _submenuStyle,
    alignmentOffset: _openLeft ? Offset(-_panelWidth, 0) : null,
    menuChildren: [
      MouseRegion(
        onEnter: (_) => _handleHover(true),
        onExit: (_) => _handleHover(false),
        child: _ReportWidth(
          onWidth: (width) {
            if (mounted && width != _panelWidth) {
              setState(() => _panelWidth = width);
            }
          },
          child: _MenuColumn(
            actions: widget.action.children,
            root: widget.root,
          ),
        ),
      ),
    ],
    child: widget.action.label,
  );
}

class _ReportWidth extends SingleChildRenderObjectWidget {
  const _ReportWidth({required this.onWidth, required super.child});

  final ValueChanged<double> onWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportWidth(onWidth);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReportWidth renderObject,
  ) => renderObject.onWidth = onWidth;
}

class _RenderReportWidth extends RenderProxyBox {
  _RenderReportWidth(this.onWidth);

  ValueChanged<double> onWidth;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final width = size.width;
    if (width == _reported) return;
    _reported = width;
    WidgetsBinding.instance.addPostFrameCallback((_) => onWidth(width));
  }
}

class _MenuColumn extends StatelessWidget {
  const _MenuColumn({required this.actions, required this.root, this.header});

  final Widget? header;
  final List<ContextMenuAction> actions;
  final MenuController root;

  @override
  Widget build(BuildContext context) => MenuButtonTheme(
    data: MenuButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13),
        ),
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?header,
        for (final action in actions) action.toMenuItem(root),
      ],
    ),
  );
}

const classicItemDialogs = ItemActionDialogs(
  notifier: _snackBars,
  pickPlaylist: _pickPlaylist,
  editCover: showPlaylistCoverEditor,
  editSmartRules: _editSmartRules,
  saveSmartAsPlaylist: _saveSmartAsPlaylist,
  deleteSmartPlaylist: _deleteSmartPlaylist,
);

void Function(String message) _snackBars(BuildContext context) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  return (message) => messenger?.showSnackBar(SnackBar(content: Text(message)));
}

Future<LibraryItem?> _pickPlaylist(BuildContext context) => showPlaylistPicker(
  context,
  isDesktop: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)).isDesktop,
);

Future<void> _editSmartRules(
  BuildContext context,
  WidgetRef ref,
  LibraryItem playlist,
) => smart_actions.editSmartPlaylist(context, ref, playlist.id);

Future<void> _saveSmartAsPlaylist(
  BuildContext context,
  WidgetRef ref,
  LibraryItem playlist,
) => smart_actions.saveSmartAsPlaylist(context, ref, playlist.id);

Future<void> _deleteSmartPlaylist(
  BuildContext context,
  WidgetRef ref,
  LibraryItem playlist,
) => smart_actions.deleteSmartPlaylist(context, ref, playlist);

Widget itemActionIcon(ItemActionIcon icon) => switch (icon) {
  ItemGlyph(:final icon) => Icon(icon),
  ItemSvg(:final asset) => _SvgIcon(asset),
};

ContextMenuAction classicMenuAction(ItemAction action) => ContextMenuAction(
  entry: action.entry,
  icon: switch (action.liveLook) {
    final look? => Consumer(
      builder: (context, ref, _) => itemActionIcon(look(ref).icon),
    ),
    null => itemActionIcon(action.icon),
  },
  label: switch (action.liveLook) {
    final look? => Consumer(
      builder: (context, ref, _) => Text(look(ref).label),
    ),
    null => Text(action.label),
  },
  run: action.run,
  children: [for (final child in action.children) classicMenuAction(child)],
);

List<ContextMenuAction> contextMenuActions(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item, {
  required ContextMenuScope scope,
  Future<void> Function(LibraryItem item)? onLike,
  bool finishedListening = false,
}) => [
  for (final action in itemActions(
    context,
    ref,
    item,
    scope: scope,
    onLike: onLike,
    finishedListening: finishedListening,
    dialogs: classicItemDialogs,
  ))
    classicMenuAction(action),
];

const _menuMinWidth = 224.0;
const _menuDuration = Duration(milliseconds: 150);
const _submenuCloseDelay = Duration(milliseconds: 250);
const _submenuStyle = MenuStyle(
  minimumSize: WidgetStatePropertyAll(Size(_menuMinWidth, 0)),
  alignment: AlignmentDirectional.topEnd,
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
);

void showContextMenu(
  BuildContext context, {
  required Offset position,
  required List<ContextMenuAction> actions,
  Widget? header,
  VoidCallback? onClosed,
}) {
  if (actions.isEmpty) return;
  final overlay = Navigator.of(context).overlay!;
  final overlayBox = overlay.context.findRenderObject()! as RenderBox;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned.fill(
      child: _AnimatedMenu(
        actions: actions,
        header: header,
        openAt: overlayBox.globalToLocal(position),
        onClosed: () {
          entry.remove();
          onClosed?.call();
        },
        builder: (_, _, _) => const SizedBox.expand(),
      ),
    ),
  );
  overlay.insert(entry);
}

class _AnimatedMenu extends StatefulWidget {
  const _AnimatedMenu({
    required this.actions,
    required this.builder,
    this.header,
    this.openAt,
    this.onClosed,
  });

  final Widget? header;
  final List<ContextMenuAction> actions;
  final RawMenuAnchorChildBuilder builder;
  final Offset? openAt;
  final VoidCallback? onClosed;

  @override
  State<_AnimatedMenu> createState() => _AnimatedMenuState();
}

class _AnimatedMenuState extends State<_AnimatedMenu>
    with SingleTickerProviderStateMixin {
  final _controller = MenuController();
  late final _animation = AnimationController(
    vsync: this,
    duration: _menuDuration,
  );
  late final _curve = CurvedAnimation(
    parent: _animation,
    curve: Curves.easeOut,
  );

  @override
  void initState() {
    super.initState();
    if (widget.openAt case final position?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.open(position: position);
      });
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawMenuAnchor(
    controller: _controller,
    onOpenRequested: (_, showOverlay) {
      showOverlay();
      if (!_animation.status.isForwardOrCompleted) _animation.forward();
    },
    onCloseRequested: (hideOverlay) {
      if (!_animation.status.isForwardOrCompleted) return;
      unawaited(_animation.reverse().whenComplete(hideOverlay));
    },
    onClose: widget.onClosed,
    overlayBuilder: _buildPanel,
    builder: widget.builder,
  );

  Widget _buildPanel(BuildContext context, RawMenuOverlayInfo info) =>
      Positioned.fill(
        child: CustomSingleChildLayout(
          delegate: _MenuLayout(info.anchorRect, info.position),
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            consumeOutsideTaps: true,
            onTapOutside: (_) => _controller.close(),
            child: FocusScope(
              autofocus: true,
              child: FadeTransition(
                opacity: _curve,
                child: ScaleTransition(
                  scale: _curve,
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 3,
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(4),
                    clipBehavior: Clip.antiAlias,
                    child: IntrinsicWidth(
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: _menuMinWidth,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: _MenuColumn(
                          header: widget.header,
                          actions: widget.actions,
                          root: _controller,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout(this.anchorRect, this.position);

  final Rect anchorRect;
  final Offset? position;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final origin = position == null
        ? anchorRect.bottomLeft
        : anchorRect.topLeft + position!;
    final flip = position == null ? anchorRect.topRight : origin;
    final x = origin.dx + childSize.width > size.width
        ? flip.dx - childSize.width
        : origin.dx;
    final y = origin.dy + childSize.height > size.height
        ? flip.dy - childSize.height
        : origin.dy;
    return Offset(
      x.clamp(0, math.max(0, size.width - childSize.width)),
      y.clamp(0, math.max(0, size.height - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      anchorRect != oldDelegate.anchorRect || position != oldDelegate.position;
}

Future<void> showLongPressContextMenuSheet(
  BuildContext context, {
  required List<ContextMenuAction> actions,
  Widget? header,
}) {
  if (actions.isEmpty) return Future.value();
  HapticFeedback.mediumImpact().ignore();
  return showContextMenuSheet(context, actions: actions, header: header);
}

class ContextMenuRating extends ConsumerWidget {
  const ContextMenuRating({
    required this.item,
    this.onChanged,
    this.dense = false,
    super.key,
  });

  final LibraryItem item;
  final RatingChanged? onChanged;
  final bool dense;

  static Widget? of(
    WidgetRef ref,
    LibraryItem item, {
    RatingChanged? onChanged,
    bool dense = false,
  }) => canRateFromMenu(ref, item)
      ? ContextMenuRating(item: item, onChanged: onChanged, dense: dense)
      : null;

  Future<void> _rate(BuildContext context, WidgetRef ref, int rating) async {
    final notify = _snackBars(context);
    try {
      await rateItem(ref, item, rating);
    } on Object {
      notify(S.current.notAvailableOffline);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: dense
        ? const EdgeInsets.fromLTRB(12, 4, 12, 8)
        : const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).rate,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onPrimary.withValues(alpha: 0.6),
          ),
        ),
        SizedBox(height: dense ? 4 : 8),
        RatingStars(
          rating: shownRating(ref, item),
          size: dense ? 22 : 30,
          spacing: dense ? 4 : 8,
          onChanged: onChanged ?? (rating) => _rate(context, ref, rating),
        ),
      ],
    ),
  );
}

Future<void> showContextMenuSheet(
  BuildContext context, {
  required List<ContextMenuAction> actions,
  Widget? header,
}) async {
  if (actions.isEmpty) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    backgroundColor: AppColors.from(context).sheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (sheetContext) => dismissOnEscape(
      sheetContext,
      SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?header,
              for (final action in actions)
                action.toListTile(
                  context,
                  onSelected: () => Navigator.of(sheetContext).pop(),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ContextMenuButton extends StatelessWidget {
  const ContextMenuButton({
    required this.actionsBuilder,
    this.icon = Icons.more_vert,
    this.style,
    this.hoverColor,
    super.key,
  });

  final List<ContextMenuAction> Function(BuildContext context) actionsBuilder;
  final IconData icon;
  final ButtonStyle? style;
  final Color? hoverColor;

  @override
  Widget build(BuildContext context) {
    final isDesktop = DeviceType.fromScreenSize(
      MediaQuery.sizeOf(context),
    ).isDesktop;
    if (!isDesktop) {
      return HoverIconButton(
        icon: Icon(icon),
        tooltip: S.of(context).more,
        style: style,
        hoverColor: hoverColor,
        mutedHover: true,
        onPressed: () =>
            showContextMenuSheet(context, actions: actionsBuilder(context)),
      );
    }
    return _AnimatedMenu(
      actions: actionsBuilder(context),
      builder: (context, controller, _) => HoverIconButton(
        icon: Icon(icon),
        tooltip: S.of(context).more,
        style: style,
        hoverColor: hoverColor,
        mutedHover: true,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class _SvgIcon extends StatelessWidget {
  const _SvgIcon(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SvgPicture.asset(
      asset,
      width: theme.size,
      height: theme.size,
      colorFilter: ColorFilter.mode(theme.color!, BlendMode.srcIn),
    );
  }
}

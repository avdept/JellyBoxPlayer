import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

class ItemRowView extends ConsumerStatefulWidget {
  const ItemRowView({
    required this.item,
    this.onTap,
    this.onPlayPressed,
    this.optionsBuilder,
    this.edgePadding,
    this.subtitle,
    this.coverBuilder,
    super.key,
  });

  final LibraryItem item;
  final void Function(LibraryItem)? onTap;
  final Future<void> Function(LibraryItem)? onPlayPressed;
  final List<ContextMenuAction> Function(BuildContext)? optionsBuilder;
  final double? edgePadding;
  final String? subtitle;
  final Widget Function(bool hovered)? coverBuilder;

  static double extentOf(DeviceType device) =>
      (device.isMobile ? 46.0 : 56.0) + 16;

  @override
  ConsumerState<ItemRowView> createState() => _ItemRowViewState();
}

class _ItemRowViewState extends ConsumerState<ItemRowView> {
  var _isPlayLoading = false;
  var _hovered = false;

  LibraryItem get item => widget.item;

  Future<void> _onPlayPressed() async {
    final onPlayPressed = widget.onPlayPressed;
    if (onPlayPressed == null || _isPlayLoading) return;
    final toggled = toggleQueueSource(ref, item.id);
    if (toggled != null) return toggled;
    setState(() => _isPlayLoading = true);
    try {
      await onPlayPressed(item);
    } finally {
      if (mounted) setState(() => _isPlayLoading = false);
    }
  }

  String? get _subtitle =>
      widget.subtitle ??
      (item.kind == ItemKind.album
          ? item.artistLine(ref.watch(artistDisplayProvider))
          : null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deviceType = getDeviceType(MediaQuery.sizeOf(context));
    final isMobile = deviceType == DeviceScreenType.mobile;
    final isTablet = deviceType == DeviceScreenType.tablet;
    final isDesktop = deviceType == DeviceScreenType.desktop;
    final imageSize = isMobile ? 46.0 : 56.0;
    final horizontal = widget.edgePadding ?? 0;
    final subtitle = _subtitle;
    final isRound = item.kind == ItemKind.artist;

    final row = GestureDetector(
      onLongPress: (!isDesktop && widget.optionsBuilder != null)
          ? () => showLongPressContextMenuSheet(
              context,
              actions: widget.optionsBuilder!(context),
              header: ContextMenuRating.of(ref, item),
            )
          : null,
      onSecondaryTapUp: widget.optionsBuilder != null
          ? (details) => showContextMenu(
              context,
              position: details.globalPosition,
              actions: widget.optionsBuilder!(context),
              header: ContextMenuRating.of(ref, item, dense: true),
            )
          : null,
      child: SimpleListTile(
        onTap: widget.onTap != null ? () => widget.onTap!(item) : null,
        hoverColor: theme.colorScheme.onPrimary.withValues(alpha: 0.06),
        padding: EdgeInsets.fromLTRB(
          horizontal,
          8,
          widget.optionsBuilder != null ? 4 : horizontal,
          8,
        ),
        leading: switch (widget.coverBuilder) {
          final builder? => SizedBox.square(
            dimension: imageSize,
            child: builder(_hovered),
          ),
          null => Stack(
            children: [
              NowPlayingGlow(
                item: item,
                borderRadius: BorderRadius.circular(
                  isRound ? imageSize / 2 : 6,
                ),
                blurRadius: 14,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    isRound ? imageSize / 2 : 6,
                  ),
                  child: Image(
                    image: ref
                        .watch(imageServiceProvider)
                        .itemImage(
                          item,
                          size: ImageService.displaySize(context, imageSize),
                        ),
                    width: imageSize,
                    height: imageSize,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      Images.album,
                      width: imageSize,
                      height: imageSize,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 3,
                left: 3,
                child: DownloadBadgeIcon(item: item, size: 16),
              ),
            ],
          ),
        },
        leadingToTitle: isMobile ? 12 : 16,
        title: Text(
          item.name,
          style: TextStyle(
            fontSize: isTablet ? 18 : 14,
            fontWeight: FontWeight.w600,
            height: 1.2,
            overflow: TextOverflow.ellipsis,
          ),
          maxLines: 1,
        ),
        subtitle: (subtitle != null && subtitle.isNotEmpty)
            ? Text(
                subtitle,
                maxLines: 1,
                style: TextStyle(
                  fontSize: isTablet ? 16 : 12,
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                  color: theme.colorScheme.onPrimary.withValues(alpha: 0.6),
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : null,
        trailing: Wrap(
          spacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (widget.onPlayPressed != null)
              CirclePlayButton(
                size: isMobile ? 36 : 40,
                isLoading: _isPlayLoading,
                isPlaying: switch (ref.watch(queueSourceStatus(item.id))) {
                  PlaybackStatus.playing || PlaybackStatus.buffering => true,
                  _ => false,
                },
                onPressed: _onPlayPressed,
              ),
            if (widget.optionsBuilder case final builder?)
              ContextMenuButton(
                actionsBuilder: builder,
                icon: Icons.more_horiz,
              ),
          ],
        ),
      ),
    );
    if (widget.coverBuilder == null) return row;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: row,
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/widgets/item_row_view.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/album_view.dart';
import 'package:jplayer/src/presentation/widgets/catalog_actions.dart';
import 'package:jplayer/src/presentation/widgets/catalog_source_badge.dart';
import 'package:optional_features/catalog.dart';

class CatalogAlbumCard extends StatefulWidget {
  const CatalogAlbumCard({
    required this.album,
    this.onTap,
    this.subtitle,
    this.muted = false,
    super.key,
  });

  final CatalogAlbum album;
  final VoidCallback? onTap;
  final String? subtitle;
  final bool muted;

  @override
  State<CatalogAlbumCard> createState() => _CatalogAlbumCardState();
}

class _CatalogAlbumCardState extends State<CatalogAlbumCard> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) {
    final subtitle =
        widget.subtitle ?? widget.album.releaseDate?.year.toString() ?? '';
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.04 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: CatalogContextMenuRegion(
          target: LidarrAlbumTarget(widget.album),
          onTap: widget.onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AlbumView.coverTextSpacing,
            children: [
              Flexible(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: CatalogAlbumCover(
                    album: widget.album,
                    muted: widget.muted,
                    hovered: _hovered,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.album.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.2,
                      color: AppColors.from(context).secondaryText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CatalogAlbumCover extends StatelessWidget {
  const CatalogAlbumCover({
    required this.album,
    this.muted = false,
    this.hovered = false,
    this.radius = 12,
    this.badgeSize = 24,
    this.badgeInset = 8,
    super.key,
  });

  final CatalogAlbum album;
  final bool muted;
  final bool hovered;
  final double radius;
  final double badgeSize;
  final double badgeInset;

  static const _identity = <double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  static const _greyscale = <double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) => muted ? _mutedCover() : _cover();

  Widget _cover() {
    final cover = album.coverUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: cover == null
          ? Image.asset(Images.album, fit: BoxFit.cover)
          : Image(
              image: CachedNetworkImageProvider(cover),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Image.asset(Images.album, fit: BoxFit.cover),
            ),
    );
  }

  Widget _mutedCover() => Stack(
    fit: StackFit.expand,
    children: [
      TweenAnimationBuilder<double>(
        tween: Tween(end: hovered ? 1 : 0),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: _cover(),
        builder: (context, colour, child) => ColorFiltered(
          colorFilter: ColorFilter.matrix([
            for (var i = 0; i < _identity.length; i++)
              _greyscale[i] + (_identity[i] - _greyscale[i]) * colour,
          ]),
          child: child,
        ),
      ),
      Positioned(
        top: badgeInset,
        right: badgeInset,
        child: CatalogSourceBadge(source: album.source, size: badgeSize),
      ),
    ],
  );
}

String _releaseTypeLabel(CatalogReleaseType type) => switch (type) {
  CatalogReleaseType.album => S.current.album,
  CatalogReleaseType.ep => 'EP',
  CatalogReleaseType.single => S.current.releaseTypeSingle,
  CatalogReleaseType.compilation => S.current.releaseTypeCompilation,
};

ItemRowView catalogAlbumRow(
  WidgetRef ref,
  CatalogAlbum album, {
  required double edgePadding,
  required VoidCallback onTap,
  bool muted = false,
}) => ItemRowView(
  key: ValueKey('${album.source}:${album.id}'),
  item: LibraryItem(
    id: '${album.source}:${album.id}',
    name: album.title,
    kind: ItemKind.album,
  ),
  subtitle: [
    _releaseTypeLabel(album.releaseType),
    ?album.releaseDate?.year.toString(),
  ].join(' · '),
  edgePadding: edgePadding,
  onTap: (_) => onTap(),
  optionsBuilder: ref.watch(lidarrAddVisibleProvider)
      ? (context) => catalogItemActions(context, LidarrAlbumTarget(album))
      : null,
  coverBuilder: (hovered) => CatalogAlbumCover(
    album: album,
    muted: muted,
    hovered: hovered,
    radius: 6,
    badgeSize: 14,
    badgeInset: 3,
  ),
);

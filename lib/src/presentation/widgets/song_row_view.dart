import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/marquee_text.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

class SongRowViewKeys {
  const SongRowViewKeys({
    required this.downloadedIcon,
    required this.downloadProgressIndicator,
  });

  final Key downloadedIcon;
  final Key downloadProgressIndicator;
}

class SongRowView extends ConsumerWidget {
  const SongRowView({
    required this.song,
    this.isPlaying = false,
    this.onTap,
    this.onLikePressed,
    this.onRatingChanged,
    this.optionsBuilder,
    this.position,
    this.showCover,
    this.showAlbum = false,
    this.secondaryTextColor,
    this.playingColor,
    this.trailing,
    this.edgePadding,
    this.testKeys,
    super.key,
  });

  final LibraryItem song;
  final bool isPlaying;
  final Color? playingColor;
  final void Function(LibraryItem)? onTap;
  final void Function(LibraryItem)? onLikePressed;
  final FutureOr<void> Function(LibraryItem, int)? onRatingChanged;
  final List<ContextMenuAction> Function(BuildContext)? optionsBuilder;

  final int? position;

  final bool? showCover;

  final bool showAlbum;

  final Color? secondaryTextColor;

  final Widget? trailing;

  final double? edgePadding;

  final SongRowViewKeys? testKeys;

  static const double numberedHeight = 64;

  String get formattedDuration {
    final duration = song.duration;
    final negativeSign = duration.isNegative ? '-' : '';
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60).abs());
    final twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60).abs());
    return '$negativeSign${duration.inHours > 0 ? '${twoDigits(duration.inHours)}:' : ''}$twoDigitMinutes:$twoDigitSeconds';
  }

  String get subtitleLabel {
    if (!showAlbum) return song.artistLabel;
    final album = song.albumName?.trim() ?? '';
    final year = song.productionYear;
    return [
      song.artistLabel,
      if (album.isNotEmpty) album,
      if (year != null && year > 0) year.toString(),
    ].where((part) => part.isNotEmpty).join(' · ');
  }

  ImageProvider _coverImage(BuildContext context, WidgetRef ref, double side) =>
      ref
          .read(imageServiceProvider)
          .itemImage(song, size: ImageService.displaySize(context, side));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final deviceType = getDeviceType(MediaQuery.sizeOf(context));
    final isMobile = deviceType == DeviceScreenType.mobile;
    final isTablet = deviceType == DeviceScreenType.tablet;
    final isDesktop = deviceType == DeviceScreenType.desktop;
    final imageSize = isMobile || position != null ? 46.0 : 56.0;
    final horizontal = edgePadding ?? 0;
    final isDownloaded = ref
        .watch(isSongDownloadedProvider(song.id))
        .valueOrNull;
    final currentTask = ref.watch(songDownloadTaskProvider(song.id));
    final quality = ref.watch(settingProvider(AppSetting.qualityBadgesShown))
        ? ref.watch(songQualityProvider(song))
        : null;
    final secondaryColor =
        secondaryTextColor ?? theme.colorScheme.onPrimary.withOpacity(0.6);
    final isCached = ref.watch(
      forwardCacheProvider.select((ids) => ids.contains(song.id)),
    );
    final ratingsSupported = ref.watch(ratingsEnabledProvider);
    final canRate = isDesktop && onRatingChanged != null;
    final showRating =
        ratingsSupported && (canRate || song.userData.rating > 0);
    final cover = showCover ?? position == null;

    Widget coverImage() => ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image(
        image: _coverImage(context, ref, imageSize),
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
    );

    Widget positionText() => Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 18),
        child: Text('$position', textAlign: TextAlign.end),
      ),
    );

    Widget? ratingHeader({required bool dense}) =>
        ratingsSupported && onRatingChanged != null
        ? ContextMenuRating(
            item: song,
            dense: dense,
            onChanged: (rating) => onRatingChanged!(song, rating),
          )
        : null;

    return GestureDetector(
      onLongPress: (!isDesktop && optionsBuilder != null)
          ? () => showLongPressContextMenuSheet(
              context,
              actions: optionsBuilder!(context),
              header: ratingHeader(dense: false),
            )
          : null,
      onSecondaryTapUp: optionsBuilder != null
          ? (details) => showContextMenu(
              context,
              position: details.globalPosition,
              actions: optionsBuilder!(context),
              header: ratingHeader(dense: true),
            )
          : null,
      child: SimpleListTile(
        onTap: onTap != null ? () => onTap!(song) : null,
        hoverColor: theme.colorScheme.onPrimary.withOpacity(0.06),
        backgroundColor: isPlaying
            ? playingColor ??
                  theme.bottomSheetTheme.backgroundColor?.withOpacity(0.75)
            : Colors.transparent,
        padding: EdgeInsets.fromLTRB(
          horizontal,
          8,
          optionsBuilder != null ? 4 : horizontal,
          8,
        ),
        leading: switch ((position != null, cover)) {
          (true, true) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [positionText(), coverImage()],
          ),
          (true, false) => positionText(),
          (false, true) => coverImage(),
          (false, false) => null,
        },
        leadingToTitle: isMobile ? 12 : 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: isMobile
                  ? MarqueeText(
                      song.name,
                      bounce: true,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    )
                  : Text(
                      song.name,
                      style: TextStyle(
                        fontSize: isTablet ? 18 : 14,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      maxLines: 1,
                    ),
            ),
            if (showRating) ...[
              const SizedBox(width: 8),
              RatingStars(
                rating: song.userData.rating,
                size: isDesktop ? 14 : 12,
                emptyColor: theme.colorScheme.onPrimary.withValues(alpha: 0.3),
                onChanged: canRate
                    ? (rating) => onRatingChanged!(song, rating)
                    : null,
              ),
            ],
            if (isCached) ...[
              const SizedBox(width: 6),
              _CachedBadge(size: isTablet ? 15 : 13),
            ],
          ],
        ),
        subtitle: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                subtitleLabel,
                maxLines: 1,
                style: TextStyle(
                  fontSize: isTablet ? 16 : 12,
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                  color: secondaryColor,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (quality != null) ...[
              const SizedBox(width: 6),
              AudioQualityBadge(
                codec: quality.codec,
                bitRate: quality.bitRate,
                fontSize: isTablet ? 11 : 9,
                textColor:
                    secondaryTextColor ??
                    theme.colorScheme.onPrimary.withOpacity(0.7),
              ),
            ],
          ],
        ),
        trailing: Wrap(
          spacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              formattedDuration,
              style: TextStyle(
                fontSize: isTablet ? 14 : 12,
                color: secondaryColor,
              ),
            ),
            if (currentTask != null)
              ValueListenableBuilder<DownloadStatus>(
                valueListenable: currentTask.status,
                builder: (context, status, _) {
                  if ((isDownloaded ?? false) ||
                      status == DownloadStatus.completed) {
                    return DownloadedIcon(
                      key: testKeys?.downloadedIcon,
                      size: isTablet ? 22 : 20,
                    );
                  }
                  if (!currentTask.isDownloadingNow) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: SizedBox.square(
                      dimension: 16,
                      child: ValueListenableBuilder<double?>(
                        valueListenable: currentTask.progress,
                        builder: (context, progress, _) =>
                            CircularProgressIndicator(
                              key: testKeys?.downloadProgressIndicator,
                              value: progress,
                              backgroundColor: theme.colorScheme.onPrimary
                                  .withValues(alpha: 0.24),
                              strokeWidth: 2,
                            ),
                      ),
                    ),
                  );
                },
              )
            else if (isDownloaded ?? false)
              DownloadedIcon(
                key: testKeys?.downloadedIcon,
                size: isTablet ? 22 : 20,
              ),
            if (isDesktop)
              HoverIconButton(
                onPressed: onLikePressed != null
                    ? () => onLikePressed!(song)
                    : null,
                icon: const Icon(CupertinoIcons.heart),
                color: theme.colorScheme.onPrimary,
                mutedHover: true,
                selectedIcon: const Icon(CupertinoIcons.heart_fill),
                isSelected: song.userData.isFavorite,
              ),
            if (optionsBuilder != null)
              ContextMenuButton(actionsBuilder: optionsBuilder!),
            if (trailing case final trailing?) trailing,
          ],
        ),
      ),
    );
  }
}

class _CachedBadge extends StatefulWidget {
  const _CachedBadge({required this.size});

  final double size;

  @override
  State<_CachedBadge> createState() => _CachedBadgeState();
}

class _CachedBadgeState extends State<_CachedBadge> {
  var _isHovered = false;

  void _setHovered(bool value) {
    if (_isHovered == value) return;
    setState(() => _isHovered = value);
  }

  @override
  Widget build(BuildContext context) => Tooltip(
    message: S.of(context).cachedTrack,
    child: MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: AnimatedOpacity(
        opacity: _isHovered ? 1 : 0.65,
        duration: const Duration(milliseconds: 120),
        child: Icon(
          Icons.cloud_done_outlined,
          size: widget.size,
          color: AppColors.from(context).muted,
        ),
      ),
    ),
  );
}

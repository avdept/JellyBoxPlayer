import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/shell/album_data.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/themes/color_scheme_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

mixin AlbumPageState<T extends ConsumerStatefulWidget> on AlbumData<T> {
  AlbumPageKeys? get testKeys;
  double get edgePadding;
  double get navTitleFontSize;
  double get discHeaderFontSize;
  double get sectionTitleFontSize;
  Color? get playingRowColor => null;

  final GlobalKey titleKey = GlobalKey(debugLabel: 'title');
  final ScrollController scrollController = ScrollController();
  bool descriptionExpanded = false;
  late ThemeData theme;
  late DeviceType device;

  @override
  void notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void onPlayingSongChanged() {
    ref.read(imageSchemeProvider.notifier).state = imageService.itemImage(
      album,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void showOfflineSnackBar() => notify(S.of(context).notAvailableOffline);

  List<Widget> contentSlivers() => [
    if (songs.isEmpty)
      SliverToBoxAdapter(child: _songsPlaceholder())
    else
      ..._songSlivers(),
    ..._descriptionSlivers(),
    ..._moreFromArtistSlivers(),
    ..._suggestedAlbumsSlivers(),
  ];

  List<Widget> _songSlivers() {
    final sections = discSections(songs);
    final showHeaders = sections.length > 1;
    return [
      for (final section in sections) ...[
        if (showHeaders) SliverToBoxAdapter(child: _discHeader(section)),
        SliverList.builder(
          itemBuilder: (context, index) => ValueListenableBuilder(
            valueListenable: playingSongId,
            builder: (context, songId, other) {
              final song = section.songs[index];
              return SongRowView(
                song: song,
                isPlaying: song.id == songId,
                onTap: (song) => ref
                    .read(playbackProvider.notifier)
                    .play(song, songs, album, sourceId: album.id),
                position: index + 1,
                edgePadding: edgePadding,
                playingColor: playingRowColor,
                onLikePressed: onSongLikePressed,
                onRatingChanged: onSongRated,
                optionsBuilder: (context) => contextMenuActions(
                  context,
                  ref,
                  song,
                  scope: ContextMenuScope.albumPage,
                  onLike: onSongLikePressed,
                ),
              );
            },
          ),
          itemCount: section.songs.length,
        ),
      ],
    ];
  }

  Widget _discHeader(DiscSection section) {
    final coverArt = section.coverArt;
    final headerColor = theme.colorScheme.onPrimary.withValues(alpha: 0.8);
    return DiscHeader(
      title:
          section.title ??
          (section.discNumber != null
              ? S.of(context).discNumber(section.discNumber!)
              : S.of(context).other),
      fontSize: discHeaderFontSize,
      edgePadding: edgePadding,
      leading: coverArt != null && coverArt != album.images.primary
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image(
                image: _discCoverImage(coverArt),
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            )
          : null,
      trailing: HoverIconButton(
        icon: const Icon(Icons.play_arrow_outlined),
        tooltip: S.of(context).playDisc,
        color: headerColor,
        onPressed: () => _playDisc(section),
      ),
    );
  }

  ImageProvider _discCoverImage(String coverArt) => imageService.itemImage(
    LibraryItem(
      id: coverArt,
      name: '',
      kind: ItemKind.album,
      images: ImageRefs(primary: coverArt),
    ),
    size: 64,
  );

  Future<void> _playDisc(DiscSection section) async {
    final first = section.songs.firstOrNull;
    if (first == null) return;
    await ref
        .read(playbackProvider.notifier)
        .play(first, section.songs, album, sourceId: album.id);
  }

  Widget _songsPlaceholder() {
    if (isLoadingSongs) {
      return SongRowsShimmer(
        device: device,
        count: 6,
        edgePadding: edgePadding,
      );
    }

    if (!loadFailed && !ref.watch(isOfflineProvider)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(child: Text(S.of(context).noSongsInThisAlbum)),
      );
    }

    return OfflineNotice(
      message: ref.watch(isOfflineProvider)
          ? S.of(context).offlineAlbumNotDownloaded
          : S.of(context).couldNotLoadThisAlbum,
    );
  }

  Widget albumArtists(TextStyle style) {
    final display = ref.watch(artistDisplayProvider);
    final artists = album.artistRefs(display);
    if (artists.isEmpty) {
      return Text(album.artistLine(display), style: style);
    }
    return Wrap(
      children: artists.indexed.map((entry) {
        final (index, a) = entry;
        final link = ClickableWidget(
          onPressed: () async {
            final item = await ref
                .read(libraryActionsProvider)
                .lookup(a.id, kind: ItemKind.artist);
            if (!mounted) return;
            context.open(ArtistDestination(item));
          },
          textStyle: style,
          child: Text(a.name),
        );
        if (index == artists.length - 1) return link;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            link,
            Text(', ', style: style),
          ],
        );
      }).toList(),
    );
  }

  Widget albumGenres(TextStyle style) {
    if (genres.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        genres.join(', '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.normal,
          color: theme.colorScheme.onPrimary.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  Widget albumDetails() => AlbumDetailsRow(
    duration: album.duration,
    songCount: songs.length,
    year: album.productionYear,
  );

  Widget resumeAlbumButton() => ResumeSetButton(item: album);

  Widget playAlbumButton() => PlayButton(
    isLoading: ref.watch(setPlaybackProvider) == album.id,
    onPressed: onPlayAlbumPressed,
  );

  Widget likeAlbumButton() => IconButton(
    onPressed: onLikeAlbumPressed,
    icon: Icon(CupertinoIcons.heart, color: theme.colorScheme.onPrimary),
    selectedIcon: Icon(
      CupertinoIcons.heart_fill,
      color: theme.colorScheme.primary,
    ),
    isSelected: isFavorite,
  );

  Widget albumRatingStars({
    required double size,
    required double spacing,
    EdgeInsets padding = const EdgeInsets.only(left: 10),
  }) {
    if (!ref.watch(ratingsEnabledProvider)) return const SizedBox.shrink();
    final isOffline = ref.watch(isOfflineProvider);
    return Padding(
      padding: padding,
      child: RatingStars(
        rating: albumRating,
        size: size,
        spacing: spacing,
        color: theme.colorScheme.primary,
        emptyColor: theme.colorScheme.onPrimary.withValues(alpha: 0.35),
        onChanged: isOffline ? null : rateAlbum,
      ),
    );
  }

  Widget downloadAlbumButton() => CollectionDownloadButton(
    item: album,
    songs: () async => songs,
    testKeys: switch (testKeys) {
      final keys? => CollectionDownloadButtonKeys(
        download: keys.downloadButton,
        delete: keys.deleteButton,
        confirmationDialog: keys.confirmationDialog,
      ),
      null => null,
    },
  );

  MoreFromArtistKey? get _moreFromArtistKey {
    final artist = album.albumArtists.firstOrNull;
    if (artist == null) return null;
    return (artistId: artist.id, albumId: album.id);
  }

  List<Widget> _descriptionSlivers() {
    final text = description?.trim();
    if (text == null || text.isEmpty) return const [];
    return [
      SliverToBoxAdapter(
        child: SectionHeading(
          label: S.of(context).about,
          fontSize: sectionTitleFontSize,
          padding: EdgeInsets.only(
            left: edgePadding,
            right: edgePadding,
            top: 24,
            bottom: 12,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: edgePadding),
          child: _descriptionText(text),
        ),
      ),
    ];
  }

  Widget _descriptionText(String text) {
    final style = TextStyle(
      fontSize: 14,
      height: 1.4,
      color: theme.colorScheme.onPrimary.withValues(alpha: 0.8),
    );
    const collapsedLines = 4;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: Text(
                text,
                maxLines: descriptionExpanded ? null : collapsedLines,
                overflow: descriptionExpanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: style,
              ),
            ),
            if (overflows)
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(
                    () => descriptionExpanded = !descriptionExpanded,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      descriptionExpanded
                          ? S.of(context).showLess
                          : S.of(context).readMore,
                      style: style.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _moreFromArtistSlivers() {
    final key = _moreFromArtistKey;
    if (key == null) return const [];
    final albums = ref.watch(moreFromArtistProvider(key)).valueOrNull;
    if (albums == null || albums.isEmpty) return const [];
    return _albumRowSlivers(
      title: S.of(context).moreFrom(album.albumArtists.first.name),
      albums: albums,
      onLike: _onMoreFromArtistLikePressed,
    );
  }

  List<Widget> _suggestedAlbumsSlivers() {
    final albums = ref.watch(similarAlbumsProvider(album.id)).valueOrNull;
    if (albums == null || albums.isEmpty) return const [];
    return _albumRowSlivers(
      title: S.of(context).youMayAlsoLike,
      albums: albums,
      onLike: _onSuggestedAlbumLikePressed,
    );
  }

  List<Widget> _albumRowSlivers({
    required String title,
    required List<LibraryItem> albums,
    required Future<void> Function(LibraryItem) onLike,
  }) {
    final cardWidth = AlbumCardMetrics.width(device);
    final cardHeight = AlbumCardMetrics.height(cardWidth);

    return [
      SliverToBoxAdapter(
        child: SectionHeading(
          label: title,
          fontSize: sectionTitleFontSize,
          padding: EdgeInsets.only(
            left: edgePadding,
            right: edgePadding,
            top: 24,
            bottom: 12,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: cardHeight,
          child: HorizontalScrollRegion(
            controlsHeight: cardWidth,
            controlsInset: edgePadding / 2,
            builder: (context, controller) => ListView.separated(
              controller: controller,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(
                left: edgePadding,
                right: edgePadding,
                bottom: 16,
              ),
              itemBuilder: (context, index) => SizedBox(
                width: cardWidth,
                child: AlbumView(
                  album: albums[index],
                  optionsBuilder: (context) => contextMenuActions(
                    context,
                    ref,
                    albums[index],
                    scope: ContextMenuScope.browse,
                    onLike: onLike,
                  ),
                  onTap: (album) => context.open(AlbumDestination(album)),
                  onPlayPressed: (album) =>
                      ref.read(setPlaybackProvider.notifier).playAlbum(album),
                ),
              ),
              separatorBuilder: (context, index) =>
                  SizedBox(width: AlbumCardMetrics.crossAxisSpacing(device)),
              itemCount: albums.length,
            ),
          ),
        ),
      ),
    ];
  }

  Future<void> _onSuggestedAlbumLikePressed(LibraryItem album) async {
    await toggleFavourite(ref, album);
    ref.invalidate(similarAlbumsProvider(this.album.id));
  }

  Future<void> _onMoreFromArtistLikePressed(LibraryItem album) async {
    await toggleFavourite(ref, album);
    final key = _moreFromArtistKey;
    if (key != null) ref.invalidate(moreFromArtistProvider(key));
  }
}

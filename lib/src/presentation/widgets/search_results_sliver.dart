import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/search_overview.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/album_card_metrics.dart';
import 'package:jplayer/src/presentation/widgets/album_view.dart';
import 'package:jplayer/src/presentation/widgets/artist_avatar_card.dart';
import 'package:jplayer/src/presentation/widgets/clickable_widget.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/horizontal_scroll_region.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/search_songs_sliver.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/similar_artists_row.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class SearchResultsSliver extends ConsumerWidget {
  const SearchResultsSliver({this.isPending = false, super.key});

  final bool isPending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));

    final overview = searchOverview(ref, isPending: isPending);

    switch (overview.state) {
      case SearchOverviewState.offline:
        return SliverToBoxAdapter(
          child: OfflineNotice(
            message: S.of(context).offlineSearchNotice,
            showDownloadsLink: true,
          ),
        );
      case SearchOverviewState.searching:
        return SliverToBoxAdapter(child: SectionsShimmer(device: device));
      case SearchOverviewState.failed || SearchOverviewState.nothing:
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                overview.state == SearchOverviewState.failed
                    ? S.of(context).searchFailedTryAgain
                    : S.of(context).nothingFound,
                style: TextStyle(
                  fontSize: device.isMobile ? 14 : 16,
                  color: Theme.of(
                    context,
                  ).colorScheme.onPrimary.withOpacity(0.6),
                ),
              ),
            ),
          ),
        );
      case SearchOverviewState.results:
    }

    return SliverMainAxisGroup(
      slivers: [
        ..._soundMixSection(context, ref, device, overview.soundMix),
        for (final entry in overview.sections.entries) ...[
          ..._section(
            context: context,
            ref: ref,
            device: device,
            category: entry.key,
            items: entry.value,
          ),
          if (entry.key == ItemList.artists)
            _catalogArtistsSection(device, overview.catalogArtists),
        ],
      ],
    );
  }

  Widget _catalogArtistsSection(
    DeviceType device,
    AsyncValue<List<SimilarArtist>>? artists,
  ) {
    if (artists == null) return const SliverToBoxAdapter();
    return SliverToBoxAdapter(
      child: SimilarArtistsRow(
        artists: artists,
        device: device,
        title: S.current.artistsYouDontTrack,
        titleFontSize: 18,
        showPlaceholder: true,
      ),
    );
  }

  List<Widget> _soundMixSection(
    BuildContext context,
    WidgetRef ref,
    DeviceType device,
    SoundMixCard? soundMix,
  ) {
    if (soundMix == null) return const [];

    final songs = soundMix.songs;
    final imageService = ref.read(imageServiceProvider);
    final cardWidth = AlbumCardMetrics.width(device);

    return [
      _header(
        context,
        ItemList.songs,
        label: soundSearchLabel,
        showChevron: false,
      ),
      SliverToBoxAdapter(
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: cardWidth,
            height: AlbumCardMetrics.height(cardWidth),
            child: AlbumView(
              album: soundMix.item,
              showArtist: false,
              showDownloadBadge: false,
              subtitle: S.of(context).songsCount(songs.length),
              coverOverride: CoverMosaic.sized(
                images: [
                  for (final song in songs.take(4))
                    (size) => imageService.itemImage(song, size: size),
                ],
              ),
              onTap: (_) => soundMix.open(context),
              onPlayPressed: (_) => soundMix.play(),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(height: device.isMobile ? 16 : 24),
      ),
    ];
  }

  List<Widget> _section({
    required BuildContext context,
    required WidgetRef ref,
    required DeviceType device,
    required ItemList category,
    required List<LibraryItem> items,
  }) {
    if (items.isEmpty) return const [];

    final isSongs = category == ItemList.songs;
    final songsLimit = searchSongsPreviewLimit(isMobile: device.isMobile);
    final hasMore = !isSongs || items.length > songsLimit;

    return [
      _header(context, category, showChevron: hasMore),
      if (isSongs)
        SearchSongsSliver(limit: songsLimit)
      else
        _cardsRow(context, ref, device, category, items),
      SliverToBoxAdapter(
        child: SizedBox(height: device.isMobile ? 16 : 24),
      ),
    ];
  }

  Widget _header(
    BuildContext context,
    ItemList category, {
    required bool showChevron,
    String? label,
  }) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ClickableWidget(
          onPressed: showChevron
              ? () => context.open(SearchResultsDestination(category))
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label ?? searchCategoryLabel(category),
                style: const TextStyle(fontSize: 18),
              ),
              if (showChevron) const Icon(Icons.chevron_right, size: 22),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _cardsRow(
    BuildContext context,
    WidgetRef ref,
    DeviceType device,
    ItemList category,
    List<LibraryItem> items,
  ) {
    if (category == ItemList.artists) {
      return _artistsRow(context, ref, device, items);
    }

    final cardWidth = AlbumCardMetrics.width(device);
    final spacing = AlbumCardMetrics.crossAxisSpacing(device);

    return SliverToBoxAdapter(
      child: SizedBox(
        height: AlbumCardMetrics.height(cardWidth),
        child: HorizontalScrollRegion(
          controlsHeight: cardWidth,
          builder: (context, controller) => ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: items.length,
            separatorBuilder: (context, index) => SizedBox(width: spacing),
            itemBuilder: (context, index) => SizedBox(
              width: cardWidth,
              child: AlbumView(
                album: items[index],
                showArtist: false,
                onTap: (item) => openSearchResult(context, ref, category, item),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _artistsRow(
    BuildContext context,
    WidgetRef ref,
    DeviceType device,
    List<LibraryItem> items,
  ) {
    final size = ArtistAvatarCard.avatarSize(device);
    final spacing = AlbumCardMetrics.carouselSpacing(device);
    final imageService = ref.read(imageServiceProvider);

    return SliverToBoxAdapter(
      child: SizedBox(
        height: ArtistAvatarCard.cardHeight(size),
        child: HorizontalScrollRegion(
          controlsHeight: size,
          builder: (context, controller) => ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: items.length,
            separatorBuilder: (context, index) => SizedBox(width: spacing),
            itemBuilder: (context, index) {
              final item = items[index];
              return ArtistAvatarCard(
                name: item.name,
                size: size,
                image: imageService.itemImage(
                  item,
                  size: ImageService.displaySize(context, size),
                ),
                onTap: () =>
                    openSearchResult(context, ref, ItemList.artists, item),
              );
            },
          ),
        ),
      ),
    );
  }
}

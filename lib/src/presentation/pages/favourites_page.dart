import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/favourites_overview.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/album_card_metrics.dart';
import 'package:jplayer/src/presentation/widgets/album_view.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/horizontal_scroll_region.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/page_back_button.dart';
import 'package:jplayer/src/presentation/widgets/page_navigation_bar.dart';
import 'package:jplayer/src/presentation/widgets/scrollable_page_scaffold.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';

class FavouritesPage extends ConsumerStatefulWidget {
  const FavouritesPage({super.key});

  @override
  ConsumerState<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends ConsumerState<FavouritesPage> {
  late ThemeData _theme;
  late DeviceType _device;

  double get _horizontalPadding => _device.isMobile ? 16 : 30;

  double get _navigationBarHeight => _device.isMobile ? 56 : 64;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  @override
  Widget build(BuildContext context) {
    final favourites = favouritesOverview(ref);
    final albums = favourites.albums;
    final artists = favourites.artists;
    final playlists = favourites.playlists;
    final songs = favourites.songs;

    return ScrollablePageScaffold(
      useGradientBackground: true,
      navigationBar: PageNavigationBar(
        height: _navigationBarHeight,
        horizontalPadding: _horizontalPadding,
        child: Row(
          children: [
            const PageBackButton(),
            const SizedBox(width: 12),
            Text(
              'Favourites',
              style: TextStyle(
                fontSize: _device.isMobile ? 22 : 26,
                fontWeight: FontWeight.w600,
                color: _theme.colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ),
      contentPadding: EdgeInsets.only(
        left: _horizontalPadding,
        right: _horizontalPadding,
        bottom: 30,
      ),
      slivers: [
        if (favourites.state == FavouritesState.offline)
          SliverToBoxAdapter(
            child: OfflineNotice(
              message:
                  "You're offline. Your favourites will be back "
                  'once the server is reachable.',
              showDownloadsLink: true,
            ),
          )
        else if (favourites.state == FavouritesState.loading)
          SliverToBoxAdapter(
            child: SectionsShimmer(device: _device, cardRows: 2),
          )
        else if (favourites.state == FavouritesState.empty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  "You haven't favourited anything yet.",
                  style: TextStyle(
                    fontSize: _device.isMobile ? 14 : 16,
                    color: _theme.colorScheme.onPrimary.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
          )
        else ...[
          ..._cardsSection(ItemList.albums, albums),
          ..._cardsSection(ItemList.artists, artists),
          ..._cardsSection(ItemList.playlists, playlists),
          if (songs.isNotEmpty) ...[
            _sectionHeader('Songs'),
            SongListSliver(
              songs: songs,
              onItemUpdated: (_) => favourites.onSongUpdated(),
            ),
            if (favourites.hasMoreSongs)
              SliverToBoxAdapter(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () =>
                        context.open(const FavouriteSongsDestination()),
                    child: Text(
                      'Show all ${favourites.totalSongs} songs',
                    ),
                  ),
                ),
              ),
          ],
        ],
      ],
    );
  }

  List<Widget> _cardsSection(ItemList category, List<LibraryItem> items) {
    if (items.isEmpty) return const [];

    final cardWidth = AlbumCardMetrics.width(_device);
    final spacing = AlbumCardMetrics.crossAxisSpacing(_device);

    return [
      _sectionHeader(searchCategoryLabel(category)),
      SliverToBoxAdapter(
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
                  showArtist: category == ItemList.artists,
                  onTap: (item) =>
                      openSearchResult(context, ref, category, item),
                  optionsBuilder: (context) => contextMenuActions(
                    context,
                    ref,
                    items[index],
                    scope: ContextMenuScope.browse,
                    onLike: (item) => toggleFavourite(ref, item),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(height: _device.isMobile ? 16 : 24),
      ),
    ];
  }

  Widget _sectionHeader(String label) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
    ),
  );
}

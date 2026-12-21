import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/pages/artist_page.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

class CatalogArtistPage extends ConsumerStatefulWidget {
  const CatalogArtistPage({required this.artist, super.key});

  final CatalogArtist artist;

  @override
  ConsumerState<CatalogArtistPage> createState() => _CatalogArtistPageState();
}

class _CatalogArtistPageState extends ConsumerState<CatalogArtistPage> {
  static Map<CatalogReleaseType, String> get _sectionLabels => {
    CatalogReleaseType.album: S.current.albums,
    CatalogReleaseType.ep: S.current.eps,
    CatalogReleaseType.single: S.current.singles,
    CatalogReleaseType.compilation: S.current.compilations,
  };

  final _scrollController = ScrollController();
  final GlobalKey _titleKey = GlobalKey(debugLabel: 'catalog-artist-title');
  late final _titleFade = ScrollTitleFade(
    controller: _scrollController,
    titleKey: _titleKey,
  );

  late Size _screenSize;
  late ThemeData _theme;
  late DeviceType _device;

  CatalogArtist get _artist => widget.artist;

  ImageProvider get _picture => switch (_artist.pictureUrl) {
    final url? => CachedNetworkImageProvider(url),
    null => const AssetImage(Images.artistSample),
  };

  double get _horizontalPadding => _device.isDesktop ? 40 : 16;

  double get _headerHeight =>
      _device.isMobile ? 250 : (_device.isTablet ? 340 : 360);

  double get _backdropHeight => _screenSize.width / heroAspectRatio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenSize = MediaQuery.sizeOf(context);
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(_screenSize);
  }

  @override
  void dispose() {
    _titleFade.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final albums = ref.watch(catalogAlbumsProvider(_artist.key));
    final header = artistHeaderBars(
      context,
      controller: _scrollController,
      fade: _titleFade,
      name: _artist.name,
      image: _picture,
    );
    return ScrollablePageScaffold(
      controller: _scrollController,
      barOpacity: _titleFade,
      navigationBar: header.navigationBar,
      background: _artist.pictureUrl == null
          ? null
          : Opacity(
              opacity: 0.35,
              child: BlurredCoverArt(
                image: _picture,
                width: _screenSize.width,
                height: _backdropHeight,
                blurStart: 0,
              ),
            ),
      slivers: [
        ?header.sliver,
        ArtistHeaderBody(
          image: ClipOval(
            child: Image(image: _picture, fit: BoxFit.cover),
          ),
          headerHeight: _headerHeight,
          horizontalPadding: _horizontalPadding,
          isMobile: _device.isMobile,
          panel: _headerPanel(),
        ),
        ...albums.when(
          data: (list) => [
            for (final type in CatalogReleaseType.values)
              ..._section(
                type,
                [
                  for (final album in list)
                    if (album.releaseType == type) album,
                ]..sort(newestCatalogAlbumFirst),
              ),
          ],
          error: (error, stackTrace) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  _horizontalPadding,
                  24,
                  _horizontalPadding,
                  0,
                ),
                child: Text(
                  S.of(context).couldNotLoadAlbums,
                  style: TextStyle(
                    color: _theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ],
          loading: () => [
            SliverToBoxAdapter(
              child: Padding(
                padding: _headingPadding,
                child: SectionHeaderShimmer(
                  height: _device.isMobile ? 20 : 24,
                ),
              ),
            ),
            SliverPadding(
              padding: _gridPadding,
              sliver: AlbumCardsGridShimmer(
                device: _device,
                gridDelegate: _gridDelegate,
              ),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: SimilarArtistsRow(
            artists: ref.watch(catalogRelatedArtistsProvider(_artist.key)),
            device: _device,
            horizontalPadding: _horizontalPadding,
            showPlaceholder: true,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ],
    );
  }

  Widget _headerPanel() {
    final faded = _theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _artist.name,
                key: _titleKey,
                style: TextStyle(
                  fontSize: _device.isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            AddToLidarrButton(target: LidarrArtistTarget(_artist)),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          [
            if (_artist.fans > 0)
              S.of(context).fansCount(_formatFans(_artist.fans)),
            S.of(context).notInYourLibrary,
          ].join(' · '),
          style: TextStyle(fontSize: _device.isMobile ? 14 : 16, color: faded),
        ),
        const SizedBox(height: 10),
        CatalogAttribution(source: _artist.source, url: _artist.url),
      ],
    );
  }

  EdgeInsets get _headingPadding => EdgeInsets.only(
    left: _device.isMobile ? 8 : _horizontalPadding,
    top: 8,
  );

  EdgeInsets get _gridPadding => EdgeInsets.only(
    top: 16,
    right: _device.isMobile ? 16 : _horizontalPadding,
    left: _device.isMobile ? 16 : _horizontalPadding,
    bottom: 16,
  );

  SliverGridDelegate get _gridDelegate =>
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _device.isMobile ? 200 : 160,
        mainAxisSpacing: 12,
        crossAxisSpacing: _device.isMobile ? 8 : 16,
        childAspectRatio: _device.isMobile ? 175 / 225 : 120 / 163,
      );

  List<Widget> _section(CatalogReleaseType type, List<CatalogAlbum> albums) {
    if (albums.isEmpty) return const [];
    return [
      SliverToBoxAdapter(
        child: SectionHeading(
          label: _sectionLabels[type]!,
          fontSize: _device.isMobile ? 20 : 24,
          padding: _headingPadding,
        ),
      ),
      if (ref.watch(artistAlbumLayoutProvider) == BrowseLayout.rows)
        SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          sliver: SliverFixedExtentList.builder(
            itemExtent: ItemRowView.extentOf(_device),
            itemCount: albums.length,
            itemBuilder: (context, index) => catalogAlbumRow(
              ref,
              albums[index],
              edgePadding: _device.isMobile ? 16 : _horizontalPadding,
              onTap: () => _openAlbum(albums[index]),
            ),
          ),
        )
      else
        SliverPadding(
          padding: _gridPadding,
          sliver: SliverGrid.builder(
            gridDelegate: _gridDelegate,
            itemCount: albums.length,
            itemBuilder: (context, index) => CatalogAlbumCard(
              album: albums[index],
              onTap: () => _openAlbum(albums[index]),
            ),
          ),
        ),
    ];
  }

  void _openAlbum(CatalogAlbum album) =>
      context.open(CatalogAlbumDestination(album));
}

String _formatFans(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
  return '$value';
}

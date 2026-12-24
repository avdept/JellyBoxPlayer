import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/presentation/shell/artist_data.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/themes/color_scheme_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

const _topSongsPreview = 5;
const double heroAspectRatio = 16 / 9;
const double mobileShadeStartFraction = 0.45;
const double _textShadeAlpha = 0.85;
const double _textShadeHeight = 100;
const int _shadeSteps = 12;
const double _solidTail = 2;
const _seeMoreHeight = 40.0;

class ArtistPage extends ConsumerStatefulWidget {
  const ArtistPage({required this.artist, super.key});
  final LibraryItem artist;

  @override
  ConsumerState<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends ConsumerState<ArtistPage> with ArtistData {
  final _scrollController = ScrollController();
  final GlobalKey _titleKey = GlobalKey(debugLabel: 'title');
  late final _titleFade = ScrollTitleFade(
    controller: _scrollController,
    titleKey: _titleKey,
  );
  var _showAllTopSongs = false;
  var _showFullBio = false;
  final GlobalKey _bioExcerptKey = GlobalKey(debugLabel: 'bio-excerpt');
  var _bioExcerptHeight = 0.0;
  final GlobalKey _avatarKey = GlobalKey(debugLabel: 'avatar');
  var _bioBesideAvatar = 0.0;
  final GlobalKey _headerKey = GlobalKey(debugLabel: 'header');
  var _headerVisibleHeight = 0.0;
  @override
  LibraryItem get artist => widget.artist;

  @override
  void notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  late Size _screenSize;
  late ThemeData _theme;
  late DeviceType _device;

  void _onSeeMorePressed() =>
      setState(() => _showAllTopSongs = !_showAllTopSongs);

  Widget _ratingStars({
    required double size,
    required double spacing,
    required EdgeInsets padding,
  }) {
    if (!ref.watch(ratingsEnabledProvider)) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: RatingStars(
        rating: rating,
        size: size,
        spacing: spacing,
        color: _theme.colorScheme.primary,
        emptyColor: _theme.colorScheme.onPrimary.withValues(alpha: 0.35),
        onChanged: ref.watch(isOfflineProvider) ? null : onRateArtist,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenSize = MediaQuery.sizeOf(context);
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(_screenSize);
  }

  double get _horizontalPadding => _device.isDesktop ? 40 : 16;

  double get _headerHeight =>
      _device.isMobile ? 250 : (_device.isTablet ? 400 : 440);

  List<({double y, double alpha})> _shadePoints(
    double width,
    double heroHeight,
  ) {
    final tail = heroHeight - _solidTail;
    if (!_device.isMobile) {
      final textTop = min(_headerHeight - _textShadeHeight, tail);
      return [
        ..._shadeRamp(0, textTop, Curves.easeInOutSine, _textShadeAlpha),
        (y: tail, alpha: 1),
      ];
    }
    final avatar = ArtistHeaderBody.mobileAvatarSpan(
      context,
      width: width,
      headerHeight: _headerHeight,
    );
    return _shadeRamp(
      min(heroHeight * mobileShadeStartFraction, avatar.top),
      min(tail, avatar.bottom),
      Curves.easeOutCubic,
      1,
    );
  }

  List<({double y, double alpha})> _shadeRamp(
    double start,
    double end,
    Curve curve,
    double alpha,
  ) => [
    for (var i = 0; i <= _shadeSteps; i++)
      (
        y: start + (end - start) * i / _shadeSteps,
        alpha: alpha * curve.transform(i / _shadeSteps),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: _tint ?? Colors.transparent),
      duration: const Duration(milliseconds: 600),
      builder: (context, tint, _) => _page(
        Color.alphaBlend(tint!, _theme.scaffoldBackgroundColor),
      ),
    );
  }

  Widget _page(Color base) {
    final header = artistHeaderBars(
      context,
      controller: _scrollController,
      fade: _titleFade,
      name: widget.artist.name,
      image: ref.read(imageServiceProvider).itemImage(widget.artist),
      barColor: base,
      trailing: _barPlayButton(),
    );
    return ScrollablePageScaffold(
      controller: _scrollController,
      backgroundColor: base,
      barOpacity: _titleFade,
      navigationBar: header.navigationBar,
      background: backdropUri == null
          ? null
          : LayoutBuilder(
              builder: (context, constraints) {
                final height = (constraints.maxWidth / heroAspectRatio)
                    .floorToDouble();
                return SizedBox(
                  height: height,
                  child: _hero(base, constraints.maxWidth, height),
                );
              },
            ),
      slivers: [
        ?header.sliver,
        if (_device.isMobile && _showFullBio && details.overview != null)
          _mobileHeaderWithBio(details.overview!)
        else ...[
          _headerBody(),
          if (_showFullBio)
            if (details.overview case final overview?) _fullBio(overview),
        ],
        if (!popularHidden)
          if (_device.isMobile) ..._topSongsWidgets() else _popularAndNewest(),
        ..._albumsWidgets(),
      ],
    );
  }

  Widget _headerBody({Widget? bio}) => ArtistHeaderBody(
    image: KeyedSubtree(key: _avatarKey, child: _mainImage()),
    key: _headerKey,
    visibleHeight: bio == null ? null : _headerVisibleHeight,
    headerHeight: _showFullBio && !_device.isMobile
        ? _headerHeight - _bioExcerptHeight
        : _headerHeight,
    horizontalPadding: _horizontalPadding,
    isMobile: _device.isMobile,
    panel: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      key: _titleKey,
                      widget.artist.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: _device.isMobile ? 22 : 44,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ),
                  if (!_device.isMobile)
                    _ratingStars(
                      size: 26,
                      spacing: 4,
                      padding: const EdgeInsets.only(left: 16),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _playButton(),
          ],
        ),
        if (_device.isMobile)
          _ratingStars(
            size: 20,
            spacing: 2,
            padding: const EdgeInsets.only(top: 4),
          ),
        if (details.overview case final overview?)
          if (!_showFullBio)
            KeyedSubtree(key: _bioExcerptKey, child: _bioExcerpt(overview))
          else
            ?bio,
      ],
    ),
  );

  Widget _mobileHeaderWithBio(String text) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final (:head, :rest) = _splitBio(
        text,
        width: ArtistHeaderBody.mobilePanelWidth(
          context,
          width: constraints.crossAxisExtent,
          headerHeight: _headerHeight,
        ),
        height: _bioBesideAvatar,
      );
      return SliverMainAxisGroup(
        slivers: [
          _headerBody(
            bio: SizedBox(
              height: _bioExcerptHeight,
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minHeight: 0,
                maxHeight: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.only(top: _bioTopGap),
                  child: head.isEmpty
                      ? const SizedBox(width: double.infinity)
                      : Text(head, style: _bioStyle),
                ),
              ),
            ),
          ),
          _fullBio(rest),
        ],
      );
    },
  );

  ({String head, String rest}) _splitBio(
    String text, {
    required double width,
    required double height,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: _bioStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final lines = (height / painter.preferredLineHeight).floor();
    if (lines < 1) {
      painter.dispose();
      return (head: '', rest: text);
    }
    painter
      ..maxLines = lines
      ..layout(maxWidth: width);
    if (!painter.didExceedMaxLines) {
      painter.dispose();
      return (head: text, rest: '');
    }
    final lastLine = painter.computeLineMetrics().last;
    final end = painter
        .getLineBoundary(
          painter.getPositionForOffset(Offset(0, lastLine.baseline)),
        )
        .end;
    painter.dispose();
    return (
      head: text.substring(0, end).trimRight(),
      rest: text.substring(end).trimLeft(),
    );
  }

  @override
  void dispose() {
    _titleFade.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Color? get _tint {
    if (!ref.watch(settingProvider(AppSetting.albumArtTint))) return null;
    final backdrop = backdropUri;
    if (backdrop == null) return null;
    final color = ref.watch(artworkEdgeColorProvider(backdrop)).valueOrNull;
    if (color == null) return null;
    return AppColors.from(context).coverTint(color);
  }

  Widget _hero(Color base, double width, double height) {
    final images = ref.read(imageServiceProvider);
    final server = images.itemUri(widget.artist, kind: ImageKind.backdrop);
    final fanart = fanartBackground;
    return Container(
      color: base,
      foregroundDecoration: BoxDecoration(
        gradient: _shade(base, width, height),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (server != null) _heroImage(images.artworkImage(server)),
          if (fanart != null)
            _heroImage(images.artworkImage(fanart), fadeIn: true),
        ],
      ),
    );
  }

  Widget _heroImage(ImageProvider image, {bool fadeIn = false}) => Image(
    image: image,
    fit: BoxFit.cover,
    alignment: Alignment.topCenter,
    gaplessPlayback: true,
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
    frameBuilder: !fadeIn
        ? null
        : (context, child, frame, wasSynchronouslyLoaded) =>
              wasSynchronouslyLoaded
              ? child
              : AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 400),
                  child: child,
                ),
  );

  LinearGradient _shade(Color base, double width, double height) {
    final points = _shadePoints(width, height);
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [
        0,
        for (final point in points) (point.y / height).clamp(0.0, 1.0),
        1,
      ],
      colors: [
        base.withValues(alpha: 0),
        for (final point in points) base.withValues(alpha: point.alpha),
        base,
      ],
    );
  }

  Widget _mainImage() => ClipOval(
    child: Image(
      image: ref.read(imageServiceProvider).itemImage(widget.artist),
      fit: BoxFit.cover,
    ),
  );

  static const _bioExcerptLines = 2;
  static const _bioTopGap = 8.0;

  TextStyle? get _bioStyle =>
      _theme.textTheme.bodySmall?.copyWith(fontSize: 14, height: 1.3);

  Widget _bioExcerpt(String text) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: _bioStyle),
        maxLines: _bioExcerptLines,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final overflows = painter.didExceedMaxLines;
      painter.dispose();

      return Padding(
        padding: const EdgeInsets.only(top: _bioTopGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              maxLines: _bioExcerptLines,
              overflow: TextOverflow.ellipsis,
              style: _bioStyle,
            ),
            if (overflows) _bioToggle(S.of(context).readMore),
          ],
        ),
      );
    },
  );

  Widget _fullBio(String text) => SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.only(
        left: _device.isMobile ? 16 : _horizontalPadding,
        right: _device.isMobile ? 16 : _horizontalPadding,
        top: _device.isMobile ? 0 : 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (text.isNotEmpty) SelectableText(text, style: _bioStyle),
          _bioToggle(S.of(context).readLess),
        ],
      ),
    ),
  );

  void _onBioToggled() {
    if (!_showFullBio) _measureBio();
    setState(() => _showFullBio = !_showFullBio);
  }

  void _measureBio() {
    final excerpt = _renderBox(_bioExcerptKey);
    _bioExcerptHeight = excerpt?.size.height ?? 0;
    final avatar = _renderBox(_avatarKey);
    final sliver = _headerKey.currentContext?.findRenderObject();
    final header = sliver is RenderSliverSingleBoxAdapter ? sliver.child : null;
    if (excerpt == null || avatar == null || header == null) return;
    final excerptTop = excerpt.localToGlobal(Offset.zero).dy;
    final textTop = excerptTop + _bioTopGap;
    final avatarBottom = avatar.localToGlobal(Offset(0, avatar.size.height)).dy;
    final cut = max(avatarBottom, textTop);
    _bioBesideAvatar = cut - textTop;
    _headerVisibleHeight = cut - header.localToGlobal(Offset.zero).dy;
  }

  RenderBox? _renderBox(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  Widget _bioToggle(String label) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onBioToggled,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          label,
          style: _bioStyle?.copyWith(
            fontWeight: FontWeight.bold,
            color: _theme.colorScheme.onPrimary,
          ),
        ),
      ),
    ),
  );

  Widget _barPlayButton() => HoverPlayButton(
    isLoading: isPlayLoading,
    onPressed: onArtistPlayPressed,
  );

  Widget _playButton() => SizedBox(
    height: ArtistHeaderBody.titleRowHeight,
    child: PlayButton(
      isLoading: isPlayLoading,
      onPressed: onArtistPlayPressed,
    ),
  );

  Widget _popularAndNewest() => SliverPadding(
    padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
    sliver: SliverToBoxAdapter(
      child: AnimatedSize(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: topSongs.isEmpty
              ? const SizedBox(width: double.infinity)
              : Row(
                  key: const ValueKey('popular'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _popularColumn()),
                    if (_device.isDesktop) ...[
                      const SizedBox(width: 40),
                      Expanded(child: _newestColumn()),
                    ],
                  ],
                ),
        ),
      ),
    ),
  );

  Widget _popularColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          label: S.of(context).popular,
          fontSize: 24,
          padding: const EdgeInsets.only(top: 8),
        ),
        SongListSliver(
          songs: topSongs,
          limit: _showAllTopSongs ? null : _topSongsPreview,
          edgePadding: 0,
          showPosition: true,
          showCover: true,
          asColumn: true,
          onItemUpdated: onTopSongUpdated,
        ),
        if (topSongs.length > _topSongsPreview)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: HoverTextButton(
              label: _showAllTopSongs
                  ? S.of(context).seeLess
                  : S.of(context).seeMore,
              onPressed: _onSeeMorePressed,
              fontSize: 15,
            ),
          ),
      ],
    );
  }

  Widget _newestColumn() {
    final card = _newestReleaseCard();
    if (card == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          label: S.of(context).newestRelease,
          fontSize: 24,
          padding: const EdgeInsets.only(top: 8),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SizedBox(
            width: 160,
            height: 160 / _albumTileAspectRatio,
            child: card,
          ),
        ),
      ],
    );
  }

  Widget? _newestReleaseCard() {
    final owned = albums.firstOrNull;
    final missing = newestMissingAlbum;
    if (missing != null &&
        (owned?.productionYear == null ||
            missing.releaseDate!.year > owned!.productionYear!)) {
      return CatalogAlbumCard(
        album: missing,
        muted: true,
        subtitle: S.of(context).notInYourLibrary,
        onTap: () => context.open(CatalogAlbumDestination(missing)),
      );
    }
    return owned == null ? null : _albumCard(owned);
  }

  List<Widget> _topSongsWidgets() {
    if (topSongs.isEmpty) return const [];

    final canExpand = topSongs.length > _topSongsPreview;
    final songs = SongListSliver(
      songs: topSongs,
      limit: _showAllTopSongs ? null : _topSongsPreview,
      edgePadding: _device.isMobile ? 16 : _horizontalPadding,
      showPosition: true,
      showCover: true,
      asColumn: _device.isMobile,
      onItemUpdated: onTopSongUpdated,
    );

    if (!_device.isMobile) {
      return [
        _sectionHeading(S.of(context).popular),
        songs,
        if (canExpand)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(left: _horizontalPadding, top: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: HoverTextButton(
                  label: _showAllTopSongs
                      ? S.of(context).seeLess
                      : S.of(context).seeMore,
                  onPressed: _onSeeMorePressed,
                  fontSize: 15,
                ),
              ),
            ),
          ),
      ];
    }

    return [
      _sectionHeading(S.of(context).popular),
      SliverToBoxAdapter(child: songs),
      if (canExpand) SliverToBoxAdapter(child: _seeMoreButton()),
    ];
  }

  Widget _seeMoreButton() => SizedBox(
    height: _seeMoreHeight,
    child: Center(
      child: HoverTextButton(
        label: _showAllTopSongs ? S.of(context).seeLess : S.of(context).seeMore,
        onPressed: _onSeeMorePressed,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      ),
    ),
  );

  Widget _sectionHeading(String label) => SliverToBoxAdapter(
    child: SectionHeading(
      label: label,
      fontSize: _device.isMobile ? 20 : 24,
      padding: EdgeInsets.only(
        left: _device.isMobile ? 8 : _horizontalPadding,
        top: 8,
      ),
    ),
  );

  List<Widget> _albumsWidgets() {
    return [
      for (final section in releaseTypeSections(albums)) ...[
        _sectionHeading(section.label),
        _albumGrid(section.albums),
      ],
      if (appearsOn.isNotEmpty) _sectionHeading(S.of(context).appearsOn),
      _albumGrid(appearsOn, showType: true),
      ..._missingAlbumsWidgets(),
      SliverToBoxAdapter(
        child: SimilarArtistsRow(
          artists: ref.watch(similarArtistsProvider(catalogKey)),
          device: _device,
          horizontalPadding: _device.isMobile ? 16 : _horizontalPadding,
          showPlaceholder: discoveryEnabled,
        ),
      ),
    ];
  }

  bool get _albumsAsRows =>
      ref.watch(artistAlbumLayoutProvider) == BrowseLayout.rows;

  Widget _albumGrid(List<LibraryItem> albums, {bool showType = false}) =>
      _albumsAsRows
      ? _albumList(albums, showType: showType)
      : SliverPadding(
          padding: _gridPadding,
          sliver: SliverGrid.builder(
            gridDelegate: _albumGridDelegate,
            itemCount: albums.length,
            itemBuilder: (context, index) => _albumCard(albums[index]),
          ),
        );

  Widget _albumList(List<LibraryItem> albums, {required bool showType}) =>
      SliverPadding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        sliver: SliverFixedExtentList.builder(
          itemExtent: ItemRowView.extentOf(_device),
          itemCount: albums.length,
          itemBuilder: (context, index) =>
              _albumRow(albums[index], showType: showType),
        ),
      );

  Widget _albumRow(LibraryItem album, {required bool showType}) {
    return ItemRowView(
      item: album,
      subtitle: [
        if (showType) ?releaseTypeLabel(album),
        ?album.productionYear?.toString(),
        ?_songCount(album.songCount),
        ?_albumLength(album.duration),
      ].join(' · '),
      edgePadding: _device.isMobile ? 16 : _horizontalPadding,
      optionsBuilder: (context) => _albumOptions(context, album),
      onTap: _onAlbumTap,
      onPlayPressed: onAlbumPlayPressed,
    );
  }

  String? _albumLength(Duration duration) {
    final minutes = (duration.inSeconds / 60).round();
    if (minutes == 0) return null;
    if (minutes < 60) return S.current.minutesShort(minutes);
    final rest = minutes % 60;
    return rest == 0
        ? S.current.hoursShort(minutes ~/ 60)
        : S.current.hoursMinutesShort(minutes ~/ 60, rest);
  }

  String? _songCount(int? count) => switch (count) {
    null || 0 => null,
    _ => S.current.songsCount(count),
  };

  List<ContextMenuAction> _albumOptions(
    BuildContext context,
    LibraryItem album,
  ) => contextMenuActions(
    context,
    ref,
    album,
    scope: ContextMenuScope.browse,
    onLike: onAlbumLikePressed,
  );

  void _onAlbumTap(LibraryItem album) => context.open(AlbumDestination(album));

  Widget _albumCard(LibraryItem album) => AlbumView(
    showArtist: false,
    album: album,
    subtitle: album.productionYear?.toString(),
    alignTextStart: true,
    optionsBuilder: (context) => _albumOptions(context, album),
    onTap: _onAlbumTap,
    onPlayPressed: onAlbumPlayPressed,
    mainTextStyle: TextStyle(fontSize: _device.isMobile ? 16 : 14),
    subTextStyle: const TextStyle(fontSize: 14),
  );

  EdgeInsets get _gridPadding => EdgeInsets.only(
    top: 16,
    right: _device.isMobile ? 16 : _horizontalPadding,
    left: _device.isMobile ? 16 : _horizontalPadding,
    bottom: 16,
  );

  SliverGridDelegate get _albumGridDelegate =>
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _device.isMobile ? 200 : 160,
        mainAxisSpacing: 12,
        crossAxisSpacing: _device.isMobile ? 8 : 16,
        childAspectRatio: _albumTileAspectRatio,
      );

  double get _albumTileAspectRatio => _device.isMobile ? 175 / 225 : 120 / 163;

  List<Widget> _missingAlbumsWidgets() {
    if (!discoveryEnabled) return const [];
    final missing = ref.watch(missingAlbumsProvider(catalogKey));
    if (missing.isLoading) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(
              left: _device.isMobile ? 8 : _horizontalPadding,
              top: 8,
            ),
            child: SectionHeaderShimmer(
              width: 180,
              height: _device.isMobile ? 20 : 24,
            ),
          ),
        ),
        if (_albumsAsRows)
          SliverToBoxAdapter(
            child: SongRowsShimmer(device: _device, count: 4),
          )
        else
          SliverPadding(
            padding: _gridPadding,
            sliver: AlbumCardsGridShimmer(
              device: _device,
              count: 4,
              gridDelegate: _albumGridDelegate,
            ),
          ),
      ];
    }
    final albums = missing.valueOrNull ?? const <CatalogAlbum>[];
    if (albums.isEmpty) return const [];
    void open(CatalogAlbum album) =>
        context.open(CatalogAlbumDestination(album));
    return [
      _sectionHeading(S.of(context).notInYourLibrary),
      if (_albumsAsRows)
        SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          sliver: SliverFixedExtentList.builder(
            itemExtent: ItemRowView.extentOf(_device),
            itemCount: albums.length,
            itemBuilder: (context, index) => catalogAlbumRow(
              ref,
              albums[index],
              muted: true,
              edgePadding: _device.isMobile ? 16 : _horizontalPadding,
              onTap: () => open(albums[index]),
            ),
          ),
        )
      else
        SliverPadding(
          padding: _gridPadding,
          sliver: SliverGrid.builder(
            gridDelegate: _albumGridDelegate,
            itemCount: albums.length,
            itemBuilder: (context, index) => CatalogAlbumCard(
              album: albums[index],
              muted: true,
              onTap: () => open(albums[index]),
            ),
          ),
        ),
    ];
  }
}

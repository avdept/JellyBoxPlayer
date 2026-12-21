import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/shell/browse_data.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/themes/color_scheme_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_editor.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

class BrowsePage extends ConsumerStatefulWidget {
  const BrowsePage({super.key});

  @override
  ConsumerState<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends ConsumerState<BrowsePage>
    with TickerProviderStateMixin, BrowseData {
  static const _searchButtonWidth = 48.0;
  static const _searchDismissScrollDistance = 64.0;
  static const _searchFieldHeight = 42.0;
  static const _iconRowHeight = 48.0;
  static const _chipsRowHeight = 48.0;
  static const _barRowsSpacing = 4.0;
  static const _iconSlotWidth = 44.0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _artistScope = AnchoredDropdownController();
  final _searchOpened = ValueNotifier<bool>(false);
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _scrollController = ScrollController();
  final GlobalKey _listKey = GlobalKey();
  double _scrolledSinceSearchOpened = 0;

  late final AnimationController _searchAnimation = AnimationController(
    duration: const Duration(milliseconds: 260),
    vsync: this,
  );
  late final AnimationController _iconsReveal = AnimationController(
    duration: const Duration(milliseconds: 460),
    vsync: this,
  );
  bool _wasVisible = false;

  late final Animation<double> _searchExpansion = CurvedAnimation(
    parent: _searchAnimation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  late ThemeData _theme;
  late DeviceType _device;

  Map<ItemList, String> get _viewLabels => {
    ItemList.albums: S.of(context).albums,
    ItemList.artists: S.of(context).artists,
    ItemList.genres: S.of(context).genres,
    ItemList.playlists: S.of(context).playlists,
    ItemList.songs: S.of(context).songs,
  };

  void _onAlbumTap(LibraryItem album) {
    context.open(AlbumDestination(album));
  }

  void _onArtistTap(LibraryItem artist) =>
      context.open(ArtistDestination(artist));

  void _onGenreTap(LibraryItem genre) => context.open(GenreDestination(genre));

  void _onPlaylistTap(LibraryItem playlist) {
    ref.read(currentPlaylistProvider.notifier).setPlaylist(playlist);
    context.open(PlaylistDestination(playlist));
  }

  @override
  void notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void onSearchReset() => _closeSearch();

  void _onCreateNewPlaylist() => unawaited(
    showFormModal<void>(
      context,
      builder: (context) => CreatePlaylistForm(
        onCreated: () => ref.invalidate(playlistsProvider),
      ),
    ),
  );

  @override
  Future<bool?> confirmDeletePlaylist(LibraryItem playlist) =>
      showAppDialog<bool>(
        context,
        builder: (context) => AlertDialog.adaptive(
          title: Text.rich(
            boldNameSpan(
              S.of(context).deleteNameQuestion(playlist.name),
              playlist.name,
            ),
            textAlign: TextAlign.center,
          ),
          actions: [
            AdaptiveDialogAction(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.of(context).no),
            ),
            AdaptiveDialogAction(
              onPressed: () => Navigator.of(context).pop(true),
              isDestructiveAction: true,
              child: Text(S.of(context).yes),
            ),
          ],
        ),
      );

  bool get _floatingBar => FloatingPanels.enabled(context);

  double get _navigationBarHeight => _device.isMobile
      ? _iconRowHeight + _barRowsSpacing + _chipsRowHeight
      : FloatingPanels.barHeightOf(context, 100);

  double get _searchTrailingWidth => _device.isMobile
      ? _searchButtonWidth + 40
      : _floatingBar
      ? 40 + 40
      : 40 + 12 + 40;

  double get _rowExtent => (_device.isMobile ? 46.0 : 56.0) + 16;

  @override
  void scrollToIndex(int index) {
    final sliver = _listKey.currentContext?.findRenderObject();
    if (sliver is! RenderSliver || !_scrollController.hasClients) return;
    final constraints = sliver.constraints;
    final double offset;
    if (sliver is RenderSliverFixedExtentBoxAdaptor) {
      final extent = sliver.itemExtent;
      if (extent == null) return;
      offset = index * extent;
    } else if (sliver is RenderSliverGrid) {
      offset = sliver.gridDelegate
          .getLayout(constraints)
          .getGeometryForChildIndex(index)
          .scrollOffset;
    } else {
      return;
    }
    final target =
        constraints.precedingScrollExtent +
        offset -
        FloatingBarFrame.scrollInsetOf(context, _navigationBarHeight);
    _scrollController.jumpTo(
      target.clamp(0.0, _scrollController.position.maxScrollExtent),
    );
  }

  void _openSearch() {
    _searchOpened.value = true;
    _scrolledSinceSearchOpened = 0;
    _searchAnimation.forward().then((_) {
      if (mounted && _searchOpened.value) _searchFocusNode.requestFocus();
    });
  }

  void _closeSearch() {
    if (!_searchOpened.value) return;
    _searchOpened.value = false;
    _searchController.clear();
    _searchFocusNode.unfocus();
    clearSearch();
    _searchAnimation.reverse();
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification ||
        notification.metrics.axis != Axis.vertical ||
        !_searchOpened.value ||
        _searchController.text.isNotEmpty) {
      return false;
    }

    final delta = notification.scrollDelta ?? 0;
    if (delta == 0) return false;

    if (delta.isNegative != _scrolledSinceSearchOpened.isNegative) {
      _scrolledSinceSearchOpened = 0;
    }
    _scrolledSinceSearchOpened += delta;

    if (_scrolledSinceSearchOpened.abs() >= _searchDismissScrollDistance) {
      _closeSearch();
    }
    return false;
  }

  void _onSearchFocusChanged() {
    if (!_searchFocusNode.hasFocus && _searchController.text.isEmpty) {
      _closeSearch();
    }
  }

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onSearchFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));

    final isVisible = TickerMode.of(context);
    if (isVisible && !_wasVisible) _iconsReveal.forward(from: 0);
    _wasVisible = isVisible;
  }

  Widget _revealFromBell({required int slotsFromBell, required Widget child}) {
    final interval = Interval(
      0.12 * (slotsFromBell - 1),
      0.7 + 0.1 * (slotsFromBell - 1),
      curve: Curves.easeOutCubic,
    );
    return AnimatedBuilder(
      animation: _iconsReveal,
      builder: (context, child) {
        final t = interval.transform(_iconsReveal.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(slotsFromBell * _iconSlotWidth * (1 - t), 0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    listenBrowseState();
    return Scaffold(
      key: _scaffoldKey,
      body: ValueListenableBuilder(
        valueListenable: currentView,
        builder: (context, view, child) => ValueListenableBuilder(
          valueListenable: searchQuery,
          builder: (context, query, child) => Consumer(
            builder: (context, ref, child) {
              final rulerVisible =
                  query.isEmpty &&
                  (ref.watch(letterIndexAvailableProvider(view)).valueOrNull ??
                      false);
              final reversed = ref.watch(
                filterProvider.select((filter) => filter.desc),
              );
              return Stack(
                children: [
                  _pageScaffold(rulerVisible: rulerVisible),
                  if (rulerVisible)
                    Positioned(
                      right: _device.isMobile ? 0 : 4,
                      top:
                          FloatingBarFrame.contentTopOf(
                            context,
                            _navigationBarHeight,
                          ) +
                          8,
                      bottom:
                          8 + FloatingPanels.contentInsetsOf(context).bottom,
                      child: LetterRuler(
                        reversed: reversed,
                        haptics: _device.isMobile,
                        colorScheme: ref
                            .watch(artworkSchemeProvider)
                            .valueOrNull,
                        onLetterSelected: onLetterSelected,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _pageScaffold({
    required bool rulerVisible,
  }) => NotificationListener<ScrollNotification>(
    onNotification: _onScrollNotification,
    child: ScrollablePageScaffold(
      controller: _scrollController,
      useGradientBackground: true,
      showScrollbar: !rulerVisible,
      navigationBar: PageNavigationBar(
        height: _navigationBarHeight,
        horizontalPadding: _device.isMobile ? 16 : 30,
        child: _navigationBarContent(),
      ),
      loadMoreData: loadMore,
      contentPadding: EdgeInsets.only(
        left: _device.isMobile ? 16 : 30,
        right: _device.isMobile
            ? (rulerVisible ? 16 + LetterRuler.defaultWidth : 16)
            : (rulerVisible ? 38 : 30),
        bottom: 30,
      ),
      slivers: [
        ValueListenableBuilder(
          valueListenable: searchQuery,
          builder: (context, query, child) {
            if (query.isEmpty) {
              return SliverMainAxisGroup(
                slivers: [_smartPlaylists(), _moods(), _libraryList()],
              );
            }

            return Consumer(
              builder: (context, ref, child) => SearchResultsSliver(
                isPending: query != (ref.watch(searchProvider)?.trim() ?? ''),
              ),
            );
          },
        ),
      ],
    ),
  );

  Widget _moods() => ValueListenableBuilder(
    valueListenable: currentView,
    builder: (context, view, child) => Consumer(
      builder: (context, ref, child) {
        final moods = ref.watch(moodPlaylistsProvider).valueOrNull ?? const [];
        if (view != ItemList.playlists || moods.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ItemCarousel(
              title: S.of(context).moods,
              items: AsyncValue.data(moods),
              device: _device,
              onItemTap: _onPlaylistTap,
              onPlayPressed: (item) =>
                  onPlaySetPressed(item, ItemList.playlists),
              optionsBuilder: (context, item) => contextMenuActions(
                context,
                ref,
                item,
                scope: ContextMenuScope.browse,
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _smartPlaylists() => ValueListenableBuilder(
    valueListenable: currentView,
    builder: (context, view, child) => Consumer(
      builder: (context, ref, child) {
        final smart = ref.watch(smartPlaylistItemsProvider);
        if (view != ItemList.playlists || smart.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ItemCarousel(
              title: S.of(context).smartPlaylists,
              items: AsyncValue.data(smart),
              device: _device,
              onItemTap: _onPlaylistTap,
              onPlayPressed: (item) =>
                  onPlaySetPressed(item, ItemList.playlists),
              optionsBuilder: (context, item) => contextMenuActions(
                context,
                ref,
                item,
                scope: ContextMenuScope.browse,
              ),
            ),
          ),
        );
      },
    ),
  );

  Future<void> _onCreateSmartPlaylist() async {
    final created = await showSmartPlaylistEditor(context);
    if (created == null || !mounted) return;
    _onPlaylistTap(created.item);
  }

  Widget _libraryList() => ValueListenableBuilder(
    valueListenable: currentView,
    builder: (context, value, child) => Consumer(
      builder: (context, ref, child) {
        final provider = ref.watch(itemListProvider(value));
        return provider.when(
          data: (list) {
            if (value == ItemList.songs) {
              final currentSongId = ref.watch(
                barSongProvider.select((song) => song?.id),
              );
              return SliverFixedExtentList.builder(
                key: _listKey,
                itemExtent: _rowExtent,
                itemBuilder: (context, index) {
                  final song = itemAt(value, list, index);
                  if (song == null) return SongRowShimmer(device: _device);
                  return SongRowView(
                    song: song,
                    isPlaying: currentSongId == song.id,
                    onTap: (song) => onSongTap(song, list.items),
                    onLikePressed: onSongLikePressed,
                    onRatingChanged: onSongRated,
                    optionsBuilder: (context) => contextMenuActions(
                      context,
                      ref,
                      song,
                      scope: ContextMenuScope.browse,
                      onLike: onSongLikePressed,
                    ),
                  );
                },
                itemCount: list.length,
              );
            }
            void onItemTap(LibraryItem item) => switch (value) {
              ItemList.albums => _onAlbumTap(item),
              ItemList.artists => _onArtistTap(item),
              ItemList.genres => _onGenreTap(item),
              ItemList.playlists => _onPlaylistTap(item),
              ItemList.songs => null,
            };
            List<ContextMenuAction> optionsFor(
              BuildContext context,
              LibraryItem item,
            ) => [
              if (value == ItemList.playlists)
                ContextMenuAction(
                  entry: ContextMenuEntry.deletePlaylist,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(S.of(context).deletePlaylist),
                  run: () => onDeletePlaylist(item),
                ),
              ...contextMenuActions(
                context,
                ref,
                item,
                scope: ContextMenuScope.browse,
                onLike: (item) => onItemLikePressed(item, value),
              ),
            ];

            if (ref.watch(browseLayoutProvider) == BrowseLayout.rows) {
              return SliverFixedExtentList.builder(
                key: _listKey,
                itemExtent: _rowExtent,
                itemBuilder: (context, index) {
                  final item = itemAt(value, list, index);
                  if (item == null) return SongRowShimmer(device: _device);
                  return ItemRowView(
                    item: item,
                    onTap: onItemTap,
                    onPlayPressed: (item) => onPlaySetPressed(item, value),
                    optionsBuilder: (context) => optionsFor(context, item),
                  );
                },
                itemCount: list.length,
              );
            }

            return SliverGrid.builder(
              key: _listKey,
              gridDelegate: AlbumCardMetrics.gridDelegate(_device),
              itemBuilder: (context, index) {
                final item = itemAt(value, list, index);
                if (item == null) {
                  return AlbumCardShimmer(
                    width: AlbumCardMetrics.width(_device),
                    device: _device,
                  );
                }
                return AlbumView(
                  album: item,
                  onTap: (item) => switch (value) {
                    ItemList.albums => _onAlbumTap(item),
                    ItemList.artists => _onArtistTap(item),
                    ItemList.genres => _onGenreTap(item),
                    ItemList.playlists => _onPlaylistTap(item),
                    ItemList.songs => null,
                  },
                  onPlayPressed: (value == ItemList.songs)
                      ? null
                      : (item) => onPlaySetPressed(item, value),
                  optionsBuilder: (context) => optionsFor(context, item),
                );
              },
              itemCount: list.length,
            );
          },
          error: (error, stackTrace) => SliverToBoxAdapter(
            child: ref.watch(isOfflineProvider)
                ? OfflineNotice(
                    message: S.of(context).offlineLibraryNotice,
                    showDownloadsLink: true,
                  )
                : Text(error.toString()),
          ),
          loading: () =>
              (value == ItemList.songs ||
                  ref.watch(browseLayoutProvider) == BrowseLayout.rows)
              ? SliverToBoxAdapter(
                  child: SongRowsShimmer(device: _device, count: 8),
                )
              : AlbumCardsGridShimmer(device: _device),
        );
      },
    ),
  );

  @override
  void dispose() {
    _scrollController.dispose();
    _searchAnimation.dispose();
    _iconsReveal.dispose();
    _searchOpened.dispose();
    _searchController.dispose();
    _searchFocusNode
      ..removeListener(_onSearchFocusChanged)
      ..dispose();
    super.dispose();
  }

  Widget _pageViewToggle() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 12,
      children: [
        for (final value in ref.watch(visibleBrowseTabsProvider))
          ValueListenableBuilder(
            valueListenable: currentView,
            builder: (context, shown, child) => value == ItemList.artists
                ? _artistsChip(isSelected: value == shown)
                : _viewChip(
                    label: _viewLabels[value] ?? '???',
                    isSelected: value == shown,
                    onPressed: () => currentView.value = value,
                  ),
          ),
      ],
    ),
  );

  Widget _viewChip({
    required String label,
    required bool isSelected,
    required VoidCallback onPressed,
  }) => AppChip(
    label: Text(label),
    selected: isSelected,
    onPressed: onPressed,
  );

  Widget _artistsChip({required bool isSelected}) => Consumer(
    builder: (context, ref, child) {
      final supported = ref.watch(serverCapabilitiesProvider).artistScopes;
      if (supported.length < 2) {
        return _viewChip(
          label: _viewLabels[ItemList.artists] ?? '???',
          isSelected: isSelected,
          onPressed: () => currentView.value = ItemList.artists,
        );
      }
      final scope = ref.watch(effectiveArtistScopeProvider);
      return AnchoredDropdown(
        controller: _artistScope,
        alignment: DropAlignment.anchorCenter,
        menuBuilder: (context) => _artistScopeMenu(supported, scope),
        child: InputChip(
          mouseCursor: WidgetStateMouseCursor.clickable,
          label: Text(_artistScopeLabel(scope)),
          labelStyle: AppChip.labelStyle(context, selected: isSelected),
          deleteIconColor: AppChip.labelColor(context, selected: isSelected),
          labelPadding: const EdgeInsets.only(left: 11, right: 3),
          shape: AppChip.shape,
          backgroundColor: AppChip.color(context, selected: isSelected),
          onPressed: () => currentView.value = ItemList.artists,
          deleteIcon: const Icon(Icons.expand_more, size: 16),
          deleteButtonTooltipMessage: S.of(context).chooseWhichArtistsToBrowse,
          onDeleted: _artistScope.toggle,
        ),
      );
    },
  );

  Widget _artistScopeMenu(Set<ArtistScope> supported, ArtistScope selected) =>
      Consumer(
        builder: (context, ref, child) => Material(
          key: const Key('artist-scope-menu'),
          color: _theme.canvasColor,
          elevation: 8,
          borderRadius: BorderRadius.circular(6),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                for (final scope in ArtistScope.values)
                  if (supported.contains(scope))
                    InkWell(
                      mouseCursor: WidgetStateMouseCursor.clickable,
                      onTap: () {
                        ref
                            .read(appSettingsProvider.notifier)
                            .setValue(AppSetting.artistBrowseScope, scope.name);
                        currentView.value = ItemList.artists;
                        _artistScope.close();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: Text(
                          _artistScopeLabel(scope),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            color: scope == selected
                                ? _theme.colorScheme.primary
                                : _theme.colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );

  String _artistScopeLabel(ArtistScope scope) => switch (scope) {
    ArtistScope.albumArtists => S.of(context).albumArtists,
    ArtistScope.allArtists => S.of(context).artists,
  };

  Widget _filterButton() => ValueListenableBuilder(
    valueListenable: currentView,
    builder: (context, view, child) => Consumer(
      builder: (context, ref, child) {
        final filter = ref.watch(filterProvider);
        final albumRatingSort = ref.watch(
          serverCapabilitiesProvider.select((c) => c.albumRatingSort),
        );
        final albumPlayedSort = ref.watch(
          serverCapabilitiesProvider.select((c) => c.albumPlayedSort),
        );
        final artistRatingSort = ref.watch(
          serverCapabilitiesProvider.select((c) => c.artistRatingSort),
        );
        return AppDropdown<EntityFilter>(
          icon: Icons.sort,
          iconSize: _headerIconSize,
          value: filter.orderBy,
          onChanged: applySort,
          entries: [
            for (final value in view.sortOptions(
              albumRatingSort: albumRatingSort,
              albumPlayedSort: albumPlayedSort,
              artistRatingSort: artistRatingSort,
            ))
              AppDropdownEntry(
                value: value,
                label: value.label,
                trailingBuilder: (color) => Icon(
                  filter.desc ? Icons.arrow_upward : Icons.arrow_downward,
                  color: color,
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _layoutButton() => ValueListenableBuilder(
    valueListenable: currentView,
    builder: (context, currentView, child) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 100),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: child,
      ),
      child: currentView == ItemList.songs
          ? _shuffleAllButton()
          : _layoutDropdown(),
    ),
  );

  Widget _shuffleAllButton() => Consumer(
    builder: (context, ref, child) {
      final busy = ref.watch(setPlaybackProvider) != null;
      return HoverIconButton(
        onPressed: busy ? null : () => unawaited(onShuffleAll()),
        iconSize: _headerIconSize ?? 24,
        color: Theme.of(context).colorScheme.onPrimary,
        tooltip: S.of(context).playShuffle,
        icon: const Icon(JPlayer.mix),
      );
    },
  );

  Widget _layoutDropdown() => Consumer(
    builder: (context, ref, child) {
      final layout = ref.watch(browseLayoutProvider);
      return AppDropdown<BrowseLayout>(
        icon: _layoutIcon(layout),
        iconSize: _headerIconSize,
        value: layout,
        onChanged: (value) => ref
            .read(appSettingsProvider.notifier)
            .setValue(AppSetting.browseLayout, value.name),
        entries: [
          for (final value in BrowseLayout.values)
            AppDropdownEntry(
              value: value,
              label: _layoutLabel(value),
              leadingBuilder: (color) =>
                  Icon(_layoutIcon(value), size: 18, color: color),
            ),
        ],
      );
    },
  );

  IconData _layoutIcon(BrowseLayout layout) => switch (layout) {
    BrowseLayout.cards => Icons.grid_view,
    BrowseLayout.rows => Icons.view_list,
  };

  String _layoutLabel(BrowseLayout layout) => switch (layout) {
    BrowseLayout.cards => S.of(context).cards,
    BrowseLayout.rows => S.of(context).rows,
  };

  Widget _navigationBarContent() => LayoutBuilder(
    builder: (context, constraints) {
      final fullWidth = constraints.maxWidth;
      final collapsedLeft =
          fullWidth - _searchTrailingWidth - _searchButtonWidth;
      final collapsedTop = _device.isMobile
          ? (_iconRowHeight - _searchFieldHeight) / 2
          : (_navigationBarHeight - _searchFieldHeight) / 2;
      final expandedTop = (_navigationBarHeight - _searchFieldHeight) / 2;

      return AnimatedBuilder(
        animation: _searchExpansion,
        builder: (context, child) {
          final progress = _searchExpansion.value.clamp(0.0, 1.0);
          return Stack(
            children: [
              if (progress < 1)
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: progress > 0,
                    child: Opacity(
                      opacity: 1 - progress,
                      child: _device.isMobile
                          ? _mobileBarRows()
                          : _desktopBarRow(),
                    ),
                  ),
                ),
              if (progress > 0)
                Positioned(
                  left: collapsedLeft * (1 - progress),
                  right: _searchTrailingWidth * (1 - progress),
                  top: collapsedTop + (expandedTop - collapsedTop) * progress,
                  height: _searchFieldHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: progress < 1
                        ? _collapsingSearchField()
                        : _searchField(),
                  ),
                ),
            ],
          );
        },
      );
    },
  );

  Widget _desktopBarRow() => Row(
    children: [
      Expanded(child: _pageViewToggle()),
      _addButton(),
      _searchButton(),
      _layoutButton(),
      _filterButton(),
      if (!_floatingBar) ...[
        const SizedBox(width: 12),
        LibrarySelectorButton(size: _device.isMobile ? 32 : 40),
        const SizedBox(width: 12),
        UpdatifyBell(
          isDesktop: _device.isDesktop,
          iconSize: _device.isDesktop ? 24 : 28,
        ),
      ],
    ],
  );

  Widget _mobileBarRows() => Column(
    children: [
      SizedBox(
        height: _iconRowHeight,
        child: Row(
          children: [
            LibrarySelectorButton(
              size: _device.isMobile ? 32 : 40,
              showName: true,
              maxNameWidth: _device.isMobile ? 110 : 180,
            ),
            const Spacer(),
            _revealFromBell(slotsFromBell: 4, child: _addButton()),
            _revealFromBell(slotsFromBell: 3, child: _searchButton()),
            _revealFromBell(slotsFromBell: 2, child: _layoutButton()),
            _revealFromBell(slotsFromBell: 1, child: _filterButton()),
            UpdatifyBell(isDesktop: _device.isDesktop),
          ],
        ),
      ),
      const SizedBox(height: _barRowsSpacing),
      SizedBox(
        height: _chipsRowHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: _pageViewToggle(),
        ),
      ),
    ],
  );

  double? get _headerIconSize => _device.isDesktop ? 20 : null;

  Widget _searchButton() => HoverIconButton(
    onPressed: _openSearch,
    iconSize: _headerIconSize ?? 24,
    color: Theme.of(context).colorScheme.onPrimary,
    tooltip: S.of(context).search,
    icon: const Icon(JPlayer.search),
  );

  Widget _collapsingSearchField() => Container(
    height: 42,
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    color: AppColors.from(context).subtle(0.24),
    child: const Icon(JPlayer.search),
  );

  Widget _searchField() => TextField(
    controller: _searchController,
    focusNode: _searchFocusNode,
    onChanged: onSearchChanged,
    keyboardType: TextInputType.text,
    textInputAction: TextInputAction.search,
    style: const TextStyle(fontSize: 16, height: 1.2),
    decoration: InputDecoration(
      filled: true,
      fillColor: AppColors.from(context).subtle(0.24),
      isDense: true,
      contentPadding: const EdgeInsets.all(9),
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(40),
      ),
      prefixIcon: const Icon(JPlayer.search),
      suffixIcon: IconButton(
        onPressed: () {
          if (_searchController.text.isEmpty) {
            _closeSearch();
          } else {
            _searchController.clear();
            onSearchChanged('');
          }
        },
        padding: EdgeInsets.zero,
        icon: const Icon(JPlayer.close),
      ),
      hintText: S.of(context).search,
    ),
  );

  Widget _addButton() => ValueListenableBuilder(
    valueListenable: currentView,
    builder: (context, currentView, child) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 100),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: child,
      ),
      child: switch (currentView) {
        ItemList.playlists => AppDropdown<bool>(
          icon: Icons.add,
          iconSize: _headerIconSize ?? 24,
          value: null,
          onChanged: (smart) => smart
              ? unawaited(_onCreateSmartPlaylist())
              : _onCreateNewPlaylist(),
          entries: [
            AppDropdownEntry(value: false, label: S.of(context).newPlaylist),
            AppDropdownEntry(
              value: true,
              label: S.of(context).newSmartPlaylist,
            ),
          ],
        ),
        _ => const SizedBox.shrink(),
      },
    ),
  );
}

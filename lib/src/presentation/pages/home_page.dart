import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/dev_tools_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _iconRowHeight = 48.0;

  late DeviceType _device;

  double get _horizontalPadding => _device.isMobile ? 16 : 30;

  double get _navigationBarHeight => _device.isMobile ? _iconRowHeight : 100;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  List<ContextMenuAction> Function(BuildContext, LibraryItem) _cardOptions(
    ProviderOrFamily provider,
  ) =>
      (context, item) => contextMenuActions(
        context,
        ref,
        item,
        scope: ContextMenuScope.browse,
        onLike: (item) async {
          await toggleFavourite(ref, item);
          ref.invalidate(provider);
        },
      );

  List<ContextMenuAction> _setOptions(BuildContext context, LibraryItem item) =>
      contextMenuActions(context, ref, item, scope: ContextMenuScope.browse);

  List<ContextMenuAction> _jumpBackInOptions(
    BuildContext context,
    LibraryItem item,
  ) => contextMenuActions(
    context,
    ref,
    item,
    scope: ContextMenuScope.browse,
    finishedListening: true,
  );

  void _onAlbumTap(LibraryItem album) {
    context.open(AlbumDestination(album));
  }

  void _onPlaylistTap(LibraryItem playlist) {
    if (isLikedSongsId(playlist.id)) {
      context.open(const FavouriteSongsDestination());
      return;
    }
    if (isOnRepeatId(playlist.id)) {
      context.open(const OnRepeatDestination());
      return;
    }
    ref.read(currentPlaylistProvider.notifier).setPlaylist(playlist);
    context.open(PlaylistDestination(playlist));
  }

  Future<void> _onPlay(LibraryItem item) => _play(
    item,
    () => ref.read(setPlaybackProvider.notifier).playItem(item),
  );

  Future<void> _play(
    LibraryItem item,
    Future<SetPlaybackResult> Function() action,
  ) async {
    final result = await action();
    if (result == SetPlaybackResult.empty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nothing to play in "${item.name}"')),
      );
    }
  }

  void _onGeneratedPlaylistTap(LibraryItem playlist) =>
      context.open(GeneratedPlaylistDestination(playlist));

  Widget? _mixCover(LibraryItem item) {
    final songs = ref.watch(mixCoverSongsProvider(item.id));
    if (songs == null) return null;
    final imageService = ref.read(imageServiceProvider);
    return CoverMosaic.sized(
      images: [
        for (final song in songs)
          (size) => imageService.itemImage(song, size: size),
      ],
    );
  }

  Widget _regenerateButton() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        onPressed: () => unawaited(
          ref.read(todaysPlaylistsProvider.notifier).forgetToday(),
        ),
        icon: const Icon(Icons.delete_outline),
        iconSize: 20,
        tooltip: 'Forget mixes, restart to re-sync (debug)',
        color: Theme.of(context).colorScheme.onPrimary,
      ),
      IconButton(
        onPressed: () =>
            unawaited(ref.read(todaysPlaylistsProvider.notifier).regenerate()),
        icon: const Icon(Icons.refresh),
        iconSize: 20,
        tooltip: 'Rebuild mixes (debug)',
        color: Theme.of(context).colorScheme.onPrimary,
      ),
    ],
  );

  Widget _playlistSortButton() {
    final sort = ref.watch(homePlaylistSortProvider);
    return AppDropdown<EntityFilter>(
      icon: Icons.sort,
      iconSize: _device.isDesktop ? 20 : null,
      value: sort.orderBy,
      onChanged: (value) => ref
          .read(appSettingsProvider.notifier)
          .setHomePlaylistSort(sort.select(value)),
      entries: [
        for (final value in ItemList.playlists.sortOptions())
          AppDropdownEntry(
            value: value,
            label: value.label,
            trailingBuilder: (color) => Icon(
              sort.desc ? Icons.arrow_upward : Icons.arrow_downward,
              color: color,
            ),
          ),
      ],
    );
  }

  void _onRecentlyPlayedTap(LibraryItem item) {
    if (!isInstantMixId(item.id)) return _onAlbumTap(item);
    ref.read(instantMixesProvider.notifier).touch(item.id);
    context.open(InstantMixDestination(item));
  }

  void _onResumeItemTap(LibraryItem item) {
    switch (item.kind) {
      case ItemKind.artist:
        context.open(ArtistDestination(item));
      case ItemKind.playlist when isInstantMixId(item.id):
        _onRecentlyPlayedTap(item);
      case ItemKind.playlist:
        _onPlaylistTap(item);
      case ItemKind.album ||
          ItemKind.song ||
          ItemKind.genre ||
          ItemKind.library ||
          ItemKind.unknown:
        _onAlbumTap(item);
    }
  }

  Future<void> _onResume(LibraryItem item) async {
    final point = ref.read(resumePointProvider(item.id));
    if (point == null) return;
    await resumeSet(context, ref, point);
  }

  void _onFavouriteTap(LibraryItem item) =>
      item.kind == ItemKind.playlist ? _onPlaylistTap(item) : _onAlbumTap(item);

  void _onFavouritesTap() => context.open(const FavouritesDestination());

  void _onPlaylistsTap() {
    ref.read(browseViewRequestProvider.notifier).state = ItemList.playlists;
    context.open(const BrowseDestination());
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = ref.watch(isOfflineProvider);
    final resumePoints = ref.watch(jumpBackInProvider);
    final playlists = ref.watch(homePlaylistCardsProvider);

    return ScrollablePageScaffold(
      useGradientBackground: true,
      navigationBar: FloatingPanels.enabled(context)
          ? null
          : PageNavigationBar(
              height: _navigationBarHeight,
              horizontalPadding: _horizontalPadding,
              child: Row(
                children: [
                  LibrarySelectorButton(
                    size: _device.isMobile ? 32 : 40,
                    showName: true,
                  ),
                  const Spacer(),
                  if (ref.watch(
                    settingProvider(AppSetting.offlineModeToggle),
                  )) ...[
                    OfflineModeButton(iconSize: _device.isDesktop ? 24 : 28),
                    const SizedBox(width: 12),
                  ],
                  if (!_device.isDesktop &&
                      ref.watch(settingProvider(AppSetting.pinsEnabled))) ...[
                    const PinnedItemsButton(),
                    const SizedBox(width: 12),
                  ],
                  UpdatifyBell(
                    isDesktop: _device.isDesktop,
                    iconSize: _device.isDesktop ? 24 : 28,
                  ),
                  if (!_device.isDesktop &&
                      ref.watch(settingProvider(AppSetting.multiUser))) ...[
                    const SizedBox(width: 12),
                    const SwitchUserButton(),
                  ],
                ],
              ),
            ),
      contentPadding: EdgeInsets.only(
        top: FloatingPanels.enabled(context) ? FloatingPanels.margin + 30 : 0,
        bottom: 30,
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SeasonalGreeting(horizontalPadding: _horizontalPadding),
        ),
        if (isOffline)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
              child: OfflineNotice(
                message:
                    "You're offline. Your library will be back "
                    'once the server is reachable.',
                showDownloadsLink: true,
              ),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: ItemCarousel(
              title: 'Recently added',
              santaHat: true,
              items: ref.watch(recentlyAddedAlbumsProvider),
              device: _device,
              horizontalPadding: _horizontalPadding,
              onItemTap: _onAlbumTap,
              onPlayPressed: _onPlay,
              optionsBuilder: _cardOptions(recentlyAddedAlbumsProvider),
              onRetry: () => ref.invalidate(recentlyAddedAlbumsProvider),
              onRefresh: () => ref.refresh(recentlyAddedAlbumsProvider.future),
            ),
          ),
          if (!ref.watch(settingProvider(AppSetting.recentReleasesHidden)))
            SliverToBoxAdapter(
              child: ReleaseCardStrip(
                title: 'Recent releases',
                items: ref.watch(recentReleasesProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onAlbumTap,
                onPlayPressed: _onPlay,
                optionsBuilder: _cardOptions(recentReleasesProvider),
                onRetry: () => ref.invalidate(recentReleasesProvider),
              ),
            ),
          if (!ref.watch(
            settingProvider(AppSetting.generatedPlaylistsDisabled),
          ))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Made for you',
                items: ref.watch(todaysPlaylistItemsProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onGeneratedPlaylistTap,
                onPlayPressed: _onPlay,
                coverBuilder: _mixCover,
                optionsBuilder: _setOptions,
                onRetry: () => ref.invalidate(todaysPlaylistsProvider),
                trailing: ref.watch(devToolsEnabledProvider)
                    ? _regenerateButton()
                    : null,
              ),
            ),
          if (resumePoints.isNotEmpty)
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Jump back in',
                items: AsyncValue.data([
                  for (final point in resumePoints) point.item,
                ]),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onResumeItemTap,
                onPlayPressed: _onResume,
                coverBuilder: _mixCover,
                optionsBuilder: _jumpBackInOptions,
              ),
            ),
          if (!ref.watch(settingProvider(AppSetting.recentlyPlayedHidden)))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Recently played',
                items: ref.watch(recentlyPlayedItemsProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onRecentlyPlayedTap,
                onPlayPressed: _onPlay,
                coverBuilder: _mixCover,
                optionsBuilder: _cardOptions(recentlyPlayedAlbumsProvider),
                onRetry: () => ref.invalidate(recentlyPlayedAlbumsProvider),
                onRefresh: () =>
                    ref.refresh(recentlyPlayedAlbumsProvider.future),
              ),
            ),
          if (!ref.watch(settingProvider(AppSetting.favouritesHidden)))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Favourites',
                items: ref.watch(homeFavouritesProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onFavouriteTap,
                onPlayPressed: _onPlay,
                onTitleTap: _onFavouritesTap,
                optionsBuilder: _cardOptions(homeFavouritesProvider),
                onRetry: ref.read(homeActionsProvider).refreshFavourites,
                onRefresh: ref.read(homeActionsProvider).reloadFavourites,
              ),
            ),
          SliverToBoxAdapter(
            child: ItemCarousel(
              title: 'Playlists',
              items: playlists,
              onTitleTap: _onPlaylistsTap,
              device: _device,
              horizontalPadding: _horizontalPadding,
              onItemTap: _onPlaylistTap,
              onPlayPressed: _onPlay,
              optionsBuilder: _cardOptions(homePlaylistsProvider),
              onRetry: () => ref.invalidate(homePlaylistsProvider),
              onRefresh: () => ref.refresh(homePlaylistsProvider.future),
              trailing: (playlists.valueOrNull?.isNotEmpty ?? false)
                  ? _playlistSortButton()
                  : null,
            ),
          ),
          SliverToBoxAdapter(
            child: ItemCarousel(
              title: 'Frequently played',
              items: ref.watch(frequentlyPlayedAlbumsProvider),
              device: _device,
              horizontalPadding: _horizontalPadding,
              onItemTap: _onAlbumTap,
              onPlayPressed: _onPlay,
              optionsBuilder: _cardOptions(frequentlyPlayedAlbumsProvider),
              onRetry: () => ref.invalidate(frequentlyPlayedAlbumsProvider),
              onRefresh: () =>
                  ref.refresh(frequentlyPlayedAlbumsProvider.future),
            ),
          ),
        ],
      ],
    );
  }
}

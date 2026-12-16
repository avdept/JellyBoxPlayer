import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/home_sections.dart';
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

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _section(HomeSection section) {
    List<ContextMenuAction> options(BuildContext context, LibraryItem item) =>
        contextMenuActions(
          context,
          ref,
          item,
          scope: ContextMenuScope.browse,
          onLike: section.onLike,
          finishedListening: section.finishedListening,
        );

    if (section.id == HomeSectionId.recentReleases) {
      return ReleaseCardStrip(
        title: section.title,
        items: section.items,
        device: _device,
        horizontalPadding: _horizontalPadding,
        onItemTap: (item) => section.open(context, item),
        onPlayPressed: section.onPlay,
        optionsBuilder: options,
        onRetry: section.onRetry,
      );
    }
    final onTitleTap = section.onTitleTap;
    return ItemCarousel(
      title: section.title,
      santaHat: section.id == HomeSectionId.recentlyAdded,
      items: section.items,
      device: _device,
      horizontalPadding: _horizontalPadding,
      onItemTap: (item) => section.open(context, item),
      onPlayPressed: section.onPlay,
      onTitleTap: onTitleTap == null ? null : () => onTitleTap(context),
      coverBuilder: section.usesMixCover ? _mixCover : null,
      optionsBuilder: options,
      onRetry: section.onRetry,
      onRefresh: section.onRefresh,
      trailing: switch (section.id) {
        HomeSectionId.madeForYou =>
          ref.watch(devToolsEnabledProvider) ? _regenerateButton() : null,
        HomeSectionId.playlists =>
          (section.items.valueOrNull?.isNotEmpty ?? false)
              ? _playlistSortButton()
              : null,
        _ => null,
      },
    );
  }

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

  @override
  Widget build(BuildContext context) {
    final isOffline = ref.watch(isOfflineProvider);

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
        else
          for (final section in homeSections(ref, notify: _notify))
            SliverToBoxAdapter(child: _section(section)),
      ],
    );
  }
}

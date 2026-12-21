import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/item_actions.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';

enum HomeSectionId {
  recentlyAdded,
  recentReleases,
  madeForYou,
  jumpBackIn,
  recentlyPlayed,
  favourites,
  moods,
  playlists,
  frequentlyPlayed,
}

typedef HomeSection = ({
  HomeSectionId id,
  String title,
  AsyncValue<List<LibraryItem>> items,
  void Function(BuildContext context, LibraryItem item) open,
  Future<void> Function(LibraryItem item) onPlay,
  Future<void> Function(LibraryItem item)? onLike,
  void Function(BuildContext context)? onTitleTap,
  VoidCallback? onRetry,
  Future<void> Function()? onRefresh,
  bool usesMixCover,
  bool finishedListening,
});

Destination homeDestination(HomeSectionId section, LibraryItem item) {
  Destination playlist() {
    if (isLikedSongsId(item.id)) return const FavouriteSongsDestination();
    if (isOnRepeatId(item.id)) return const OnRepeatDestination();
    return PlaylistDestination(item);
  }

  Destination albumOrMix() => isInstantMixId(item.id)
      ? InstantMixDestination(item)
      : AlbumDestination(item);

  return switch (section) {
    HomeSectionId.recentlyAdded ||
    HomeSectionId.recentReleases ||
    HomeSectionId.frequentlyPlayed => AlbumDestination(item),
    HomeSectionId.madeForYou => GeneratedPlaylistDestination(item),
    HomeSectionId.playlists || HomeSectionId.moods => playlist(),
    HomeSectionId.favourites =>
      item.kind == ItemKind.playlist ? playlist() : AlbumDestination(item),
    HomeSectionId.recentlyPlayed => albumOrMix(),
    HomeSectionId.jumpBackIn => switch (item.kind) {
      ItemKind.artist => ArtistDestination(item),
      ItemKind.playlist when isInstantMixId(item.id) => albumOrMix(),
      ItemKind.playlist => playlist(),
      _ => AlbumDestination(item),
    },
  };
}

List<HomeSection> homeSections(
  WidgetRef ref, {
  required void Function(String message) notify,
}) {
  void Function(BuildContext, LibraryItem) opener(HomeSectionId section) =>
      (context, item) {
        final destination = homeDestination(section, item);
        switch (destination) {
          case InstantMixDestination():
            ref.read(instantMixesProvider.notifier).touch(item.id);
          case PlaylistDestination():
            ref.read(currentPlaylistProvider.notifier).setPlaylist(item);
          default:
        }
        context.open(destination);
      };

  Future<void> play(LibraryItem item) async {
    final result = await ref.read(setPlaybackProvider.notifier).playItem(item);
    if (result == SetPlaybackResult.empty) {
      notify(S.current.nothingToPlayIn(item.name));
    }
  }

  Future<void> resume(LibraryItem item) async {
    final point = ref.read(resumePointProvider(item.id));
    if (point == null) return;
    if (!await resumeSetPlayback(ref, point)) {
      notify(S.current.nothingToResumeIn(point.item.name));
    }
  }

  Future<void> Function(LibraryItem) liker(ProviderOrFamily provider) =>
      (item) async {
        await toggleFavourite(ref, item);
        ref.invalidate(provider);
      };

  HomeSection section(
    HomeSectionId id,
    String title,
    AsyncValue<List<LibraryItem>> items, {
    ProviderOrFamily? likes,
    Future<void> Function(LibraryItem item)? onPlay,
    void Function(BuildContext context)? onTitleTap,
    VoidCallback? onRetry,
    Future<void> Function()? onRefresh,
    bool usesMixCover = false,
    bool finishedListening = false,
  }) => (
    id: id,
    title: title,
    items: items,
    open: opener(id),
    onPlay: onPlay ?? play,
    onLike: likes == null ? null : liker(likes),
    onTitleTap: onTitleTap,
    onRetry: onRetry,
    onRefresh: onRefresh,
    usesMixCover: usesMixCover,
    finishedListening: finishedListening,
  );

  bool shown(AppSetting hidden) => !ref.watch(settingProvider(hidden));

  final resumePoints = ref.watch(jumpBackInProvider);
  final moods = ref.watch(moodPlaylistsProvider).valueOrNull ?? const [];

  return [
    section(
      HomeSectionId.recentlyAdded,
      S.current.recentlyAdded,
      ref.watch(recentlyAddedAlbumsProvider),
      likes: recentlyAddedAlbumsProvider,
      onRetry: () => ref.invalidate(recentlyAddedAlbumsProvider),
      onRefresh: () => ref.refresh(recentlyAddedAlbumsProvider.future),
    ),
    if (shown(AppSetting.recentReleasesHidden))
      section(
        HomeSectionId.recentReleases,
        S.current.recentReleases,
        ref.watch(recentReleasesProvider),
        likes: recentReleasesProvider,
        onRetry: () => ref.invalidate(recentReleasesProvider),
      ),
    if (shown(AppSetting.generatedPlaylistsDisabled))
      section(
        HomeSectionId.madeForYou,
        S.current.madeForYou,
        ref.watch(todaysPlaylistItemsProvider),
        onRetry: () => ref.invalidate(todaysPlaylistsProvider),
        usesMixCover: true,
      ),
    if (resumePoints.isNotEmpty)
      section(
        HomeSectionId.jumpBackIn,
        S.current.jumpBackIn,
        AsyncValue.data([for (final point in resumePoints) point.item]),
        onPlay: resume,
        usesMixCover: true,
        finishedListening: true,
      ),
    if (shown(AppSetting.recentlyPlayedHidden))
      section(
        HomeSectionId.recentlyPlayed,
        S.current.recentlyPlayed,
        ref.watch(recentlyPlayedItemsProvider),
        likes: recentlyPlayedAlbumsProvider,
        onRetry: () => ref.invalidate(recentlyPlayedAlbumsProvider),
        onRefresh: () => ref.refresh(recentlyPlayedAlbumsProvider.future),
        usesMixCover: true,
      ),
    if (shown(AppSetting.favouritesHidden))
      section(
        HomeSectionId.favourites,
        S.current.favourites,
        ref.watch(homeFavouritesProvider),
        likes: homeFavouritesProvider,
        onTitleTap: (context) => context.open(const FavouritesDestination()),
        onRetry: ref.read(homeActionsProvider).refreshFavourites,
        onRefresh: ref.read(homeActionsProvider).reloadFavourites,
      ),
    if (moods.isNotEmpty)
      section(
        HomeSectionId.moods,
        S.current.moods,
        AsyncValue.data(moods),
        onRetry: () => ref.invalidate(moodPlaylistsProvider),
        onRefresh: () => ref.refresh(moodPlaylistsProvider.future),
      ),
    section(
      HomeSectionId.playlists,
      S.current.playlists,
      ref.watch(homePlaylistCardsProvider),
      likes: homePlaylistsProvider,
      onTitleTap: (context) {
        ref.read(browseViewRequestProvider.notifier).state = ItemList.playlists;
        context.open(const BrowseDestination());
      },
      onRetry: () => ref.invalidate(homePlaylistsProvider),
      onRefresh: () => ref.refresh(homePlaylistsProvider.future),
    ),
    section(
      HomeSectionId.frequentlyPlayed,
      S.current.frequentlyPlayed,
      ref.watch(frequentlyPlayedAlbumsProvider),
      likes: frequentlyPlayedAlbumsProvider,
      onRetry: () => ref.invalidate(frequentlyPlayedAlbumsProvider),
      onRefresh: () => ref.refresh(frequentlyPlayedAlbumsProvider.future),
    ),
  ];
}

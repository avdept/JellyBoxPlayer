import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/platform/tv_home_channel.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/home_sections.dart';
import 'package:jplayer/src/presentation/shell/item_actions.dart';
import 'package:jplayer/src/presentation/tv/tv_tokens.dart';
import 'package:jplayer/src/presentation/tv/widgets/widgets.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class TvHomePage extends ConsumerStatefulWidget {
  const TvHomePage({super.key});

  @override
  ConsumerState<TvHomePage> createState() => _TvHomePageState();
}

class _TvHomePageState extends ConsumerState<TvHomePage> {
  @override
  void initState() {
    super.initState();
    ref
      ..listenManual(
        recentlyAddedAlbumsProvider,
        (_, _) => _publishHomeChannel(),
        fireImmediately: true,
      )
      ..listenManual(artistDisplayProvider, (_, _) => _publishHomeChannel());
  }

  void _publishHomeChannel() {
    final albums = ref.read(recentlyAddedAlbumsProvider).valueOrNull;
    if (albums == null) return;
    unawaited(
      TvHomeChannel.publishRecentlyAdded(
        albums,
        ref.read(imageServiceProvider),
        ref.read(artistDisplayProvider),
      ),
    );
  }

  ImageProvider _image(LibraryItem item) =>
      ref.read(imageServiceProvider).itemImage(item, size: 400);

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _onSelect(HomeSection section, LibraryItem item) {
    if (section.id == HomeSectionId.jumpBackIn) {
      unawaited(section.onPlay(item));
    } else if (section.id == HomeSectionId.recentlyPlayed &&
        isInstantMixId(item.id)) {
      ref.read(instantMixesProvider.notifier).touch(item.id);
      unawaited(section.onPlay(item));
    } else {
      section.open(context, item);
    }
  }

  void Function(LibraryItem)? _onLongSelect(HomeSection section) {
    if (section.id == HomeSectionId.madeForYou) return null;
    bool skip(String id) => switch (section.id) {
      HomeSectionId.recentlyPlayed => isInstantMixId(id),
      HomeSectionId.jumpBackIn ||
      HomeSectionId.playlists => EphemeralPlaylistId.isEphemeral(id),
      HomeSectionId.recentlyAdded ||
      HomeSectionId.recentReleases ||
      HomeSectionId.madeForYou ||
      HomeSectionId.favourites ||
      HomeSectionId.moods ||
      HomeSectionId.frequentlyPlayed => false,
    };
    Future<void> likeResumed(LibraryItem item) async {
      await toggleFavourite(ref, item);
      ref.invalidate(resumePointsProvider);
    }

    final onLike = section.id == HomeSectionId.jumpBackIn
        ? likeResumed
        : section.onLike;
    return (item) {
      if (skip(item.id)) return;
      unawaited(
        showTvItemOptions(
          context,
          ref,
          item,
          scope: ContextMenuScope.browse,
          finishedListening: section.finishedListening,
          onLike: onLike,
        ),
      );
    };
  }

  AsyncValue<List<LibraryItem>> _items(HomeSection section) =>
      section.id != HomeSectionId.playlists
      ? section.items
      : section.items.whenData(
          (list) => [
            for (final item in list)
              if (EphemeralPlaylistId.parse(item.id)?.kind !=
                  EphemeralPlaylistKind.smart)
                item,
          ],
        );

  Widget _shelf(HomeSection section) {
    final display = ref.watch(artistDisplayProvider);
    if (section.id == HomeSectionId.recentReleases) {
      return TvReleaseShelf(
        title: section.title,
        items: section.items,
        onSelect: (item) => _onSelect(section, item),
        onLongSelect: _onLongSelect(section),
        onRetry: section.onRetry,
      );
    }
    final hasArtist =
        section.id != HomeSectionId.madeForYou &&
        section.id != HomeSectionId.playlists &&
        section.id != HomeSectionId.moods;
    return TvShelf(
      title: section.title,
      items: _items(section),
      imageFor: _image,
      subtitleFor: hasArtist ? (item) => item.artistLine(display) : null,
      coverFor: !section.usesMixCover
          ? null
          : section.id == HomeSectionId.madeForYou
          ? _generatedCover
          : _instantMixCover,
      autofocusFirst: section.id == HomeSectionId.recentlyAdded,
      playsOnSelect: section.id == HomeSectionId.jumpBackIn
          ? (_) => true
          : section.id == HomeSectionId.recentlyPlayed
          ? (item) => isInstantMixId(item.id)
          : null,
      onSelect: (item) => _onSelect(section, item),
      onLongSelect: _onLongSelect(section),
      onRetry: section.onRetry,
      emptyLabel: section.id == HomeSectionId.favourites
          ? S.of(context).tvFavouritesEmpty
          : S.of(context).nothingHereYetShort,
    );
  }

  Widget? _generatedCover(LibraryItem playlist) {
    final songs = ref
        .watch(todaysPlaylistsProvider)
        .valueOrNull
        ?.firstWhereOrNull((candidate) => candidate.item.id == playlist.id)
        ?.coverSongs;
    if (songs == null || songs.isEmpty) return null;
    if (ref.watch(customPlaylistCoverProvider(playlist.id)) != null) {
      return null;
    }
    final images = ref.read(imageServiceProvider);
    return CoverMosaic(
      images: [for (final song in songs) images.itemImage(song)],
    );
  }

  Widget? _instantMixCover(LibraryItem item) {
    if (!isInstantMixId(item.id)) return null;
    if (ref.watch(customPlaylistCoverProvider(item.id)) != null) return null;
    final songs = ref
        .watch(libraryInstantMixesProvider)
        .firstWhereOrNull((mix) => mix.item.id == item.id)
        ?.songs;
    if (songs == null || songs.isEmpty) return null;
    final images = ref.read(imageServiceProvider);
    return CoverMosaic(
      images: [for (final song in songs.take(4)) images.itemImage(song)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = ref.watch(isOfflineProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: TvTokens.pagePaddingV),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              TvTokens.pagePaddingH - 6,
              0,
              TvTokens.pagePaddingH,
              20,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TvLibrarySelector(),
            ),
          ),
          if (isOffline)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TvTokens.pagePaddingH,
              ),
              child: OfflineNotice(
                message: S.of(context).offlineLibraryNotice,
              ),
            )
          else
            for (final section in homeSections(ref, notify: _notify))
              _shelf(section),
        ],
      ),
    );
  }
}

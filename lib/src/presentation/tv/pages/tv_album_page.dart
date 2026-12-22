import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/album_data.dart';
import 'package:jplayer/src/presentation/shell/item_actions.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/tv/tv_tokens.dart';
import 'package:jplayer/src/presentation/tv/widgets/widgets.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/album_details_row.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class TvAlbumPage extends ConsumerStatefulWidget {
  const TvAlbumPage({required this.album, super.key});

  final LibraryItem album;

  @override
  ConsumerState<TvAlbumPage> createState() => _TvAlbumPageState();
}

class _TvAlbumPageState extends ConsumerState<TvAlbumPage> with AlbumData {
  @override
  LibraryItem get album => widget.album;

  @override
  void notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  double get discHeaderFontSize => 15;

  Future<void> _playAlbum() async {
    final SetPlaybackResult result;
    try {
      result = await ref.read(setPlaybackProvider.notifier).playAlbum(album);
    } on Object catch (_) {
      _notify(S.current.couldNotStartPlaying(album.name));
      return;
    }
    if (result == SetPlaybackResult.empty) {
      _notify(S.current.nothingToPlayIn(album.name));
      return;
    }
    if (result == SetPlaybackResult.started && mounted) {
      context.open(const NowPlayingDestination());
    }
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _playSong(LibraryItem song) async {
    await ref
        .read(playbackProvider.notifier)
        .play(song, songs, album, sourceId: album.id);
    if (mounted) context.open(const NowPlayingDestination());
  }

  void _songOptions(LibraryItem song) => unawaited(
    showTvItemOptions(
      context,
      ref,
      song,
      scope: ContextMenuScope.albumPage,
      onLike: onSongLikePressed,
    ),
  );

  void _openAlbum(LibraryItem other) {
    context.open(AlbumDestination(other));
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(setPlaybackProvider) == album.id;
    return TvCollectionScaffold(
      cover: Image(image: albumCover, fit: BoxFit.cover),
      title: album.name,
      subtitle: album.artistLine(ref.watch(artistDisplayProvider)),
      details: AlbumDetailsRow(
        duration: album.duration,
        songCount: songs.length,
        year: album.productionYear,
      ),
      actions: [
        TvButton(
          label: S.of(context).play,
          icon: Icons.play_arrow_rounded,
          primary: true,
          autofocus: true,
          busy: busy,
          onSelect: () => unawaited(_playAlbum()),
        ),
        TvButton(
          label: isFavorite ? S.of(context).liked : S.of(context).like,
          icon: isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
          onSelect: () => unawaited(onLikeAlbumPressed()),
        ),
      ],
      body: _tracks(),
    );
  }

  Widget _tracks() {
    if (songs.isEmpty) return _placeholder();

    final sections = discSections(songs);
    final showHeaders = sections.length > 1;
    final images = ref.read(imageServiceProvider);

    return ValueListenableBuilder(
      valueListenable: playingSongId,
      builder: (context, playingId, _) => FocusTraversalGroup(
        child: ListView(
          padding: const EdgeInsets.only(bottom: TvTokens.pagePaddingV),
          children: [
            for (final section in sections) ...[
              if (showHeaders)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Text(
                    section.discNumber != null
                        ? S.of(context).discNumber(section.discNumber!)
                        : S.of(context).other,
                    style: TextStyle(
                      fontSize: discHeaderFontSize,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ),
              for (final (index, song) in section.songs.indexed)
                Padding(
                  padding: const EdgeInsets.only(
                    right: TvTokens.pagePaddingH,
                  ),
                  child: TvSongRow(
                    song: song,
                    position: index + 1,
                    isPlaying: playingId == song.id,
                    onSelect: () => unawaited(_playSong(song)),
                    onLongSelect: () => _songOptions(song),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            ..._relatedShelves(images),
          ],
        ),
      ),
    );
  }

  List<Widget> _relatedShelves(dynamic images) {
    final display = ref.watch(artistDisplayProvider);
    final shelves = <Widget>[];
    final artist = album.albumArtists.firstOrNull;
    if (artist != null) {
      final more = ref
          .watch(
            moreFromArtistProvider((artistId: artist.id, albumId: album.id)),
          )
          .valueOrNull;
      if (more != null && more.isNotEmpty) {
        shelves.add(
          TvShelf(
            title: S.of(context).moreFrom(artist.name),
            items: AsyncData(more),
            horizontalPadding: 16,
            imageFor: (item) =>
                ref.read(imageServiceProvider).itemImage(item, size: 400),
            subtitleFor: (item) => item.productionYear?.toString(),
            onSelect: _openAlbum,
          ),
        );
      }
    }
    final similar = ref.watch(similarAlbumsProvider(album.id)).valueOrNull;
    if (similar != null && similar.isNotEmpty) {
      shelves.add(
        TvShelf(
          title: S.of(context).youMayAlsoLike,
          items: AsyncData(similar),
          horizontalPadding: 16,
          imageFor: (item) =>
              ref.read(imageServiceProvider).itemImage(item, size: 400),
          subtitleFor: (item) => item.artistLine(display),
          onSelect: _openAlbum,
        ),
      );
    }
    return shelves;
  }

  Widget _placeholder() {
    if (isLoadingSongs) {
      return Padding(
        padding: const EdgeInsets.only(right: TvTokens.pagePaddingH),
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            for (var i = 0; i < 8; i++)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: ShimmerBox(height: 34, radius: 8),
              ),
          ],
        ),
      );
    }
    if (!loadFailed && !ref.watch(isOfflineProvider)) {
      return Center(
        child: Text(S.of(context).noSongsInThisAlbum, style: TvTokens.body),
      );
    }
    return Center(
      child: OfflineNotice(
        message: ref.watch(isOfflineProvider)
            ? S.of(context).offlineAlbumNotDownloaded
            : S.of(context).couldNotLoadThisAlbum,
      ),
    );
  }
}

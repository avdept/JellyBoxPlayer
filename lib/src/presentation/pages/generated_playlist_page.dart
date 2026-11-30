import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/mix_page_scaffold.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/playlist_controls.dart';
import 'package:jplayer/src/presentation/widgets/collection_download_button.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class GeneratedPlaylistPage extends ConsumerWidget {
  const GeneratedPlaylistPage({required this.playlist, super.key});

  final LibraryItem playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    final edgePadding = device.isMobile ? 16.0 : 30.0;
    final isOffline = ref.watch(isOfflineProvider);
    final today = ref.watch(todaysPlaylistSongsProvider(playlist.id));
    final downloaded = ref.watch(downloadedPlaylistSongsProvider(playlist.id));
    final items =
        today.valueOrNull ?? downloaded.valueOrNull ?? const <LibraryItem>[];
    final order = ref.watch(playlistSongOrderProvider(playlist.id));
    final ordered = order.apply(items);
    final shown = filterSongsByQuery(
      ordered,
      ref.watch(playlistSearchQueryProvider(playlist.id)),
    );
    final coverSongs = ref
        .watch(todaysPlaylistsProvider)
        .valueOrNull
        ?.firstWhereOrNull((candidate) => candidate.item.id == playlist.id)
        ?.coverSongs;
    final imageService = ref.read(imageServiceProvider);
    final isLoading = today.isLoading || downloaded.isLoading;

    return MixPageScaffold(
      name: playlist.name,
      songs: items,
      coverImages: switch (ref.watch(
        customPlaylistCoverProvider(playlist.id),
      )) {
        final custom? => [FileImage(custom)],
        null => [
          for (final song in (coverSongs ?? items).take(4))
            imageService.itemImage(song),
        ],
      },
      isPlayLoading: ref.watch(setPlaybackProvider) == playlist.id,
      onPlay: () {
        final playback = ref.read(setPlaybackProvider.notifier);
        (order.isDefault
                ? playback.playGeneratedPlaylist(playlist)
                : playback.playSongs(playlist, ordered))
            .ignore();
      },
      onShuffle: () {
        final playback = ref.read(setPlaybackProvider.notifier);
        playback
            .shufflePlay(
              playlist,
              () => playback.generatedPlaylistSongs(playlist.id),
            )
            .ignore();
      },
      sort: PlaylistSortButton(
        order: order,
        onChanged: (next) =>
            ref.read(playlistSongOrderProvider(playlist.id).notifier).state =
                next,
      ),
      onSearchChanged: (query) =>
          ref.read(playlistSearchQueryProvider(playlist.id).notifier).state =
              query,
      actions: [
        CollectionDownloadButton(
          item: playlist,
          songs: () =>
              ref.read(playlistSongsSourceProvider).songsOf(playlist.id),
        ),
      ],
      slivers: [
        if (items.isNotEmpty && shown.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('No songs match.')),
          )
        else if (items.isNotEmpty)
          SongListSliver(
            songs: shown,
            queue: ordered,
            set: today.hasValue ? null : playlist,
            showPosition: true,
            showAlbum: true,
            showCover: true,
            edgePadding: edgePadding,
            onItemUpdated: today.hasValue
                ? ref
                      .read(todaysPlaylistSongsProvider(playlist.id).notifier)
                      .updateItem
                : (_) {},
          )
        else if (isLoading)
          SliverToBoxAdapter(
            child: SongRowsShimmer(
              device: device,
              count: 8,
              edgePadding: edgePadding,
            ),
          )
        else if (isOffline)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: edgePadding),
              child: OfflineNotice(
                message: "You're offline, so playlists need a connection.",
                showDownloadsLink: true,
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  today.error?.toString() ?? 'This playlist has no songs yet.',
                ),
              ),
            ),
          ),
      ],
    );
  }
}

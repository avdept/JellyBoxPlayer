import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/presentation/shell/song_set.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/collection_download_button.dart';
import 'package:jplayer/src/presentation/widgets/mix_page_scaffold.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/playlist_controls.dart';
import 'package:jplayer/src/presentation/widgets/resume_set_button.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class SongSetPage extends ConsumerWidget {
  const SongSetPage({
    required this.set,
    this.sort,
    this.defaultOrderLabel,
    super.key,
  });

  final SongSet set;
  final Widget? sort;
  final String? defaultOrderLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    final edgePadding = device.isMobile ? 16.0 : 30.0;
    final imageService = ref.read(imageServiceProvider);
    final item = set.item;
    final order = set.order;
    final onOrderChanged = set.onOrderChanged;
    final downloadSongs = set.downloadSongs;

    return MixPageScaffold(
      name: set.name,
      subtitle: set.subtitle,
      songs: set.songs,
      songCount: set.songCount,
      coverImages: switch (set.customCover) {
        final custom? => [FileImage(custom)],
        null => [
          for (final cover in set.coverItems) imageService.itemImage(cover),
        ],
      },
      isPlayLoading: set.isPlayLoading,
      resume: set.canResume && item != null
          ? ResumeSetButton(item: item)
          : null,
      onPlay: set.onPlay,
      onShuffle: set.onShuffle,
      onLoadMore: set.onLoadMore,
      sort:
          sort ??
          (order == null || onOrderChanged == null
              ? null
              : defaultOrderLabel == null
              ? PlaylistSortButton(order: order, onChanged: onOrderChanged)
              : PlaylistSortButton(
                  order: order,
                  defaultLabel: defaultOrderLabel!,
                  onChanged: onOrderChanged,
                )),
      onSearchChanged: set.onSearchChanged,
      actions: [
        if (item != null && downloadSongs != null)
          CollectionDownloadButton(item: item, songs: downloadSongs),
      ],
      slivers: [
        switch (set.body) {
          SongSetBody.list => SongListSliver(
            songs: set.shown,
            queue: set.queue,
            set: set.listSet,
            showPosition: true,
            showAlbum: true,
            showCover: true,
            edgePadding: edgePadding,
            onItemUpdated: set.onItemUpdated,
          ),
          SongSetBody.loading => SliverToBoxAdapter(
            child: SongRowsShimmer(
              device: device,
              count: 8,
              edgePadding: edgePadding,
            ),
          ),
          SongSetBody.empty => SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(set.message ?? '')),
          ),
          SongSetBody.error => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text(set.message ?? '')),
            ),
          ),
          SongSetBody.offline => SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: edgePadding),
              child: OfflineNotice(
                message: set.message ?? '',
                showDownloadsLink: true,
              ),
            ),
          ),
        },
      ],
    );
  }
}

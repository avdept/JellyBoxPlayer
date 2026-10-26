import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/downloads_overview.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

@visibleForTesting
class DownloadsPageKeys {
  @visibleForTesting
  const DownloadsPageKeys({
    required this.counterText,
  });

  final Key counterText;
}

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({
    @visibleForTesting this.testKeys,
    super.key,
  });

  final DownloadsPageKeys? testKeys;

  SliverGridDelegate _gridDelegate(DeviceType device) =>
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisSpacing: device.isMobile ? 15 : 24,
        crossAxisSpacing: device.isMobile ? 8 : 28,
        childAspectRatio: 175 / 215.7,
      );

  void _onAlbumTap(BuildContext context, DownloadedAlbum album) =>
      context.open(AlbumDestination(album.item));

  void _onPlaylistTap(BuildContext context, DownloadedPlaylist playlist) =>
      context.open(downloadedPlaylistDestination(playlist.item));

  void Function(String message) _notifier(BuildContext context) => (message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  };

  Widget _sectionHeader(DeviceType device, String title) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: device.isMobile ? 16 : 22,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));

    return ScrollablePageScaffold(
      useGradientBackground: true,
      navigationBar: PageNavigationBar(
        height: device.isMobile ? 60 : 100,
        horizontalPadding: device.isMobile ? 16 : 30,
        child: Row(
          children: [
            Text(
              S.of(context).downloads,
              style: TextStyle(
                fontSize: device.isMobile ? 24 : 36,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            SizedBox(width: device.isMobile ? 12 : 24),
            Flexible(
              child: Consumer(
                builder: (context, ref, child) {
                  return Text(
                    downloadsCounter(ref),
                    key: testKeys?.counterText,
                    style: TextStyle(
                      fontSize: device.isMobile ? 12 : 16,
                      height: 1.2,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      contentPadding: EdgeInsets.only(
        left: device.isMobile ? 16 : 30,
        right: device.isMobile ? 16 : 30,
        bottom: 30,
      ),
      slivers: [
        Consumer(
          builder: (context, ref, child) {
            final downloads = downloadsOverview(ref);
            switch (downloads.state) {
              case DownloadsState.failed:
                return SliverToBoxAdapter(
                  child: Center(
                    child: Text(
                      S.of(context).errorWithDetails('${downloads.error}'),
                    ),
                  ),
                );
              case DownloadsState.loading:
                return AlbumCardsGridShimmer(
                  device: device,
                  gridDelegate: _gridDelegate(device),
                );
              case DownloadsState.empty:
                return SliverToBoxAdapter(
                  child: Center(child: Text(S.of(context).noDownloadsYet)),
                );
              case DownloadsState.ready:
            }
            final playlistItems = downloads.playlists;
            final albumItems = downloads.albums;
            final songItems = downloads.songs;
            final sections = downloads.sectionCount;
            final notify = _notifier(context);

            return SliverMainAxisGroup(
              slivers: [
                if (playlistItems.isNotEmpty) ...[
                  if (sections > 1)
                    _sectionHeader(device, S.of(context).playlists),
                  SliverGrid.builder(
                    gridDelegate: _gridDelegate(device),
                    itemBuilder: (context, index) => DownloadedPlaylistView(
                      playlist: playlistItems[index],
                      onTap: (playlist) => _onPlaylistTap(context, playlist),
                      onPlayPressed: (playlist) =>
                          playDownloaded(ref, playlist.item, notify: notify),
                      onDelete: (playlist) =>
                          deleteDownloaded(ref, playlist.item),
                    ),
                    itemCount: playlistItems.length,
                  ),
                ],
                if (albumItems.isNotEmpty) ...[
                  if (sections > 1)
                    _sectionHeader(device, S.of(context).albums),
                  SliverGrid.builder(
                    gridDelegate: _gridDelegate(device),
                    itemBuilder: (context, index) => DownloadedAlbumView(
                      album: albumItems[index],
                      onTap: (album) => _onAlbumTap(context, album),
                      onPlayPressed: (album) =>
                          playDownloaded(ref, album.item, notify: notify),
                      onDelete: (album) => deleteDownloaded(ref, album.item),
                    ),
                    itemCount: albumItems.length,
                  ),
                ],
                if (songItems.isNotEmpty) ...[
                  if (sections > 1)
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 24),
                      sliver: _sectionHeader(device, S.of(context).songs),
                    ),
                  SongListSliver(
                    songs: songItems,
                    edgePadding: 0,
                    onItemUpdated: (_) {},
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/presentation/shell/playlist_data.dart';
import 'package:jplayer/src/presentation/themes/color_scheme_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_bar.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class PlaylistPage extends ConsumerStatefulWidget {
  const PlaylistPage({required this.playlist, super.key});
  final LibraryItem playlist;

  @override
  ConsumerState<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends ConsumerState<PlaylistPage> with PlaylistData {
  final _scrollController = ScrollController();
  final _titleOpacity = ValueNotifier<double>(0);
  final _titleKey = GlobalKey(debugLabel: 'title');
  @override
  LibraryItem get playlist => widget.playlist;

  @override
  void notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void onPlayingSongChanged() {
    ref.read(imageSchemeProvider.notifier).state = _imageService.itemImage(
      widget.playlist,
    );
  }

  @override
  void onPlaylistGone() => unawaited(Navigator.of(context).maybePop());

  late final ImageService _imageService;

  late ThemeData _theme;
  late DeviceType _device;

  void _onScroll() {
    final titleContext = _titleKey.currentContext;

    if (titleContext?.mounted ?? false) {
      final scrollPosition = _scrollController.position;
      final scrollableContext = scrollPosition.context.notificationContext!;
      final scrollableRenderBox =
          scrollableContext.findRenderObject()! as RenderBox;
      final titleRenderBox = titleContext!.findRenderObject()! as RenderBox;
      final titlePosition = titleRenderBox.localToGlobal(
        Offset.zero,
        ancestor: scrollableRenderBox,
      );
      final titleHeight = titleContext.size!.height;
      final visibleFraction = (titlePosition.dy + titleHeight) / titleHeight;

      _titleOpacity.value = 1 - min(max(visibleFraction, 0), 1);
    }
  }

  @override
  void initState() {
    _imageService = ref.read(imageServiceProvider);
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  ImageProvider get albumCover =>
      ref.watch(imageServiceProvider).itemImage(widget.playlist);

  VoidCallback? get _editCover =>
      PlaylistCoversNotifier.canCustomize(widget.playlist.id)
      ? () => unawaited(showPlaylistCoverEditor(context, widget.playlist))
      : null;

  @override
  Widget build(BuildContext context) {
    final shown = shownSongs;
    return FloatingPageLayout(
      controller: _scrollController,
      titleFade: _titleOpacity,
      trailing: HoverPlayButton(
        isLoading: isPlayLoading,
        onPressed: onPlayPlaylistPressed,
      ),
      edgePadding: _device.isMobile ? 16 : 30,
      title: Text(
        name,
        overflow: TextOverflow.clip,
        style: TextStyle(
          fontSize: _device.isMobile ? 14 : 20,
          color: _theme.colorScheme.onPrimary,
        ),
      ),
      slivers: [
        if (_device.isDesktop)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: _editCover,
                    child: MouseRegion(
                      cursor: _editCover == null
                          ? MouseCursor.defer
                          : SystemMouseCursors.click,
                      child: Tooltip(
                        message: _editCover == null
                            ? ''
                            : S.of(context).editCover,
                        waitDuration: const Duration(milliseconds: 600),
                        child: Image(
                          image: albumCover,
                          height: 254,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 38),
                  Expanded(child: _albumPanel()),
                ],
              ),
            ),
          )
        else ...[
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: _device.isMobile ? 16 : 30,
            ),
            sliver: SliverPersistentHeader(
              pinned: true,
              delegate: _FadeOutImageDelegate(
                image: albumCover,
                isMobile: _device.isMobile,
                onTap: _editCover,
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.only(
              left: _device.isMobile ? 16 : 30,
              top: _device.isMobile ? 15 : 35,
              right: _device.isMobile ? 16 : 30,
              bottom: _device.isMobile ? 0 : 18,
            ),
            sliver: SliverToBoxAdapter(
              child: _albumPanelMobile(),
            ),
          ),
        ],
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            _device.isMobile ? 16 : 30,
            _device.isMobile ? 12 : 4,
            _device.isMobile ? 16 : 30,
            8,
          ),
          sliver: SliverToBoxAdapter(child: _controls()),
        ),
        if (isSmart)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              _device.isMobile ? 16 : 30,
              0,
              _device.isMobile ? 16 : 30,
              8,
            ),
            sliver: SliverToBoxAdapter(
              child: SmartPlaylistBar(
                playlistId: widget.playlist.id,
                snapshot: snapshot,
                refreshing: refreshing,
                onRefresh: () => unawaited(refreshSmartSongs(force: true)),
              ),
            ),
          ),
        if (songsLoading && songs.isEmpty)
          SliverToBoxAdapter(
            child: SongRowsShimmer(
              device: _device,
              count: 8,
              edgePadding: _device.isMobile ? 16 : 30,
            ),
          ),
        if (songsLoaded && songs.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(S.of(context).noSongsYet)),
          ),
        if (songs.isNotEmpty && shown.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(S.of(context).noSongsMatch)),
          ),
        SliverFixedExtentList.builder(
          itemExtent: SongRowView.numberedHeight,
          itemBuilder: (context, index) => ValueListenableBuilder(
            valueListenable: playingSongId,
            builder: (context, songId, other) {
              final song = shown[index];
              return SongRowView(
                song: song,
                isPlaying: song.id == songId,
                onTap: playSong,
                position: index + 1,
                showCover: true,
                showAlbum: true,
                edgePadding: _device.isMobile ? 16 : 30,
                onLikePressed: onSongLikePressed,
                onRatingChanged: onSongRated,
                optionsBuilder: (context) => [
                  if (!widget.playlist.readOnly)
                    ContextMenuAction(
                      entry: ContextMenuEntry.removeFromPlaylist,
                      icon: const Icon(Icons.playlist_remove),
                      label: Text(S.of(context).removeFromPlaylist),
                      run: () => onRemoveFromPlaylist(song),
                    ),
                  ...contextMenuActions(
                    context,
                    ref,
                    song,
                    scope: ContextMenuScope.playlistPage,
                    onLike: onSongLikePressed,
                  ),
                ],
              );
            },
          ),
          itemCount: shown.length,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _titleOpacity.dispose();
    super.dispose();
  }

  Widget _albumPanelMobile() => IconTheme.merge(
    data: IconThemeData(size: _device.isMobile ? 24 : 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                name,
                key: _titleKey,
                style: TextStyle(
                  fontSize: _device.isMobile ? 18 : 32,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
        Text(widget.playlist.albumArtist ?? ''),
        Row(
          children: [
            _albumDetails(
              duration: duration,
              soundsCount: songCount,
              albumArtist: songs.isNotEmpty ? songs.first.albumArtist : '',
              year: widget.playlist.productionYear,
              divider: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Offstage(
                  offstage: _device.isMobile,
                  child: const Icon(Icons.circle, size: 4),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _albumPanel() => IconTheme.merge(
    data: IconThemeData(size: _device.isMobile ? 24 : 28),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      key: _titleKey,
                      style: TextStyle(
                        fontSize: _device.isMobile ? 18 : 32,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              Text(widget.playlist.albumArtist ?? ''),
              Row(
                children: [
                  _albumDetails(
                    duration: duration,
                    soundsCount: songCount,
                    albumArtist: songs.isNotEmpty
                        ? songs.first.albumArtist
                        : '',
                    year: widget.playlist.productionYear,
                    divider: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Offstage(
                        offstage: _device.isMobile,
                        child: const Icon(Icons.circle, size: 4),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _controls() => PlaylistControls(
    onPlay: onPlayPlaylistPressed,
    onShuffle: onShufflePressed,
    isPlayLoading: isPlayLoading,
    resume: ResumeSetButton(item: widget.playlist),
    download: _downloadAlbumButton(),
    sort: PlaylistSortButton(
      order: order,
      onChanged: (next) => order = next,
    ),
    onSearchChanged: (query) => searchQuery = query,
  );

  Widget _downloadAlbumButton() => CollectionDownloadButton(
    item: widget.playlist,
    songs: () async => songs,
    canDownload: canDownload,
  );

  Widget _albumDetails({
    required Duration duration,
    required int soundsCount,
    int? year,
    String? albumArtist,
    Widget divider = const SizedBox.shrink(),
  }) {
    final durationInSeconds = duration.inSeconds;
    final hours = durationInSeconds ~/ Duration.secondsPerHour;
    final minutes =
        (durationInSeconds - hours * Duration.secondsPerHour) ~/
        Duration.secondsPerMinute;
    final seconds = durationInSeconds % Duration.secondsPerMinute;

    return DefaultTextStyle.merge(
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.2,
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Icon(JPlayer.clock, size: 14),
          ),
          Text(
            [
              if (hours > 0) hours.toString().padLeft(2, '0'),
              minutes.toString().padLeft(2, '0'),
              seconds.toString().padLeft(2, '0'),
            ].join(':'),
          ),
          divider,
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Icon(JPlayer.music, size: 14),
          ),
          Text(S.of(context).songsCount(soundsCount)),
          if (year != null) ...[
            divider,
            Text(
              year.toString(),
              style: const TextStyle(fontWeight: FontWeight.normal),
            ),
          ],
        ],
      ),
    );
  }
}

class _FadeOutImageDelegate extends SliverPersistentHeaderDelegate {
  const _FadeOutImageDelegate({
    required this.image,
    required this.isMobile,
    required this.onTap,
  });

  final ImageProvider image;
  final bool isMobile;
  final VoidCallback? onTap;

  @override
  double get maxExtent => isMobile ? 182 : 299;

  @override
  double get minExtent => 0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: onTap,
        child: Image(
          image: image,
          height: max(maxExtent - shrinkOffset, 0),
          opacity: AlwaysStoppedAnimation(
            max((maxExtent - shrinkOffset * 1.5) / maxExtent, 0),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _FadeOutImageDelegate oldDelegate) =>
      image != oldDelegate.image || isMobile != oldDelegate.isMobile;
}

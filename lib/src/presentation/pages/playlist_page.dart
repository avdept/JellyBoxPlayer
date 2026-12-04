import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/data/backend/playlist_songs_batch.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_bar.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class PlaylistPage extends ConsumerStatefulWidget {
  const PlaylistPage({required this.playlist, super.key});
  final LibraryItem playlist;

  @override
  ConsumerState<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends ConsumerState<PlaylistPage> {
  final _scrollController = ScrollController();
  final _titleOpacity = ValueNotifier<double>(0);
  late ValueNotifier<String?> _playingSongId;
  final _titleKey = GlobalKey(debugLabel: 'title');
  List<LibraryItem> songs = [];
  bool _songsLoaded = false;
  bool _songsLoading = false;
  int? _expectedTotal;
  StreamSubscription<PlaylistSongsBatch>? _songsSubscription;
  SmartSnapshot? _snapshot;
  var _refreshing = false;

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
    super.initState();
    _playingSongId = ValueNotifier<String?>(null);
    _imageService = ref.read(imageServiceProvider);
    unawaited(_getSongs());
    _playingSongId.value = ref.read(barSongProvider)?.id;
    ref.listenManual<String?>(barSongProvider.select((song) => song?.id), (
      _,
      songId,
    ) {
      if (!mounted) return;
      _playingSongId.value = songId;
      ref.read(imageSchemeProvider.notifier).state = _imageService.itemImage(
        widget.playlist,
      );
    });
    _scrollController.addListener(_onScroll);
    if (_smart) {
      ref.listenManual<DateTime?>(
        smartPlaylistProvider(
          widget.playlist.id,
        ).select((playlist) => playlist?.updatedAt),
        (previous, next) {
          if (!mounted || previous == next) return;
          if (next == null) {
            unawaited(Navigator.of(context).maybePop());
          } else {
            unawaited(_getSmartSongs());
          }
        },
      );
    }
  }

  Future<void> _getSongs() async {
    await _songsSubscription?.cancel();
    if (_smart) return _getSmartSongs();
    if (ref.read(isOfflineProvider)) {
      await _getDownloadedSongs();
      return;
    }
    final loaded = <LibraryItem>[];
    final progressive = songs.isEmpty;
    setState(() {
      _songsLoading = true;
      _expectedTotal = null;
    });
    void finish() {
      if (!mounted) return;
      setState(() {
        songs = loaded;
        _songsLoaded = true;
        _songsLoading = false;
        _expectedTotal = null;
      });
    }

    _songsSubscription = ref
        .read(mediaServerClientProvider)
        .streamPlaylistSongs(widget.playlist.id)
        .listen(
          (batch) {
            loaded.addAll(batch.songs);
            if (!mounted) return;
            setState(() {
              _expectedTotal = batch.expectedTotal;
              if (progressive) {
                songs = List.of(loaded);
                _songsLoaded = true;
              }
            });
          },
          onError: (Object _) {
            if (!mounted) return;
            if (loaded.isEmpty) {
              setState(() {
                _songsLoading = false;
                _expectedTotal = null;
              });
              unawaited(_getDownloadedSongs());
            } else {
              finish();
            }
          },
          onDone: finish,
          cancelOnError: true,
        );
  }

  Future<void> _getSmartSongs({bool force = false}) async {
    setState(() {
      _songsLoading = true;
      _refreshing = force;
    });
    try {
      final snapshot = await ref
          .read(smartPlaylistRefresherProvider)
          .contents(widget.playlist.id, force: force);
      if (!mounted) return;
      if (snapshot == null) {
        await _getDownloadedSongs();
        return;
      }
      setState(() {
        _snapshot = snapshot;
        songs = snapshot.songs;
        _songsLoaded = true;
      });
    } on Object {
      if (!mounted) return;
      if (force) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't refresh. Showing the last result."),
          ),
        );
      }
      if (songs.isEmpty) await _getDownloadedSongs();
    } finally {
      if (mounted) {
        setState(() {
          _songsLoading = false;
          _refreshing = false;
        });
      }
    }
  }

  bool get _smart => EphemeralPlaylistId.isSmart(widget.playlist.id);

  String get _name {
    if (!_smart) return widget.playlist.name;
    return ref.watch(smartPlaylistProvider(widget.playlist.id))?.name ??
        widget.playlist.name;
  }

  Duration get _duration => _smart
      ? songs.fold(Duration.zero, (total, song) => total + song.duration)
      : widget.playlist.duration;

  int get _songCount =>
      _songsLoading && _expectedTotal != null ? _expectedTotal! : songs.length;

  Future<void> _getDownloadedSongs() async {
    final downloaded = await ref
        .read(downloadDatabaseProvider)
        .getDownloadedPlaylistSongs(widget.playlist.id);
    if (!mounted) return;
    setState(() {
      songs = downloaded.map((s) => s.item).toList();
      _songsLoaded = true;
    });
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

  PlaylistSongOrder get _order =>
      ref.watch(playlistSongOrderProvider(widget.playlist.id));

  @override
  Widget build(BuildContext context) {
    final ordered = _order.apply(songs);
    final shown = filterSongsByQuery(
      ordered,
      ref.watch(playlistSearchQueryProvider(widget.playlist.id)),
    );
    return FloatingPageLayout(
      controller: _scrollController,
      titleFade: _titleOpacity,
      trailing: HoverPlayButton(
        isLoading: ref.watch(setPlaybackProvider) == widget.playlist.id,
        onPressed: _onPlayPlaylistPressed,
      ),
      previousPageTitle: 'Playlists',
      edgePadding: _device.isMobile ? 16 : 30,
      title: Text(
        _name,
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
                        message: _editCover == null ? '' : 'Edit cover',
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
        if (_smart)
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
                snapshot: _snapshot,
                refreshing: _refreshing,
                onRefresh: () => unawaited(_getSmartSongs(force: true)),
              ),
            ),
          ),
        if (_songsLoading && songs.isEmpty)
          SliverToBoxAdapter(
            child: SongRowsShimmer(
              device: _device,
              count: 8,
              edgePadding: _device.isMobile ? 16 : 30,
            ),
          ),
        if (_songsLoaded && songs.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text("There's no songs yet.")),
          ),
        if (songs.isNotEmpty && shown.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('No songs match.')),
          ),
        SliverFixedExtentList.builder(
          itemExtent: SongRowView.numberedHeight,
          itemBuilder: (context, index) => ValueListenableBuilder(
            valueListenable: _playingSongId,
            builder: (context, songId, other) {
              final song = shown[index];
              return SongRowView(
                song: song,
                isPlaying: song.id == songId,
                onTap: (song) => ref
                    .read(playbackProvider.notifier)
                    .play(
                      song,
                      ordered,
                      widget.playlist,
                      sourceId: widget.playlist.id,
                    ),
                position: index + 1,
                showCover: true,
                showAlbum: true,
                edgePadding: _device.isMobile ? 16 : 30,
                onLikePressed: _onSongLikePressed,
                onRatingChanged: _onSongRated,
                optionsBuilder: (context) => [
                  if (!widget.playlist.readOnly)
                    ContextMenuAction(
                      entry: ContextMenuEntry.removeFromPlaylist,
                      icon: const Icon(Icons.playlist_remove),
                      label: const Text('Remove from playlist'),
                      run: () => _onRemoveFromPlaylist(song),
                    ),
                  ...contextMenuActions(
                    context,
                    ref,
                    song,
                    scope: ContextMenuScope.playlistPage,
                    onLike: _onSongLikePressed,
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

  Future<void> _onSongLikePressed(LibraryItem song) async {
    await ref
        .read(mediaServerClientProvider)
        .setFavorite(song.id, favorite: !song.userData.isFavorite);
    ref.read(favouritesChangedProvider.notifier).state++;
    unawaited(_getSongs());
  }

  Future<void> _onSongRated(LibraryItem song, int rating) async {
    await rateItem(ref, song, rating);
    unawaited(_getSongs());
  }

  Future<void> _onRemoveFromPlaylist(LibraryItem song) async {
    final entryId = song.playlistItemId;
    if (entryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uff! Something went wrong...')),
      );
      return;
    }
    await ref
        .read(mediaServerClientProvider)
        .removePlaylistItem(playlistId: widget.playlist.id, entryId: entryId);
    ref.read(downloadSyncProvider).syncPlaylist(widget.playlist.id);
    unawaited(_getSongs());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Successfully removed item from playlist')),
    );
  }

  @override
  void dispose() {
    super.dispose();
    unawaited(_songsSubscription?.cancel());
    _scrollController.dispose();
    _titleOpacity.dispose();
    _playingSongId.dispose();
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
                _name,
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
              duration: _duration,
              soundsCount: _songCount,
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
                      _name,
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
                    duration: _duration,
                    soundsCount: _songCount,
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
    onPlay: _onPlayPlaylistPressed,
    onShuffle: () {
      final playback = ref.read(setPlaybackProvider.notifier);
      playback
          .shufflePlay(
            widget.playlist,
            () => playback.playlistSongs(widget.playlist.id),
          )
          .ignore();
    },
    isPlayLoading: ref.watch(setPlaybackProvider) == widget.playlist.id,
    resume: ResumeSetButton(item: widget.playlist),
    download: _downloadAlbumButton(),
    sort: PlaylistSortButton(
      order: _order,
      onChanged: (next) =>
          ref
                  .read(playlistSongOrderProvider(widget.playlist.id).notifier)
                  .state =
              next,
    ),
    onSearchChanged: (query) =>
        ref
                .read(playlistSearchQueryProvider(widget.playlist.id).notifier)
                .state =
            query,
  );

  Future<void> _onPlayPlaylistPressed() async {
    try {
      final playback = ref.read(setPlaybackProvider.notifier);
      final order = ref.read(playlistSongOrderProvider(widget.playlist.id));
      final result = order.isDefault
          ? await playback.playPlaylist(widget.playlist)
          : await playback.playSongs(widget.playlist, order.apply(songs));
      if (result == SetPlaybackResult.empty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Nothing to play in "${widget.playlist.name}"'),
          ),
        );
      }
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not start playing "${widget.playlist.name}"'),
          ),
        );
      }
    }
  }

  Widget _downloadAlbumButton() => CollectionDownloadButton(
    item: widget.playlist,
    songs: () async => songs,
    canDownload:
        ref.watch(smartPlaylistProvider(widget.playlist.id))?.downloadable ??
        true,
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
          Text('$soundsCount songs'),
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

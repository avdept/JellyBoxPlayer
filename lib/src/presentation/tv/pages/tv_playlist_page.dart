import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/mood_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/shell/item_actions.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/tv/tv_tokens.dart';
import 'package:jplayer/src/presentation/tv/widgets/widgets.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';

enum TvPlaylistSource { playlist, likedSongs, onRepeat, generated }

class TvPlaylistPage extends ConsumerStatefulWidget {
  const TvPlaylistPage({
    required this.playlist,
    required this.source,
    super.key,
  });

  final LibraryItem playlist;
  final TvPlaylistSource source;

  @override
  ConsumerState<TvPlaylistPage> createState() => _TvPlaylistPageState();
}

class _TvPlaylistPageState extends ConsumerState<TvPlaylistPage> {
  List<LibraryItem> _songs = const [];
  bool _loading = true;
  bool _failed = false;
  bool _refreshing = false;
  SmartSnapshot? _snapshot;
  MediaItem? _current;

  LibraryItem get playlist => widget.playlist;

  bool get _isSmart => EphemeralPlaylistId.isSmart(playlist.id);

  @override
  void initState() {
    super.initState();
    _current = ref.read(nowPlayingProvider);
    ref.listenManual<MediaItem?>(nowPlayingProvider, (_, song) {
      if (mounted) setState(() => _current = song);
    });
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final songs = await switch (widget.source) {
        TvPlaylistSource.playlist => _loadPlaylistSongs(),
        TvPlaylistSource.likedSongs || TvPlaylistSource.onRepeat =>
          ref.read(playlistSongsSourceProvider).songsOf(playlist.id),
        TvPlaylistSource.generated => ref.read(
          todaysPlaylistSongsProvider(playlist.id).future,
        ),
      };
      if (!mounted) return;
      setState(() {
        _songs = songs;
        _loading = false;
      });
    } on Object catch (error) {
      debugPrint('[TvPlaylistPage] could not load songs: $error');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<List<LibraryItem>> _loadPlaylistSongs() async {
    if (_isSmart) {
      final downloads = ref.read(playlistSongsSourceProvider);
      final snapshot = await ref
          .read(smartPlaylistRefresherProvider)
          .contents(playlist.id);
      if (snapshot == null) return downloads.downloadedSnapshot(playlist.id);
      _snapshot = snapshot;
      return snapshot.songs;
    }
    final songs = await ref
        .read(collectionSourceProvider)
        .playlistSongsPage(playlist.id);
    return [...songs]..sort((a, b) => a.indexNumber.compareTo(b.indexNumber));
  }

  Future<void> _refreshSmart() async {
    setState(() => _refreshing = true);
    try {
      final snapshot = await ref
          .read(smartPlaylistRefresherProvider)
          .contents(playlist.id, force: true);
      if (!mounted || snapshot == null) return;
      setState(() {
        _snapshot = snapshot;
        _songs = snapshot.songs;
        _failed = false;
      });
    } on Object catch (error) {
      debugPrint('[TvPlaylistPage] could not refresh: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).couldNotRefreshShowingLastResult)),
      );
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  String _playlistSubtitle() {
    final label = S.of(context).playlist;
    final snapshot = _snapshot;
    if (snapshot == null) return label;
    final updated = smartUpdatedLabel(
      snapshot.refreshedAt,
      now: DateTime.now(),
    );
    return '$label · $updated';
  }

  Future<void> _playAll() async {
    final notifier = ref.read(setPlaybackProvider.notifier);
    final result = await switch (widget.source) {
      TvPlaylistSource.playlist ||
      TvPlaylistSource.onRepeat => notifier.playPlaylist(playlist),
      TvPlaylistSource.likedSongs => notifier.playFavouriteSongs(playlist),
      TvPlaylistSource.generated => notifier.playGeneratedPlaylist(playlist),
    };
    if (!mounted) return;
    if (result == SetPlaybackResult.empty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).nothingToPlayIn(playlist.name))),
      );
      return;
    }
    if (result == SetPlaybackResult.started) {
      context.open(const NowPlayingDestination());
    }
  }

  Future<void> _shuffleAll() => ref
      .read(setPlaybackProvider.notifier)
      .shufflePlay(playlist, () async => _songs);

  Future<void> _playSong(LibraryItem song) async {
    await ref
        .read(playbackProvider.notifier)
        .play(song, _songs, playlist, sourceId: playlist.id);
    if (mounted) context.open(const NowPlayingDestination());
  }

  Future<void> _toggleLike(LibraryItem song) async {
    final updated = await toggleFavourite(ref, song);
    if (!mounted) return;
    setState(() {
      _songs = [
        for (final s in _songs)
          if (s.id == updated.id) updated else s,
      ];
    });
  }

  void _songOptions(LibraryItem song) => unawaited(
    showTvItemOptions(
      context,
      ref,
      song,
      scope: ContextMenuScope.playlistPage,
      onLike: _toggleLike,
    ),
  );

  Duration get _totalDuration =>
      _songs.fold(Duration.zero, (sum, song) => sum + song.duration);

  @override
  Widget build(BuildContext context) {
    final images = ref.read(imageServiceProvider);
    final hasCover =
        playlist.images.hasCover ||
        UserPlaylist.of(playlist.id) != null ||
        ref.watch(playlistCoverFileProvider(playlist)) != null;
    final coverSongs = _songs.take(4).toList();
    final busy = ref.watch(setPlaybackProvider) == playlist.id;

    return TvCollectionScaffold(
      cover: hasCover || coverSongs.isEmpty
          ? Image(
              image: images.itemImage(playlist, size: 600),
              fit: BoxFit.cover,
            )
          : CoverMosaic(
              images: [for (final song in coverSongs) images.itemImage(song)],
              borderRadius: 0,
            ),
      title: playlist.name,
      subtitle: switch (widget.source) {
        TvPlaylistSource.playlist => _playlistSubtitle(),
        TvPlaylistSource.likedSongs => S.of(context).yourLikedSongs,
        TvPlaylistSource.onRepeat => S.of(context).yourMostPlayedLast30Days,
        TvPlaylistSource.generated => S.of(context).madeForYou,
      },
      details: _details(),
      actions: [
        TvButton(
          label: S.of(context).play,
          icon: Icons.play_arrow_rounded,
          primary: true,
          autofocus: true,
          busy: busy,
          onSelect: () => unawaited(_playAll()),
        ),
        TvButton(
          label: S.of(context).shuffle,
          icon: Icons.shuffle_rounded,
          onSelect: _songs.isEmpty ? null : () => unawaited(_shuffleAll()),
        ),
        if (_isSmart)
          TvButton(
            label: S.of(context).refreshNow,
            icon: Icons.refresh_rounded,
            busy: _refreshing,
            onSelect: _loading ? null : () => unawaited(_refreshSmart()),
          ),
      ],
      body: _tracks(),
    );
  }

  Widget _details() {
    if (_songs.isEmpty) return const SizedBox.shrink();
    return DefaultTextStyle(
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Icon(JPlayer.clock, size: 14),
          ),
          Text(formatPlaybackTime(_totalDuration)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.circle, size: 4, color: Colors.white60),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Icon(JPlayer.music, size: 14),
          ),
          Text('${_songs.length}'),
        ],
      ),
    );
  }

  Widget _tracks() {
    if (_loading) {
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
    if (_failed) {
      return Center(
        child: OfflineNotice(
          message: ref.watch(isOfflineProvider)
              ? S.of(context).offlinePlaylistNotLoaded
              : S.of(context).couldNotLoadThisPlaylist,
        ),
      );
    }
    if (_songs.isEmpty) {
      return Center(
        child: Text(
          widget.source == TvPlaylistSource.onRepeat
              ? S.of(context).nothingPlayedLast30Days
              : S.of(context).noSongsYet,
          style: TvTokens.body,
        ),
      );
    }
    return FocusTraversalGroup(
      child: ListView.builder(
        padding: const EdgeInsets.only(
          right: TvTokens.pagePaddingH,
          bottom: TvTokens.pagePaddingV,
        ),
        itemCount: _songs.length,
        itemBuilder: (context, index) {
          final song = _songs[index];
          return TvSongRow(
            song: song,
            position: index + 1,
            cover: ref.read(imageServiceProvider).itemImage(song),
            isPlaying: _current != null && _current!.id == song.id,
            onSelect: () => unawaited(_playSong(song)),
            onLongSelect: () => _songOptions(song),
          );
        },
      ),
    );
  }
}

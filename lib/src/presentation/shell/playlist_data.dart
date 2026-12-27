import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/collection_source_provider.dart';
import 'package:jplayer/src/domain/providers/library_actions_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

mixin PlaylistData<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  LibraryItem get playlist;

  void notify(String message);

  void onPlayingSongChanged() {}

  void onPlaylistGone() {}

  final ValueNotifier<String?> playingSongId = ValueNotifier<String?>(null);
  List<LibraryItem> songs = [];
  bool songsLoaded = false;
  bool songsLoading = false;
  int? expectedTotal;
  SmartSnapshot? snapshot;
  bool refreshing = false;
  StreamSubscription<PlaylistSongsBatch>? _songsSubscription;

  bool get isSmart => EphemeralPlaylistId.isSmart(playlist.id);

  String get name {
    if (!isSmart) return playlist.name;
    return ref.watch(smartPlaylistProvider(playlist.id))?.name ?? playlist.name;
  }

  Duration get duration => isSmart
      ? songs.fold(Duration.zero, (total, song) => total + song.duration)
      : playlist.duration;

  int get songCount =>
      songsLoading && expectedTotal != null ? expectedTotal! : songs.length;

  bool get canDownload =>
      ref.watch(smartPlaylistProvider(playlist.id))?.downloadable ?? true;

  bool get isPlayLoading => ref.watch(setPlaybackProvider) == playlist.id;

  PlaylistSongOrder get order =>
      ref.watch(playlistSongOrderProvider(playlist.id));

  set order(PlaylistSongOrder next) =>
      ref.read(playlistSongOrderProvider(playlist.id).notifier).state = next;

  List<LibraryItem> get orderedSongs => order.apply(songs);

  List<LibraryItem> get shownSongs => filterSongsByQuery(
    orderedSongs,
    ref.watch(playlistSearchQueryProvider(playlist.id)),
  );

  set searchQuery(String query) =>
      ref.read(playlistSearchQueryProvider(playlist.id).notifier).state = query;

  @override
  void initState() {
    super.initState();
    unawaited(loadSongs());
    playingSongId.value = ref.read(barSongProvider)?.id;
    ref.listenManual<String?>(barSongProvider.select((song) => song?.id), (
      _,
      songId,
    ) {
      if (!mounted) return;
      playingSongId.value = songId;
      onPlayingSongChanged();
    });
    if (isSmart) {
      ref.listenManual<DateTime?>(
        smartPlaylistProvider(
          playlist.id,
        ).select((playlist) => playlist?.updatedAt),
        (previous, next) {
          if (!mounted || previous == next) return;
          if (next == null) {
            onPlaylistGone();
          } else {
            unawaited(refreshSmartSongs());
          }
        },
      );
    }
  }

  @override
  void dispose() {
    unawaited(_songsSubscription?.cancel());
    playingSongId.dispose();
    super.dispose();
  }

  Future<void> loadSongs() async {
    await _songsSubscription?.cancel();
    if (isSmart) return refreshSmartSongs();
    if (ref.read(isOfflineProvider)) {
      await _loadDownloadedSongs();
      return;
    }
    final loaded = <LibraryItem>[];
    final progressive = songs.isEmpty;
    setState(() {
      songsLoading = true;
      expectedTotal = null;
    });
    void finish() {
      if (!mounted) return;
      setState(() {
        songs = loaded;
        songsLoaded = true;
        songsLoading = false;
        expectedTotal = null;
      });
    }

    _songsSubscription = ref
        .read(collectionSourceProvider)
        .playlistSongs(playlist.id)
        .listen(
          (batch) {
            loaded.addAll(batch.songs);
            if (!mounted) return;
            setState(() {
              expectedTotal = batch.expectedTotal;
              if (progressive) {
                songs = List.of(loaded);
                songsLoaded = true;
              }
            });
          },
          onError: (Object _) {
            if (!mounted) return;
            if (loaded.isEmpty) {
              setState(() {
                songsLoading = false;
                expectedTotal = null;
              });
              unawaited(_loadDownloadedSongs());
            } else {
              finish();
            }
          },
          onDone: finish,
          cancelOnError: true,
        );
  }

  Future<List<LibraryItem>> completeSongs() async {
    if (!songsLoading || isSmart) return songs;
    return [
      await for (final batch
          in ref.read(collectionSourceProvider).playlistSongs(playlist.id))
        ...batch.songs,
    ];
  }

  Future<void> refreshSmartSongs({bool force = false}) async {
    setState(() {
      songsLoading = true;
      refreshing = force;
    });
    try {
      final next = await ref
          .read(smartPlaylistRefresherProvider)
          .contents(playlist.id, force: force);
      if (!mounted) return;
      if (next == null) {
        await _loadDownloadedSongs();
        return;
      }
      setState(() {
        snapshot = next;
        songs = next.songs;
        songsLoaded = true;
      });
    } on Object {
      if (!mounted) return;
      if (force) notify(S.current.couldNotRefreshShowingLastResult);
      if (songs.isEmpty) await _loadDownloadedSongs();
    } finally {
      if (mounted) {
        setState(() {
          songsLoading = false;
          refreshing = false;
        });
      }
    }
  }

  Future<void> _loadDownloadedSongs() async {
    final downloaded = await ref
        .read(collectionSourceProvider)
        .downloadedPlaylistSongs(playlist.id);
    if (!mounted) return;
    setState(() {
      songs = downloaded;
      songsLoaded = true;
    });
  }

  Future<void> playSong(LibraryItem song) => ref
      .read(playbackProvider.notifier)
      .play(
        song,
        ref.read(playlistSongOrderProvider(playlist.id)).apply(songs),
        playlist,
        sourceId: playlist.id,
      );

  Future<void> onPlayPlaylistPressed() async {
    try {
      final playback = ref.read(setPlaybackProvider.notifier);
      final order = ref.read(playlistSongOrderProvider(playlist.id));
      final result = order.isDefault
          ? await playback.playPlaylist(playlist)
          : await playback.playSongs(playlist, order.apply(songs));
      if (result == SetPlaybackResult.empty) {
        notify(S.current.nothingToPlayIn(playlist.name));
      }
    } on Object catch (_) {
      notify(S.current.couldNotStartPlaying(playlist.name));
    }
  }

  void onShufflePressed() {
    final playback = ref.read(setPlaybackProvider.notifier);
    playback
        .shufflePlay(playlist, () => playback.playlistSongs(playlist.id))
        .ignore();
  }

  Future<void> onSongLikePressed(LibraryItem song) async {
    await ref.read(libraryActionsProvider).toggleFavourite(song);
    unawaited(loadSongs());
  }

  Future<void> onSongRated(LibraryItem song, int rating) async {
    await rateItem(ref, song, rating);
    unawaited(loadSongs());
  }

  Future<void> onRemoveFromPlaylist(LibraryItem song) async {
    final entryId = song.playlistItemId;
    if (entryId == null) {
      notify(S.current.somethingWentWrong);
      return;
    }
    await ref
        .read(libraryActionsProvider)
        .removeFromPlaylist(playlist.id, entryId);
    unawaited(loadSongs());
    notify(S.current.removedFromPlaylist);
  }
}

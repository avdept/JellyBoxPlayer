import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/instant_mix_provider.dart';
import 'package:jplayer/src/domain/providers/library_actions_provider.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';
import 'package:jplayer/src/presentation/shell/now_playing_actions.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

enum SongSetBody { list, loading, empty, error, offline }

typedef SongSet = ({
  String name,
  String? subtitle,
  LibraryItem? item,
  bool canResume,
  List<LibraryItem> songs,
  int? songCount,
  List<LibraryItem> shown,
  List<LibraryItem>? queue,
  LibraryItem? listSet,
  SongSetBody body,
  String? message,
  File? customCover,
  List<LibraryItem> coverItems,
  bool isPlayLoading,
  VoidCallback onPlay,
  VoidCallback onShuffle,
  PlaylistSongOrder? order,
  ValueChanged<PlaylistSongOrder>? onOrderChanged,
  ValueChanged<String>? onSearchChanged,
  Future<void> Function()? onLoadMore,
  Future<List<LibraryItem>> Function()? downloadSongs,
  void Function(LibraryItem song) onItemUpdated,
});

String get noSongsMatchMessage => S.current.noSongsMatch;

void playFromSongSet(WidgetRef ref, SongSet set, LibraryItem song) {
  final songs = set.queue ?? set.shown;
  final source = set.listSet;
  if (source == null) return playFromSongList(ref, song, songs);
  unawaited(
    ref
        .read(playbackProvider.notifier)
        .play(song, songs, source, sourceId: source.id),
  );
}

void refreshInstantMix(WidgetRef ref, String mixId) =>
    ref.read(instantMixesProvider.notifier).refresh(mixId).ignore();

SongSet instantMixSet(WidgetRef ref, LibraryItem item) {
  final mixId = item.id;
  final mix = ref.watch(
    instantMixesProvider.select(
      (mixes) => mixes.where((mix) => mix.item.id == mixId).firstOrNull,
    ),
  );
  final downloaded = mix == null
      ? ref.watch(downloadedPlaylistSongsProvider(mixId))
      : null;
  final songs = mix?.songs ?? downloaded?.valueOrNull ?? const <LibraryItem>[];
  final isLoading = mix == null && (downloaded?.isLoading ?? false);
  final order = ref.watch(playlistSongOrderProvider(mixId));
  final shown = order.apply(songs);
  final missing = songs.isEmpty && !isLoading;

  return (
    name: item.name,
    subtitle:
        mix == null ||
            isSoundMixSeed(mix.seed) ||
            isGenreRadioSeed(mix.seed) ||
            isGenreShuffleSeed(mix.seed)
        ? null
        : S.current.basedOn(mix.seed.name),
    item: item,
    canResume: true,
    songs: songs,
    songCount: null,
    shown: shown,
    queue: null,
    listSet: item,
    body: missing ? SongSetBody.empty : SongSetBody.list,
    message: missing ? S.current.mixNoLongerAvailable : null,
    customCover: ref.watch(customPlaylistCoverProvider(mixId)),
    coverItems: songs.take(4).toList(),
    isPlayLoading: ref.watch(setPlaybackProvider) == mixId,
    onPlay: () {
      final playback = ref.read(setPlaybackProvider.notifier);
      if (!order.isDefault && shown.isNotEmpty) {
        playback.playSongs(item, shown).ignore();
      } else if (mix != null) {
        playback.playInstantMix(mix).ignore();
      } else if (songs.isNotEmpty) {
        playback.playPlaylist(item).ignore();
      }
    },
    onShuffle: () => ref
        .read(setPlaybackProvider.notifier)
        .shufflePlay(item, () async => songs)
        .ignore(),
    order: order,
    onOrderChanged: (next) =>
        ref.read(playlistSongOrderProvider(mixId).notifier).state = next,
    onSearchChanged: null,
    onLoadMore: null,
    downloadSongs: () async => songs,
    onItemUpdated: (song) =>
        ref.read(instantMixesProvider.notifier).updateSong(mixId, song),
  );
}

SongSet generatedPlaylistSet(WidgetRef ref, LibraryItem playlist) {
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
  final isLoading = today.isLoading || downloaded.isLoading;

  final (SongSetBody body, String? message) = switch (null) {
    _ when items.isNotEmpty && shown.isEmpty => (
      SongSetBody.empty,
      noSongsMatchMessage,
    ),
    _ when items.isNotEmpty => (SongSetBody.list, null),
    _ when isLoading => (SongSetBody.loading, null),
    _ when isOffline => (
      SongSetBody.offline,
      S.current.offlinePlaylistsNotice,
    ),
    _ => (
      SongSetBody.error,
      today.error?.toString() ?? S.current.playlistNoSongsYet,
    ),
  };

  return (
    name: playlist.name,
    subtitle: null,
    item: playlist,
    canResume: false,
    songs: items,
    songCount: null,
    shown: shown,
    queue: ordered,
    listSet: today.hasValue ? null : playlist,
    body: body,
    message: message,
    customCover: ref.watch(customPlaylistCoverProvider(playlist.id)),
    coverItems: (coverSongs ?? items).take(4).toList(),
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
    order: order,
    onOrderChanged: (next) =>
        ref.read(playlistSongOrderProvider(playlist.id).notifier).state = next,
    onSearchChanged: (query) =>
        ref.read(playlistSearchQueryProvider(playlist.id).notifier).state =
            query,
    onLoadMore: null,
    downloadSongs: () =>
        ref.read(playlistSongsSourceProvider).songsOf(playlist.id),
    onItemUpdated: today.hasValue
        ? ref.read(todaysPlaylistSongsProvider(playlist.id).notifier).updateItem
        : (_) {},
  );
}

SongSet onRepeatSet(WidgetRef ref) {
  final isOffline = ref.watch(isOfflineProvider);
  final onRepeat = ref.watch(onRepeatPlaylistProvider);
  final songs = ref.watch(onRepeatSongsProvider);
  final items = songs.valueOrNull ?? const <LibraryItem>[];
  final searchProvider = playlistSearchQueryProvider(
    EphemeralPlaylistId.onRepeatPrefix,
  );
  final shown = filterSongsByQuery(items, ref.watch(searchProvider));

  final (SongSetBody body, String? message) = songs.when(
    data: (list) => switch (null) {
      _ when list.isEmpty => (
        SongSetBody.empty,
        S.current.nothingPlayedLast30Days,
      ),
      _ when shown.isEmpty => (SongSetBody.empty, noSongsMatchMessage),
      _ => (SongSetBody.list, null),
    },
    error: (error, _) => (SongSetBody.error, error.toString()),
    loading: () => (SongSetBody.loading, null),
  );

  return (
    name: UserPlaylist.onRepeat.name,
    subtitle: S.current.mostPlayedLast30Days,
    item: onRepeat,
    canResume: onRepeat != null,
    songs: items,
    songCount: null,
    shown: shown,
    queue: items,
    listSet: isOffline ? onRepeat : null,
    body: body,
    message: message,
    customCover: null,
    coverItems: [?onRepeat],
    isPlayLoading:
        onRepeat != null && ref.watch(setPlaybackProvider) == onRepeat.id,
    onPlay: () {
      if (onRepeat == null || items.isEmpty) return;
      ref
          .read(setPlaybackProvider.notifier)
          .playSongs(onRepeat, items)
          .ignore();
    },
    onShuffle: () {
      if (onRepeat == null || items.isEmpty) return;
      ref
          .read(setPlaybackProvider.notifier)
          .shufflePlay(onRepeat, () async => items)
          .ignore();
    },
    order: null,
    onOrderChanged: null,
    onSearchChanged: (next) => ref.read(searchProvider.notifier).state = next,
    onLoadMore: null,
    downloadSongs: onRepeat == null
        ? null
        : () => ref.read(playlistSongsSourceProvider).songsOf(onRepeat.id),
    onItemUpdated: ref.read(onRepeatSongsProvider.notifier).updateItem,
  );
}

Map<EntityFilter, String> get likedSongsSortLabels => {
  EntityFilter.dateLiked: S.current.dateLiked,
  EntityFilter.sortName: S.current.name,
  EntityFilter.dateCreated: S.current.dateAdded,
  EntityFilter.albumArtist: S.current.albumArtist,
  EntityFilter.random: S.current.random,
};

Map<EntityFilter, String> likedSongsSortOptions(
  MediaServerCapabilities capabilities,
) => {
  for (final entry in likedSongsSortLabels.entries)
    if (entry.key != EntityFilter.dateLiked || capabilities.likedTimestamp)
      entry.key: entry.value,
};

Filter likedSongsFilter(Filter? chosen, MediaServerCapabilities capabilities) {
  if (chosen == null) return defaultLikedSongsFilter(capabilities);
  if (chosen.orderBy == EntityFilter.dateLiked &&
      !capabilities.likedTimestamp) {
    return defaultLikedSongsFilter(capabilities);
  }
  return chosen;
}

Filter nextLikedSongsFilter(EntityFilter field, Filter current) =>
    current.orderBy == field
    ? current.copyWith(desc: !current.desc)
    : Filter(
        orderBy: field,
        desc:
            field == EntityFilter.dateCreated ||
            field == EntityFilter.dateLiked,
      );

SongSet favouriteSongsSet(WidgetRef ref, Filter filter) {
  final isOffline = ref.watch(isOfflineProvider);
  final liked = ref.watch(likedSongsPlaylistProvider);
  final songs = isOffline && liked != null
      ? ref.watch(downloadedPlaylistSongsProvider(liked.id))
      : ref
            .watch(favouriteSongsListProvider(filter))
            .whenData((page) => page.items);
  final items = songs.valueOrNull ?? const <LibraryItem>[];

  final (
    SongSetBody body,
    String? message,
    List<LibraryItem> shown,
  ) = songs.when(
    data: (list) => list.isEmpty
        ? (
            SongSetBody.empty,
            isOffline
                ? S.current.likedSongsNotDownloaded
                : S.current.noSongsYet,
            list,
          )
        : (SongSetBody.list, null, list),
    error: (error, _) => (SongSetBody.error, error.toString(), items),
    loading: () => (SongSetBody.loading, null, items),
  );

  return (
    name: UserPlaylist.likedSongs.name,
    subtitle: null,
    item: liked,
    canResume: liked != null,
    songs: items,
    songCount: isOffline
        ? null
        : ref.watch(favouriteSongsProvider).valueOrNull?.totalRecordCount,
    shown: shown,
    queue: null,
    listSet: isOffline ? liked : null,
    body: body,
    message: message,
    customCover: null,
    coverItems: [?liked],
    isPlayLoading: liked != null && ref.watch(setPlaybackProvider) == liked.id,
    onPlay: () {
      if (liked == null) return;
      ref.read(setPlaybackProvider.notifier).playFavouriteSongs(liked).ignore();
    },
    onShuffle: () {
      if (liked == null) return;
      final playback = ref.read(setPlaybackProvider.notifier);
      playback.shufflePlay(liked, playback.favouriteSongs).ignore();
    },
    order: null,
    onOrderChanged: null,
    onSearchChanged: null,
    onLoadMore: isOffline
        ? null
        : () =>
              ref.read(favouriteSongsListProvider(filter).notifier).loadMore(),
    downloadSongs: liked == null
        ? null
        : () => ref
              .read(libraryActionsProvider)
              .allFavouriteSongs(
                sort: filter.orderBy.itemSort,
                descending: filter.desc,
              ),
    onItemUpdated: isOffline
        ? (_) {}
        : ref.read(favouriteSongsListProvider(filter).notifier).updateItem,
  );
}

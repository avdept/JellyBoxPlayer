import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';

enum DownloadsState { loading, failed, empty, ready }

typedef DownloadsOverview = ({
  DownloadsState state,
  Object? error,
  List<DownloadedPlaylist> playlists,
  List<DownloadedAlbum> albums,
  List<LibraryItem> songs,
  int sectionCount,
});

DownloadsOverview downloadsOverview(WidgetRef ref) {
  final albums = ref.watch(downloadedAlbumsProvider);
  final playlists = ref.watch(downloadedPlaylistsProvider);
  final songs = ref.watch(standaloneDownloadedSongsProvider);

  if (!albums.hasValue || !playlists.hasValue || !songs.hasValue) {
    final error = albums.error ?? playlists.error ?? songs.error;
    return (
      state: error != null ? DownloadsState.failed : DownloadsState.loading,
      error: error,
      playlists: const [],
      albums: const [],
      songs: const [],
      sectionCount: 0,
    );
  }

  final albumItems = albums.valueOrNull ?? const <DownloadedAlbum>[];
  final playlistItems = playlists.valueOrNull ?? const <DownloadedPlaylist>[];
  final songItems = [
    for (final song in songs.valueOrNull ?? const <DownloadedSong>[]) song.item,
  ];
  final sectionCount = [
    playlistItems,
    albumItems,
    songItems,
  ].where((items) => items.isNotEmpty).length;

  return (
    state: sectionCount == 0 ? DownloadsState.empty : DownloadsState.ready,
    error: null,
    playlists: playlistItems,
    albums: albumItems,
    songs: songItems,
    sectionCount: sectionCount,
  );
}

String downloadsCounter(WidgetRef ref) => downloadsCounterLabel(
  ref.watch(downloadedAlbumsProvider).valueOrNull?.length ?? 0,
  ref.watch(downloadedPlaylistsProvider).valueOrNull?.length ?? 0,
  ref.watch(standaloneDownloadedSongsProvider).valueOrNull?.length ?? 0,
);

String downloadsCounterLabel(
  int albumCount,
  int playlistCount,
  int songCount,
) => [
  Intl.plural(
    albumCount,
    one: '$albumCount album',
    other: '$albumCount albums',
  ),
  if (playlistCount > 0)
    Intl.plural(
      playlistCount,
      one: '$playlistCount playlist',
      other: '$playlistCount playlists',
    ),
  if (songCount > 0)
    Intl.plural(songCount, one: '$songCount song', other: '$songCount songs'),
].join(' • ');

Destination downloadedPlaylistDestination(LibraryItem item) =>
    switch (EphemeralPlaylistId.parse(item.id)?.kind) {
      EphemeralPlaylistKind.likedSongs => const FavouriteSongsDestination(),
      EphemeralPlaylistKind.onRepeat => const OnRepeatDestination(),
      EphemeralPlaylistKind.instantMix ||
      EphemeralPlaylistKind.soundMix ||
      EphemeralPlaylistKind.genreInstantMix => InstantMixDestination(item),
      EphemeralPlaylistKind.genreMix || EphemeralPlaylistKind.genreDiscovery =>
        GeneratedPlaylistDestination(item),
      EphemeralPlaylistKind.smart ||
      EphemeralPlaylistKind.shuffleAll ||
      null => PlaylistDestination(item),
    };

Future<void> playDownloaded(
  WidgetRef ref,
  LibraryItem item, {
  required void Function(String message) notify,
}) async {
  final playback = ref.read(setPlaybackProvider.notifier);
  try {
    final result = await (item.kind == ItemKind.playlist
        ? playback.playPlaylist(item)
        : playback.playAlbum(item));
    if (result == SetPlaybackResult.empty) {
      notify('Nothing to play in "${item.name}"');
    }
  } on Object catch (_) {
    notify('Could not start playing "${item.name}"');
  }
}

Future<void> deleteDownloaded(WidgetRef ref, LibraryItem item) {
  final manager = ref.read(downloadManagerProvider);
  return item.kind == ItemKind.playlist
      ? manager.deletePlaylist(item.id)
      : manager.deleteAlbum(item.id);
}

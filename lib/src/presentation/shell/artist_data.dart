import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/collection_source_provider.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/library_actions_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/shell/album_data.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

mixin ArtistData<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  LibraryItem get artist;

  void notify(String message);

  List<LibraryItem> albums = [];
  List<LibraryItem> appearsOn = [];
  List<LibraryItem> topSongs = const [];
  bool albumsLoaded = false;
  late LibraryItem details = artist;
  late int rating = artist.userData.rating;

  bool get popularHidden =>
      ref.watch(settingProvider(AppSetting.artistPopularHidden));

  bool get isPlayLoading => ref.watch(setPlaybackProvider) == artist.id;

  LibraryArtistKey get catalogKey => (artistId: artist.id, name: artist.name);

  bool get discoveryEnabled => ref.watch(catalogSourcesProvider).isNotEmpty;

  CatalogAlbum? get newestMissingAlbum {
    if (!discoveryEnabled) return null;
    final missing = ref.watch(missingAlbumsProvider(catalogKey)).valueOrNull;
    return missing?.where((album) => album.releaseDate != null).firstOrNull;
  }

  Uri? get fanartBackground {
    if (!ref.watch(fanartArtistBackgroundsProvider)) return null;
    final id = fanartArtistId(details);
    if (id == null) return null;
    return ref
        .watch(fanartArtistImagesProvider(id))
        .valueOrNull
        ?.backgrounds
        .firstOrNull
        ?.uri;
  }

  Uri? get backdropUri =>
      fanartBackground ??
      ref.read(imageServiceProvider).itemUri(artist, kind: ImageKind.backdrop);

  @override
  void initState() {
    super.initState();
    _loadAlbums();
    _loadAppearsOn();
    _loadTopSongs();
    _refreshArtist();
  }

  Future<void> _loadTopSongs() async {
    if (ref.read(settingProvider(AppSetting.artistPopularHidden))) return;
    final List<LibraryItem> songs;
    try {
      songs = await ref.read(collectionSourceProvider).topSongs(artist);
    } on Object {
      return;
    }
    if (!mounted) return;
    setState(() => topSongs = songs);
  }

  Future<void> _loadAppearsOn() async {
    final List<LibraryItem> loaded;
    try {
      loaded = await ref.read(collectionSourceProvider).appearsOn(artist.id);
    } on Object {
      return;
    }
    if (!mounted) return;
    setState(() => appearsOn = loaded);
  }

  Future<void> _loadAlbums() async {
    var loaded = albums;
    try {
      loaded = await ref.read(collectionSourceProvider).artistAlbums(artist.id);
    } on Object {
      if (!mounted) return;
    }
    if (!mounted) return;
    setState(() {
      albums = loaded;
      albumsLoaded = true;
    });
  }

  Future<void> _refreshArtist() async {
    final LibraryItem fresh;
    try {
      fresh = await ref
          .read(libraryActionsProvider)
          .lookup(artist.id, kind: ItemKind.artist);
    } on Object {
      return;
    }
    if (!mounted) return;
    setState(() {
      rating = fresh.userData.rating;
      if (fresh.overview != null) details = fresh;
    });
  }

  void onTopSongUpdated(LibraryItem updated) {
    if (!mounted) return;
    setState(() {
      topSongs = [
        for (final song in topSongs)
          if (song.id == updated.id) updated else song,
      ];
    });
  }

  Future<void> onRateArtist(int next) async {
    if (ref.read(isOfflineProvider)) {
      notify(offlineMessage);
      return;
    }
    final previous = rating;
    setState(() => rating = next);
    try {
      await rateItem(ref, artist, next);
    } on Object {
      if (mounted) setState(() => rating = previous);
      notify(offlineMessage);
    }
  }

  Future<void> onAlbumLikePressed(LibraryItem album) async {
    final updated = await toggleFavourite(ref, album);
    if (!mounted) return;
    LibraryItem replace(LibraryItem item) =>
        item.id == updated.id ? updated : item;
    setState(() {
      albums = albums.map(replace).toList();
      appearsOn = appearsOn.map(replace).toList();
    });
  }

  Future<void> onAlbumPlayPressed(LibraryItem album) => _playSet(
    album,
    () => ref.read(setPlaybackProvider.notifier).playAlbum(album),
  );

  Future<void> onArtistPlayPressed() => _playSet(
    artist,
    () => ref.read(setPlaybackProvider.notifier).playArtist(artist),
  );

  Future<void> onArtistShufflePressed() => _playSet(artist, () {
    final playback = ref.read(setPlaybackProvider.notifier);
    return playback.shufflePlay(artist, () => playback.artistSongs(artist.id));
  });

  Future<void> onTopSongPressed(LibraryItem song) => ref
      .read(playbackProvider.notifier)
      .play(song, topSongs, artist, sourceId: artist.id);

  Future<void> _playSet(
    LibraryItem setItem,
    Future<SetPlaybackResult> Function() play,
  ) async {
    try {
      final result = await play();
      if (result == SetPlaybackResult.empty) {
        notify(S.current.nothingToPlayIn(setItem.name));
      }
    } on Object catch (_) {
      notify(S.current.couldNotStartPlaying(setItem.name));
    }
  }
}

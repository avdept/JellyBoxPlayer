import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

String get offlineMessage => S.current.notAvailableOffline;

mixin AlbumData<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  LibraryItem get album;

  void notify(String message);

  void onPlayingSongChanged() {}

  final ValueNotifier<String?> playingSongId = ValueNotifier<String?>(null);
  List<LibraryItem> songs = [];
  bool isLoadingSongs = true;
  bool loadFailed = false;
  String? description;
  late bool isFavorite;
  late int albumRating;
  late List<String> genres;
  late final ImageService imageService;

  ImageProvider get albumCover => imageService.itemImage(album);

  @override
  void initState() {
    super.initState();
    isFavorite = album.userData.isFavorite;
    albumRating = album.userData.rating;
    genres = album.genres;
    description = album.overview;
    imageService = ref.read(imageServiceProvider);
    unawaited(_loadSongs());
    unawaited(_loadDescription());
    playingSongId.value = ref.read(barSongProvider)?.id;
    ref.listenManual<String?>(barSongProvider.select((song) => song?.id), (
      _,
      songId,
    ) {
      if (!mounted) return;
      playingSongId.value = songId;
      onPlayingSongChanged();
    });
  }

  @override
  void dispose() {
    playingSongId.dispose();
    super.dispose();
  }

  Future<void> _loadSongs() async {
    var downloaded = const <LibraryItem>[];
    try {
      downloaded = await ref
          .read(collectionSourceProvider)
          .downloadedAlbumSongs(album.id);
    } on Object catch (error) {
      debugPrint('[AlbumPage] could not read downloaded songs: $error');
    }
    if (!mounted) return;

    if (downloaded.isNotEmpty) {
      setState(() {
        songs = _sortedByIndex(downloaded);
        isLoadingSongs = false;
      });
    }

    await reloadSongs(silent: downloaded.isNotEmpty);
  }

  Future<void> reloadSongs({bool silent = true}) async {
    if (ref.read(isOfflineProvider)) {
      if (mounted) {
        setState(() {
          isLoadingSongs = false;
          if (!silent) loadFailed = true;
        });
      }
      return;
    }

    try {
      final response = await ref
          .read(collectionSourceProvider)
          .albumSongs(album.id);
      if (!mounted) return;
      setState(() {
        songs = _sortedByIndex(response);
        isLoadingSongs = false;
        loadFailed = false;
      });
    } on Object catch (error) {
      debugPrint('[AlbumPage] could not load songs: $error');
      unawaited(ref.read(connectivityProvider.notifier).refresh());
      if (!mounted) return;
      setState(() {
        isLoadingSongs = false;
        if (!silent) loadFailed = true;
      });
    }
  }

  Future<void> _loadDescription() async {
    if (ref.read(isOfflineProvider)) return;
    final LibraryItem fresh;
    try {
      fresh = await ref.read(collectionSourceProvider).refreshAlbum(album.id);
    } on Object {
      return;
    }
    final text = fresh.overview?.trim();
    if (!mounted) return;
    setState(() {
      albumRating = fresh.userData.rating;
      if (fresh.genres.isNotEmpty) genres = fresh.genres;
      if (text != null && text.isNotEmpty) description = text;
    });
  }

  List<LibraryItem> _sortedByIndex(List<LibraryItem> items) =>
      [...items]..sort(LibraryItem.compareAlbumOrder);

  Future<void> onPlayAlbumPressed() async {
    try {
      final result = await ref
          .read(setPlaybackProvider.notifier)
          .playAlbum(album);
      if (result == SetPlaybackResult.empty) {
        notify(S.current.nothingToPlayIn(album.name));
      }
    } on Object catch (_) {
      notify(S.current.couldNotStartPlaying(album.name));
    }
  }

  Future<void> rateAlbum(int rating) async {
    if (ref.read(isOfflineProvider)) {
      notify(offlineMessage);
      return;
    }
    final previous = albumRating;
    setState(() => albumRating = rating);
    try {
      await rateItem(ref, album, rating);
    } on Object {
      if (mounted) setState(() => albumRating = previous);
      notify(offlineMessage);
    }
  }

  Future<void> onLikeAlbumPressed() async {
    if (ref.read(isOfflineProvider)) {
      notify(offlineMessage);
      return;
    }
    final next = !isFavorite;
    setState(() => isFavorite = next);
    try {
      await ref
          .read(libraryActionsProvider)
          .setFavourite(album, favourite: next);
    } on Object {
      if (mounted) setState(() => isFavorite = !next);
      notify(offlineMessage);
      return;
    }
    ref.invalidate(favouriteAlbumsProvider);
  }

  Future<void> onSongLikePressed(LibraryItem song) async {
    if (ref.read(isOfflineProvider)) {
      notify(offlineMessage);
      return;
    }
    try {
      await ref.read(libraryActionsProvider).toggleFavourite(song);
    } on Object {
      notify(offlineMessage);
      return;
    }
    ref.invalidate(favouriteSongsProvider);
    unawaited(reloadSongs());
  }

  Future<void> onSongRated(LibraryItem song, int rating) async {
    if (ref.read(isOfflineProvider)) {
      notify(offlineMessage);
      return;
    }
    try {
      await rateItem(ref, song, rating);
    } on Object {
      notify(offlineMessage);
      rethrow;
    }
    unawaited(reloadSongs());
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/playlist_songs_batch.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';

export 'package:jplayer/src/data/backend/playlist_songs_batch.dart';

class CollectionSource {
  const CollectionSource(this._ref);

  final Ref _ref;

  Future<List<LibraryItem>> downloadedAlbumSongs(String albumId) async {
    final songs = await _ref
        .read(downloadDatabaseProvider)
        .getDownloadedSongs(albumId);
    return [for (final song in songs) song.item];
  }

  Future<List<LibraryItem>> albumSongs(String albumId) async =>
      (await _ref.read(mediaServerClientProvider).getSongs(albumId)).items;

  Future<LibraryItem> refreshAlbum(String albumId) async {
    final fresh = await _ref
        .read(mediaServerClientProvider)
        .getItem(albumId, kind: ItemKind.album);
    unawaited(_ref.read(downloadDatabaseProvider).updateDownloadedAlbum(fresh));
    return fresh;
  }

  Stream<PlaylistSongsBatch> playlistSongs(String playlistId) =>
      _ref.read(mediaServerClientProvider).streamPlaylistSongs(playlistId);

  Future<List<LibraryItem>> playlistSongsPage(String playlistId) async =>
      (await _ref.read(mediaServerClientProvider).getPlaylistSongs(playlistId))
          .items;

  Future<List<LibraryItem>> downloadedPlaylistSongs(String playlistId) async {
    final songs = await _ref
        .read(downloadDatabaseProvider)
        .getDownloadedPlaylistSongs(playlistId);
    return [for (final song in songs) song.item];
  }

  Future<List<LibraryItem>> topSongs(LibraryItem artist) =>
      _ref.read(mediaServerClientProvider).getTopSongs(artist);

  Future<List<LibraryItem>> artistAlbums(String artistId) async =>
      (await _ref
              .read(mediaServerClientProvider)
              .getAlbums(
                LibraryQuery(
                  sort: ItemSort.releaseDate,
                  direction: SortDirection.descending,
                  artistIds: [artistId],
                ),
              ))
          .items;

  Future<List<LibraryItem>> appearsOn(String artistId) async =>
      (await _ref
              .read(mediaServerClientProvider)
              .getAlbums(
                LibraryQuery(
                  sort: ItemSort.releaseDate,
                  direction: SortDirection.descending,
                  appearsOnArtistId: artistId,
                ),
              ))
          .items;
}

final collectionSourceProvider = Provider<CollectionSource>(
  CollectionSource.new,
);

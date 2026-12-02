import 'package:jplayer/src/core/smart_playlists/candidate_plan.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/domain/models/models.dart';

class ServerSongCatalog implements SongCatalog {
  ServerSongCatalog(
    this.client, {
    required this.signals,
    required this.playlists,
    this.libraryId,
    this.pageSize = 500,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final MediaServerClient client;
  final SongSignals signals;
  final PlaylistMembership playlists;
  final String? libraryId;
  final int pageSize;
  final DateTime Function() _now;

  static const Set<ItemField> _fields = {
    ItemField.audioSources,
    ItemField.genres,
    ItemField.externalIds,
    ItemField.dateAdded,
  };

  static const _scanSorts = {
    ScanOrder.dateAdded: ItemSort.dateCreated,
    ScanOrder.lastPlayed: ItemSort.datePlayed,
    ScanOrder.playCount: ItemSort.playCount,
  };

  PlannerSupport get _support {
    final capabilities = client.capabilities;
    return PlannerSupport(
      songScanSorts: {
        for (final MapEntry(key: order, value: sort) in _scanSorts.entries)
          if (capabilities.songScanSorts.contains(sort)) order,
      },
      songArtistFilter: capabilities.songArtistFilter,
      songPlayedFilter: capabilities.songPlayedFilter,
    );
  }

  @override
  Stream<CatalogPage> candidates(
    SmartRules rules, {
    required int maxScanned,
  }) async* {
    var scanned = 0;
    await for (final songs in _pages(
      planCandidates(rules, _support, now: _now()),
    )) {
      scanned += songs.length;
      final truncated = scanned >= maxScanned;
      yield CatalogPage(songs: songs, scanned: scanned, truncated: truncated);
      if (truncated) return;
    }
  }

  Stream<List<LibraryItem>> _pages(List<CandidateSource>? sources) async* {
    if (sources == null) {
      yield* _paged(client.getAllSongs);
      return;
    }
    for (final source in sources) {
      yield* _songsOf(source);
    }
  }

  Stream<List<LibraryItem>> _songsOf(CandidateSource source) =>
      switch (source) {
        GenreSongs(:final genre) => _paged(
          (query) => client.getSongsOfSet(query.copyWith(genreIds: [genre.id])),
        ),
        ArtistSongs(:final artist) => _paged(
          (query) =>
              client.getSongsOfSet(query.copyWith(artistIds: [artist.id])),
        ),
        AlbumSongs(:final album) => _once(
          () async => (await client.getSongs(album.id)).items,
        ),
        PlaylistSongs(:final playlistId) => _once(
          () => playlists.songsOf(playlistId),
        ),
        FavouriteSongs() => _paged(
          (query) => client.getAllSongs(
            query.copyWith(filters: {ItemFilterFlag.favorite}),
          ),
        ),
        PlayedSongs(:final played) => _paged(
          (query) => client.getAllSongs(
            query.copyWith(
              filters: {
                if (played) ItemFilterFlag.played else ItemFilterFlag.unplayed,
              },
            ),
          ),
        ),
        LocallyPlayedSongs(:final window, :final minPlays) => _once(
          () async => client.getItemsByIds(
            await signals.playedIn(window, minPlays: minPlays, limit: 5000),
          ),
        ),
        ScannedSongs() => _scan(source),
      };

  Stream<List<LibraryItem>> _scan(ScannedSongs source) {
    final sort = _scanSorts[source.order];
    bool reached(LibraryItem song) => switch (source.order) {
      ScanOrder.dateAdded => !_onOrAfter(song.dateAdded, source.since),
      ScanOrder.lastPlayed => !_onOrAfter(
        song.userData.lastPlayed,
        source.since,
      ),
      ScanOrder.playCount =>
        song.userData.playCount < (source.minPlayCount ?? 1),
    };
    return _paged(
      (query) => client.getAllSongs(
        query.copyWith(sort: sort, direction: SortDirection.descending),
      ),
      stopAfter: (songs) => songs.isNotEmpty && reached(songs.last),
    );
  }

  bool _onOrAfter(DateTime? value, DateTime? since) =>
      value != null && (since == null || !value.isBefore(since));

  Stream<List<LibraryItem>> _once(
    Future<List<LibraryItem>> Function() fetch,
  ) async* {
    yield await fetch();
  }

  Stream<List<LibraryItem>> _paged(
    Future<LibraryPage> Function(LibraryQuery query) fetch, {
    bool Function(List<LibraryItem> songs)? stopAfter,
  }) async* {
    var start = 0;
    while (true) {
      final page = await fetch(
        LibraryQuery(
          libraryId: libraryId,
          fields: _fields,
          startIndex: start,
          limit: pageSize,
        ),
      );
      final songs = page.items;
      if (songs.isNotEmpty) yield songs;
      if (songs.length < pageSize) return;
      if (stopAfter != null && stopAfter(songs)) return;
      start += songs.length;
    }
  }
}

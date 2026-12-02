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

  PlannerSupport get support {
    final capabilities = client.capabilities;
    return PlannerSupport(
      songScanSorts: {
        for (final sort in capabilities.songScanSorts)
          ?switch (sort) {
            ItemSort.dateCreated => ScanOrder.dateAdded,
            ItemSort.datePlayed => ScanOrder.lastPlayed,
            ItemSort.playCount => ScanOrder.playCount,
            _ => null,
          },
      },
      songArtistFilter: capabilities.songArtistFilter,
      songPlayedFilter: capabilities.songPlayedFilter,
    );
  }

  @override
  Stream<CatalogPage> candidates(
    SmartRules rules, {
    required CatalogBudget budget,
  }) async* {
    final plan = planCandidates(rules, support, now: _now());
    final sources = plan.sources;
    var scanned = 0;
    final pages = sources == null
        ? _everything()
        : _concat([for (final source in sources) _songsOf(source)]);
    await for (final songs in pages) {
      scanned += songs.length;
      final truncated = scanned >= budget.maxScanned;
      yield CatalogPage(songs: songs, scanned: scanned, truncated: truncated);
      if (truncated) return;
    }
  }

  Stream<List<LibraryItem>> _concat(
    List<Stream<List<LibraryItem>>> streams,
  ) async* {
    for (final stream in streams) {
      yield* stream;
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

  Stream<List<LibraryItem>> _everything() => _paged(client.getAllSongs);

  Stream<List<LibraryItem>> _scan(ScannedSongs source) {
    final sort = switch (source.order) {
      ScanOrder.dateAdded => ItemSort.dateCreated,
      ScanOrder.lastPlayed => ItemSort.datePlayed,
      ScanOrder.playCount => ItemSort.playCount,
    };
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

class ServerPlaylistMembership implements PlaylistMembership {
  ServerPlaylistMembership(this.client);

  final MediaServerClient client;
  final _cache = <String, Future<List<LibraryItem>>>{};

  @override
  Future<List<LibraryItem>> songsOf(String playlistId) => _cache.putIfAbsent(
    playlistId,
    () async => (await client.getPlaylistSongs(playlistId)).items,
  );
}

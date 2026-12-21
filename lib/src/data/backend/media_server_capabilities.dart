import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';

class MediaServerCapabilities {
  const MediaServerCapabilities({
    this.lyrics = true,
    this.similarAlbums = true,
    this.playlistSearch = true,
    this.playlistFavourites = true,
    this.soundSearch = false,
    this.ratings = false,
    this.albumRatingSort = false,
    this.albumPlayedSort = false,
    this.artistRatingSort = false,
    this.likedTimestamp = false,
    this.artistScopes = const {ArtistScope.albumArtists},
    this.songScanSorts = const {},
    this.songArtistFilter = false,
    this.songPlayedFilter = false,
    this.multiLibrarySelection = false,
    this.playSubmissions = false,
  });

  final bool lyrics;
  final bool similarAlbums;
  final bool playlistSearch;
  final bool playlistFavourites;
  final bool soundSearch;
  final bool ratings;
  final bool albumRatingSort;
  final bool albumPlayedSort;
  final bool artistRatingSort;
  final bool likedTimestamp;
  final Set<ArtistScope> artistScopes;
  final Set<ItemSort> songScanSorts;
  final bool songArtistFilter;
  final bool songPlayedFilter;
  final bool multiLibrarySelection;
  final bool playSubmissions;

  MediaServerCapabilities copyWith({
    bool? lyrics,
    bool? similarAlbums,
    bool? playlistSearch,
    bool? playlistFavourites,
    bool? soundSearch,
    bool? ratings,
    bool? albumRatingSort,
    bool? albumPlayedSort,
    bool? artistRatingSort,
    bool? likedTimestamp,
    Set<ArtistScope>? artistScopes,
    Set<ItemSort>? songScanSorts,
    bool? songArtistFilter,
    bool? songPlayedFilter,
    bool? multiLibrarySelection,
    bool? playSubmissions,
  }) => MediaServerCapabilities(
    lyrics: lyrics ?? this.lyrics,
    similarAlbums: similarAlbums ?? this.similarAlbums,
    playlistSearch: playlistSearch ?? this.playlistSearch,
    playlistFavourites: playlistFavourites ?? this.playlistFavourites,
    soundSearch: soundSearch ?? this.soundSearch,
    ratings: ratings ?? this.ratings,
    albumRatingSort: albumRatingSort ?? this.albumRatingSort,
    albumPlayedSort: albumPlayedSort ?? this.albumPlayedSort,
    artistRatingSort: artistRatingSort ?? this.artistRatingSort,
    likedTimestamp: likedTimestamp ?? this.likedTimestamp,
    artistScopes: artistScopes ?? this.artistScopes,
    songScanSorts: songScanSorts ?? this.songScanSorts,
    songArtistFilter: songArtistFilter ?? this.songArtistFilter,
    songPlayedFilter: songPlayedFilter ?? this.songPlayedFilter,
    multiLibrarySelection: multiLibrarySelection ?? this.multiLibrarySelection,
    playSubmissions: playSubmissions ?? this.playSubmissions,
  );
}

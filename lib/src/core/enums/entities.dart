import 'package:jplayer/generated/l10n.dart';

enum EntityFilter {
  sortName(defaultDescending: false),
  albumArtist(defaultDescending: false),
  dateCreated(defaultDescending: true),
  releaseDate(defaultDescending: true),
  dateLastContentAdded(defaultDescending: true),
  datePlayed(defaultDescending: true),
  dateLiked(defaultDescending: true),
  random(defaultDescending: false),
  rating(defaultDescending: true);

  const EntityFilter({required this.defaultDescending});

  final bool defaultDescending;

  String get label => switch (this) {
    sortName => S.current.name,
    albumArtist => S.current.albumArtist,
    dateCreated => S.current.dateAdded,
    releaseDate => S.current.releaseDate,
    dateLastContentAdded => S.current.recentlyUpdated,
    datePlayed => S.current.recentlyPlayed,
    dateLiked => S.current.dateLiked,
    random => S.current.random,
    rating => S.current.rating,
  };
}

enum ArtistFilter {
  sortName,
  dateCreated,
}

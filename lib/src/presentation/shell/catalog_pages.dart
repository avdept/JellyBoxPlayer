import 'package:flutter/widgets.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';

export 'package:jplayer/src/domain/providers/catalog_preview_provider.dart'
    show catalogPreviewProvider;
export 'package:jplayer/src/domain/providers/catalog_provider.dart';

Map<CatalogReleaseType, String> get catalogReleaseLabels => {
  CatalogReleaseType.album: S.current.albums,
  CatalogReleaseType.ep: S.current.eps,
  CatalogReleaseType.single: S.current.singles,
  CatalogReleaseType.compilation: S.current.compilations,
};

typedef CatalogReleaseSection = ({
  CatalogReleaseType type,
  List<CatalogAlbum> albums,
});

typedef CatalogDiscSection = ({int? disc, List<CatalogTrack> tracks});

List<CatalogReleaseSection> catalogReleaseSections(List<CatalogAlbum> albums) =>
    [
      for (final type in CatalogReleaseType.values)
        if ([
              for (final album in albums)
                if (album.releaseType == type) album,
            ]
            case final found when found.isNotEmpty)
          (type: type, albums: found..sort(newestCatalogAlbumFirst)),
    ];

List<CatalogDiscSection> catalogDiscSections(List<CatalogTrack> tracks) {
  final byDisc = <int?, List<CatalogTrack>>{};
  for (final track in tracks) {
    byDisc.putIfAbsent(track.discNumber, () => []).add(track);
  }
  return [
    for (final entry in byDisc.entries) (disc: entry.key, tracks: entry.value),
  ];
}

Duration catalogTracksLength(List<CatalogTrack> tracks) =>
    tracks.fold(Duration.zero, (sum, track) => sum + track.duration);

String formatCatalogFans(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
  return '$value';
}

void openSimilarArtist(BuildContext context, SimilarArtist artist) {
  final owned = artist.owned;
  if (owned != null) {
    context.open(ArtistDestination(owned));
  } else {
    context.open(CatalogArtistDestination(artist.artist));
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/shell/catalog_pages.dart';
import 'package:jplayer/src/presentation/shell/lidarr_adding.dart';

CatalogAlbum _album(String id, CatalogReleaseType type, [int? year]) =>
    CatalogAlbum(
      source: 's',
      id: id,
      title: id,
      releaseType: type,
      releaseDate: year == null ? null : DateTime(year),
    );

CatalogTrack _track(String id, {int? disc}) => CatalogTrack(
  source: 's',
  id: id,
  title: id,
  duration: const Duration(minutes: 3),
  discNumber: disc,
);

void main() {
  test('releases are grouped by type, newest first, empty types left out', () {
    final sections = catalogReleaseSections([
      _album('single', CatalogReleaseType.single, 2020),
      _album('old', CatalogReleaseType.album, 1999),
      _album('undated', CatalogReleaseType.album),
      _album('new', CatalogReleaseType.album, 2024),
    ]);

    expect(
      [for (final section in sections) section.type],
      [CatalogReleaseType.album, CatalogReleaseType.single],
    );
    expect(
      [for (final album in sections.first.albums) album.id],
      ['new', 'old', 'undated'],
    );
  });

  test('tracks are split by disc in the order the discs appear', () {
    final sections = catalogDiscSections([
      _track('a', disc: 1),
      _track('b', disc: 2),
      _track('c', disc: 1),
    ]);

    expect([for (final section in sections) section.disc], [1, 2]);
    expect([for (final track in sections.first.tracks) track.id], ['a', 'c']);
    expect(
      catalogTracksLength(sections.first.tracks),
      const Duration(minutes: 6),
    );
  });

  test('fan counts are shortened', () {
    expect(formatCatalogFans(950), '950');
    expect(formatCatalogFans(12400), '12K');
    expect(formatCatalogFans(3400000), '3.4M');
  });

  test('the Lidarr button says what Lidarr already has', () {
    const artist = LidarrArtistTarget(
      CatalogArtist(source: 's', id: '1', name: 'Artist'),
    );
    final album = LidarrAlbumTarget(_album('a', CatalogReleaseType.album));

    expect(lidarrButtonLabel(album, null), 'Add to Lidarr');
    expect(
      lidarrButtonLabel(
        album,
        const LidarrEntityStatus(LidarrEntityState.added),
      ),
      'In Lidarr, not monitored',
    );
    expect(
      lidarrButtonLabel(
        artist,
        const LidarrEntityStatus(LidarrEntityState.added),
      ),
      'Already in Lidarr',
    );
    expect(
      lidarrButtonLabel(
        album,
        const LidarrEntityStatus(LidarrEntityState.downloading, progress: 0.4),
      ),
      'Adding 40%',
    );
  });

  test('only a monitored album can be searched again', () {
    expect(
      lidarrSearchableAlbumId(
        const LidarrEntityStatus(LidarrEntityState.monitored, albumId: 7),
      ),
      7,
    );
    expect(
      lidarrSearchableAlbumId(
        const LidarrEntityStatus(LidarrEntityState.downloaded, albumId: 7),
      ),
      isNull,
    );
    expect(lidarrSearchableAlbumId(null), isNull);
  });
}

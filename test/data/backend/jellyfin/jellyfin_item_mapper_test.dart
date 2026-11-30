import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/jellyfin/mappers/jellyfin_item_mapper.dart';
import 'package:jplayer/src/data/dto/dto.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  test('NormalizationGain becomes the item gain', () {
    final song = ItemDTO.fromJson({
      'Id': 'song-1',
      'Name': 'Roads',
      'Type': 'Audio',
      'NormalizationGain': -8.3,
    }).toJellyfinLibraryItem();

    expect(song.gain, -8.3);
    expect(song.albumGain, isNull);
  });

  test('LibraryItem keeps its gains through JSON', () {
    const song = LibraryItem(
      id: 'song-1',
      name: 'Roads',
      kind: ItemKind.song,
      gain: -8.3,
      albumGain: -5,
    );

    final restored = LibraryItem.fromJson(song.toJson());

    expect(restored.gain, -8.3);
    expect(restored.albumGain, -5);
  });

  group('externalIds', () {
    test('- normalizes Jellyfin provider keys to app provider names', () {
      final album = ItemDTO.fromJson({
        'Id': 'album-1',
        'Name': 'Dummy',
        'Type': 'MusicAlbum',
        'ProviderIds': {
          'MusicBrainzAlbum': 'release-id',
          'MusicBrainzReleaseGroup': 'group-id',
          'MusicBrainzAlbumArtist': 'artist-id',
          'AudioDbAlbum': '12345',
        },
      }).toJellyfinLibraryItem();

      expect(album.externalIds, {
        ExternalIdProvider.musicBrainzAlbum: 'release-id',
        ExternalIdProvider.musicBrainzReleaseGroup: 'group-id',
        ExternalIdProvider.musicBrainzAlbumArtist: 'artist-id',
        ExternalIdProvider.audioDbAlbum: '12345',
      });
    });

    test('- passes unknown provider keys through verbatim', () {
      final song = ItemDTO.fromJson({
        'Id': 'song-1',
        'Name': 'Roads',
        'Type': 'Audio',
        'ProviderIds': {
          'MusicBrainzTrack': 'track-id',
          'MusicBrainzRecording': 'recording-id',
          'Discogs': '98765',
        },
      }).toJellyfinLibraryItem();

      expect(song.externalIds, {
        ExternalIdProvider.musicBrainzTrack: 'track-id',
        ExternalIdProvider.musicBrainzRecording: 'recording-id',
        'Discogs': '98765',
      });
    });

    test('- is empty when the server sends no ProviderIds', () {
      final song = ItemDTO.fromJson({
        'Id': 'song-1',
        'Name': 'Roads',
        'Type': 'Audio',
      }).toJellyfinLibraryItem();

      expect(song.externalIds, isEmpty);
    });

    test('- maps every item of a page', () {
      final page = ItemsWrapper.fromJson({
        'Items': [
          {
            'Id': 'a',
            'Name': 'A',
            'Type': 'MusicAlbum',
            'ProviderIds': {'MusicBrainzAlbum': 'a-release'},
          },
          {'Id': 'b', 'Name': 'B', 'Type': 'MusicAlbum'},
        ],
        'TotalRecordCount': 2,
      }).toJellyfinLibraryPage();

      expect(page.totalRecordCount, 2);
      expect(page.items.first.externalIds, {
        ExternalIdProvider.musicBrainzAlbum: 'a-release',
      });
      expect(page.items.last.externalIds, isEmpty);
    });
  });

  group('rating', () {
    LibraryItem songWith(Map<String, Object?> userData) => ItemDTO.fromJson({
      'Id': 'song-1',
      'Name': 'Roads',
      'Type': 'Audio',
      'UserData': userData,
    }).toJellyfinLibraryItem();

    test('- maps the 0-10 user rating onto five stars', () {
      expect(songWith({'Rating': 8.0}).userData.rating, 4);
      expect(songWith({'Rating': 10}).userData.rating, 5);
      expect(songWith({'Rating': 1.0}).userData.rating, 1);
    });

    test('- leaves an unrated song at zero', () {
      expect(songWith({'IsFavorite': true}).userData.rating, 0);
    });
  });
}

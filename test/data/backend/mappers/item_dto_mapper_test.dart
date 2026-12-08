import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/mappers/item_dto_mapper.dart';
import 'package:jplayer/src/data/dto/dto.dart';
import 'package:jplayer/src/domain/models/models.dart';

ItemDTO _song() => ItemDTO.fromJson({
  'Id': 'song-1',
  'Name': 'Roads',
  'Type': 'Audio',
  'IndexNumber': 3,
  'RunTimeTicks': 3000000000,
  'AlbumId': 'album-1',
  'Album': 'Dummy',
  'AlbumArtist': 'Portishead',
  'AlbumArtists': [
    {'Id': 'artist-1', 'Name': 'Portishead'},
  ],
  'AlbumPrimaryImageTag': 'album-tag',
  'BackdropImageTags': ['backdrop-1', 'backdrop-2'],
  'ImageTags': {'Primary': 'song-tag'},
  'ProviderIds': {
    'MusicBrainzTrack': 'mb-track-1',
    'MusicBrainzAlbum': ' mb-album-1 ',
    'Imdb': '',
    'Tvdb': null,
  },
  'HasLyrics': true,
  'DateCreated': '2025-03-14T09:26:53.5897932Z',
  'UserData': {
    'PlaybackPositionTicks': 12340000,
    'PlayCount': 4,
    'IsFavorite': true,
    'Played': true,
    'LastPlayedDate': '2026-11-30T21:04:05.0000000Z',
  },
  'MediaSources': [
    {
      'Container': 'flac',
      'MediaStreams': [
        {
          'Type': 'Audio',
          'Codec': 'flac',
          'BitRate': 900000,
          'SampleRate': 44100,
          'BitDepth': 16,
          'Channels': 2,
          'ChannelLayout': 'stereo',
        },
      ],
    },
  ],
});

void main() {
  group('ItemDTOMapping', () {
    test('- maps every field to its LibraryItem equivalent', () {
      final item = _song().toLibraryItem();

      expect(item.id, 'song-1');
      expect(item.name, 'Roads');
      expect(item.kind, ItemKind.song);
      expect(item.indexNumber, 3);
      expect(item.duration, const Duration(minutes: 5));
      expect(item.albumId, 'album-1');
      expect(item.albumName, 'Dummy');
      expect(item.albumArtist, 'Portishead');
      expect(item.albumArtists, [
        const ArtistRef(id: 'artist-1', name: 'Portishead'),
      ]);
      expect(item.images.primary, 'song-tag');
      expect(item.images.albumPrimary, 'album-tag');
      expect(item.images.backdrops, ['backdrop-1', 'backdrop-2']);
      expect(item.hasLyrics, isTrue);
      expect(item.userData.position, const Duration(milliseconds: 1234));
      expect(item.userData.playCount, 4);
      expect(item.userData.isFavorite, isTrue);
      expect(item.userData.played, isTrue);
      expect(item.userData.lastPlayed, DateTime.utc(2026, 11, 30, 21, 4, 5));
      expect(
        item.dateAdded,
        DateTime.utc(2025, 3, 14, 9, 26, 53, 589, 793),
      );
      expect(item.audioSources, hasLength(1));
      expect(item.audioSources.single.container, 'flac');
      expect(item.audioSources.single.codec, 'flac');
      expect(item.audioSources.single.bitRate, 900000);
      expect(item.audioSources.single.sampleRate, 44100);
      expect(item.audioSources.single.bitDepth, 16);
      expect(item.audioSources.single.channels, 2);
      expect(item.audioSources.single.channelLayout, 'stereo');
      expect(item.externalIds, {
        'MusicBrainzTrack': 'mb-track-1',
        'MusicBrainzAlbum': 'mb-album-1',
      });
    });

    test('- treats the zero date and missing dates as unknown', () {
      final item = ItemDTO.fromJson({
        'Id': 'x',
        'Name': 'x',
        'Type': 'Audio',
        'DateCreated': '0001-01-01T00:00:00.0000000Z',
        'UserData': {'PlayCount': 0},
      }).toLibraryItem();

      expect(item.dateAdded, isNull);
      expect(item.userData.lastPlayed, isNull);
    });

    test('- maps each Jellyfin item type to the matching ItemKind', () {
      ItemKind kindOf(String type) => ItemDTO.fromJson({
        'Id': 'x',
        'Name': 'x',
        'Type': type,
      }).toLibraryItem().kind;

      expect(kindOf('Audio'), ItemKind.song);
      expect(kindOf('MusicAlbum'), ItemKind.album);
      expect(kindOf('Artist'), ItemKind.artist);
      expect(kindOf('MusicArtist'), ItemKind.artist);
      expect(kindOf('Playlist'), ItemKind.playlist);
      expect(kindOf('MusicGenre'), ItemKind.genre);
      expect(kindOf('CollectionFolder'), ItemKind.library);
      expect(kindOf('Library'), ItemKind.library);
      expect(kindOf('SomethingElse'), ItemKind.unknown);
    });
  });

  group('song count', () {
    test('- albums take it from ChildCount', () {
      final album = ItemDTO.fromJson({
        'Id': 'album-1',
        'Name': 'Dummy',
        'Type': 'MusicAlbum',
        'ChildCount': 11,
      }).toLibraryItem();

      expect(album.songCount, 11);
    });

    test('- other items ignore ChildCount', () {
      final playlist = ItemDTO.fromJson({
        'Id': 'playlist-1',
        'Name': 'Mix',
        'Type': 'Playlist',
        'ChildCount': 40,
      }).toLibraryItem();

      expect(playlist.songCount, isNull);
    });

    test('- survives the JSON round-trip', () {
      const album = LibraryItem(
        id: 'album-1',
        name: 'Dummy',
        kind: ItemKind.album,
        songCount: 11,
      );

      expect(LibraryItem.fromJson(album.toJson()).songCount, 11);
    });
  });

  group('ItemsWrapperMapping', () {
    test('- maps items and preserves totalRecordCount', () {
      final wrapper = ItemsWrapper.fromJson({
        'Items': [
          {'Id': 'a', 'Name': 'Album A', 'Type': 'MusicAlbum'},
          {'Id': 'b', 'Name': 'Album B', 'Type': 'MusicAlbum'},
        ],
        'TotalRecordCount': 42,
      });

      final page = wrapper.toLibraryPage();

      expect(page.totalRecordCount, 42);
      expect(page.items.map((i) => i.id), ['a', 'b']);
      expect(page.items, everyElement(isA<LibraryItem>()));
    });
  });

  group('LibraryItem JSON round-trip', () {
    test('- keeps externalIds through toJson and fromJson', () {
      const item = LibraryItem(
        id: 'song-1',
        name: 'Roads',
        kind: ItemKind.song,
        externalIds: {ExternalIdProvider.musicBrainzTrack: 'track-id'},
      );

      final restored = LibraryItem.fromJson(item.toJson());

      expect(restored.externalIds, item.externalIds);
      expect(
        LibraryItem.fromJson({
          'id': 'x',
          'name': 'x',
          'kind': 'song',
        }).externalIds,
        isEmpty,
      );
    });
  });

  group('PlaybackUserData JSON round-trip', () {
    test('- serializes and deserializes through DurationMillisConverter', () {
      const data = PlaybackUserData(
        position: Duration(milliseconds: 1234),
        playCount: 2,
        isFavorite: true,
      );

      final restored = PlaybackUserData.fromJson(data.toJson());

      expect(restored, data);
    });
  });

  group('LibraryItem JSON round-trip', () {
    test('- serializes and deserializes back to an equal value', () {
      final item = _song().toLibraryItem();

      final restored = LibraryItem.fromJson(item.toJson());

      expect(restored, item);
    });
  });

  group('primary image', () {
    test('- ignores the Emby pointer fields', () {
      final album = ItemDTO.fromJson({
        'Id': '73',
        'Name': 'Raised on Whipped Cream',
        'Type': 'MusicAlbum',
        'ImageTags': <String, String>{},
        'PrimaryImageTag': 'emby-only',
        'PrimaryImageItemId': '52',
      }).toLibraryItem();

      expect(album.images.primary, isNull);
      expect(album.images.primaryItemId, isNull);
      expect(album.primaryImageId, '73');
    });
  });

  group('play count', () {
    test('- does not invent a play count from the played flag', () {
      final song = ItemDTO.fromJson({
        'Id': '11',
        'Name': 'Android of the Sandstorm',
        'Type': 'Audio',
        'UserData': {'Played': true, 'PlayCount': 0},
      }).toLibraryItem();

      expect(song.userData.played, isTrue);
      expect(song.userData.playCount, 0);
    });
  });

  group('release date', () {
    test('- keeps the premiere date as a calendar day in UTC', () {
      final album = ItemDTO.fromJson({
        'Id': 'album-1',
        'Name': 'Dummy',
        'Type': 'MusicAlbum',
        'ProductionYear': 1994,
        'PremiereDate': '1994-08-22T00:00:00.0000000Z',
      }).toLibraryItem();

      expect(album.originalReleaseDate, DateTime(1994, 8, 22));
      expect(album.productionYear, 1994);
    });

    test('- leaves the date empty when the server sends only a year', () {
      final album = ItemDTO.fromJson({
        'Id': 'album-1',
        'Name': 'Dummy',
        'Type': 'MusicAlbum',
        'ProductionYear': 1994,
      }).toLibraryItem();

      expect(album.originalReleaseDate, isNull);
    });
  });
}

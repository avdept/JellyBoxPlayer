import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/subsonic/mappers/subsonic_item_mapper.dart';
import 'package:jplayer/src/data/dto/subsonic/subsonic_dto.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  final navidromeSong = <String, Object?>{
    'id': '2TO8LEnlJyT57oDGrCERzu',
    'parent': '6Y0ydCZlaByk73N7b6FJH1',
    'isDir': false,
    'title': 'Gonna Stay',
    'album': 'The World of Hypocrisy',
    'artist': 'Kadawatha',
    'track': 4,
    'year': 2014,
    'genre': 'Alternative Rock',
    'coverArt': 'mf-2TO8LEnlJyT57oDGrCERzu',
    'size': 7815422,
    'contentType': 'audio/mpeg',
    'suffix': 'mp3',
    'duration': 191,
    'bitRate': 320,
    'path': 'Kadawatha/The World of Hypocrisy/01-04 - Gonna Stay.mp3',
    'discNumber': 1,
    'created': '2026-09-18T14:49:54.671618003Z',
    'albumId': '6Y0ydCZlaByk73N7b6FJH1',
    'artistId': '5wLuHJSG0FnF1oAeYr9kcx',
    'type': 'music',
    'musicBrainzId': '37ac48b6-dc4d-4b5e-a19b-e43ddda26bf9',
    'genres': [
      {'name': 'Alternative Rock'},
      {'name': 'Rock'},
    ],
    'channelCount': 2,
    'samplingRate': 44100,
    'bitDepth': 0,
    'artists': [
      {'id': '5wLuHJSG0FnF1oAeYr9kcx', 'name': 'Kadawatha'},
    ],
    'displayArtist': 'Kadawatha',
    'albumArtists': [
      {'id': '5wLuHJSG0FnF1oAeYr9kcx', 'name': 'Kadawatha'},
    ],
    'displayAlbumArtist': 'Kadawatha',
    'playCount': 3,
    'played': '2026-09-18T14:53:19Z',
    'starred': '2026-09-18T14:52:59.655054214Z',
    'userRating': 4,
  };

  group('SubsonicChildDTO.toLibraryItem', () {
    test('- reads OpenSubsonic ReplayGain', () {
      final song = SubsonicChildDTO.fromJson({
        ...navidromeSong,
        'replayGain': {'trackGain': -7.4, 'albumGain': -6.1, 'trackPeak': 1},
      }).toLibraryItem();

      expect(song.gain, -7.4);
      expect(song.albumGain, -6.1);
    });

    test('- treats a zero ReplayGain as missing', () {
      final song = SubsonicChildDTO.fromJson({
        ...navidromeSong,
        'replayGain': {'trackGain': -7.4, 'albumGain': 0},
      }).toLibraryItem();

      expect(song.gain, -7.4);
      expect(song.albumGain, isNull);
    });

    test('- maps a Navidrome song', () {
      final song = SubsonicChildDTO.fromJson(navidromeSong).toLibraryItem();

      expect(song.kind, ItemKind.song);
      expect(song.id, '2TO8LEnlJyT57oDGrCERzu');
      expect(song.name, 'Gonna Stay');
      expect(song.indexNumber, 4);
      expect(song.discNumber, 1);
      expect(song.duration, const Duration(seconds: 191));
      expect(song.productionYear, 2014);
      expect(song.albumId, '6Y0ydCZlaByk73N7b6FJH1');
      expect(song.albumName, 'The World of Hypocrisy');
      expect(song.albumArtist, 'Kadawatha');
      expect(song.artists.single.id, '5wLuHJSG0FnF1oAeYr9kcx');
      expect(song.genres, ['Alternative Rock', 'Rock']);
      expect(song.images.primary, 'mf-2TO8LEnlJyT57oDGrCERzu');
      expect(song.images.albumPrimary, 'al-6Y0ydCZlaByk73N7b6FJH1');
      expect(song.images.hasCover, isTrue);
      expect(song.hasLyrics, isTrue);
      expect(song.userData.playCount, 3);
      expect(song.userData.played, isTrue);
      expect(song.userData.isFavorite, isTrue);
      expect(song.userData.rating, 4);
      expect(song.userData.lastPlayed, DateTime.utc(2026, 9, 18, 14, 53, 19));
      expect(
        song.dateAdded,
        DateTime.utc(2026, 9, 18, 14, 49, 54, 671, 618),
      );
      expect(song.externalIds, {
        ExternalIdProvider.musicBrainzRecording:
            '37ac48b6-dc4d-4b5e-a19b-e43ddda26bf9',
      });

      final source = song.audioSources.single;
      expect(source.container, 'mp3');
      expect(source.codec, 'mp3');
      expect(source.bitRate, 320000);
      expect(source.sampleRate, 44100);
      expect(source.channels, 2);
      expect(source.bitDepth, isNull);
    });

    test('- treats a missing or out-of-range user rating as unrated', () {
      LibraryItem songWith(Object? userRating) => SubsonicChildDTO.fromJson({
        'id': 's1',
        'title': 'Song',
        if (userRating != null) 'userRating': userRating,
      }).toLibraryItem();

      expect(songWith(null).userData.rating, 0);
      expect(songWith(0).userData.rating, 0);
      expect(songWith(9).userData.rating, 5);
    });

    test('- falls back to legacy single-valued fields', () {
      final song = SubsonicChildDTO.fromJson({
        'id': 's1',
        'title': 'Old Client Song',
        'artist': 'Solo',
        'artistId': 'ar-solo',
        'genre': 'Jazz',
        'musicBrainzId': '',
      }).toLibraryItem();

      expect(song.artists, [const ArtistRef(id: 'ar-solo', name: 'Solo')]);
      expect(song.albumArtists, [
        const ArtistRef(id: 'ar-solo', name: 'Solo'),
      ]);
      expect(song.genres, ['Jazz']);
      expect(song.externalIds, isEmpty);
      expect(song.images.hasCover, isFalse);
      expect(song.userData.isFavorite, isFalse);
      expect(song.audioSources.single.codec, isNull);
    });

    test('- derives the codec from the suffix and bit depth', () {
      expect(subsonicCodecForSuffix('m4a', bitDepth: 16), 'alac');
      expect(subsonicCodecForSuffix('m4a', bitDepth: 0), 'aac');
      expect(subsonicCodecForSuffix('M4A'), 'aac');
      expect(subsonicCodecForSuffix('flac', bitDepth: 24), 'flac');
      expect(subsonicCodecForSuffix('ogg'), 'vorbis');
      expect(subsonicCodecForSuffix('wav'), 'pcm');
      expect(subsonicCodecForSuffix('opus'), 'opus');
      expect(subsonicCodecForSuffix(''), isNull);
      expect(subsonicCodecForSuffix(null), isNull);
    });

    test('- tells AAC from ALAC by bit rate when both have a bit depth', () {
      String? codec(int? bitRate, {int? channels, int? sampleRate}) =>
          subsonicCodecForSuffix(
            'm4a',
            bitDepth: 16,
            bitRate: bitRate,
            sampleRate: sampleRate,
            channels: channels,
          );

      expect(codec(128, channels: 2), 'aac');
      expect(codec(320, channels: 2), 'aac');
      expect(codec(553, channels: 2), 'alac');
      expect(codec(1411, channels: 2), 'alac');

      expect(codec(128, channels: 1), 'aac');
      expect(codec(300, channels: 1), 'alac');

      expect(codec(320), 'aac');
      expect(codec(321), 'alac');
      expect(codec(null, channels: 2), 'alac');
      expect(codec(0, channels: 2), 'alac');

      expect(codec(198, channels: 2, sampleRate: 16000), 'alac');
      expect(codec(275, channels: 2, sampleRate: 22050), 'alac');
      expect(codec(128, channels: 2, sampleRate: 22050), 'aac');
      expect(codec(320, channels: 2, sampleRate: 96000), 'aac');
    });

    test('- passes channels and sample rate on to the codec guess', () {
      String? codec(Map<String, Object?> audio) => SubsonicChildDTO.fromJson({
        'id': 's1',
        'title': 'Song',
        'suffix': 'm4a',
        'bitDepth': 16,
        ...audio,
      }).toLibraryItem().audioSources.single.codec;

      expect(
        codec({'bitRate': 640, 'channelCount': 6, 'samplingRate': 48000}),
        'aac',
      );
      expect(
        codec({'bitRate': 198, 'channelCount': 2, 'samplingRate': 16000}),
        'alac',
      );
    });

    test(
      '- describes the stored file even when a server profile would transcode',
      () {
        final song = SubsonicChildDTO.fromJson({
          'id': 's1',
          'title': 'Profiled',
          'suffix': 'flac',
          'bitDepth': 24,
          'transcodedSuffix': 'mp3',
          'transcodedContentType': 'audio/mpeg',
        }).toLibraryItem();

        expect(song.audioSources.single.container, 'flac');
        expect(song.audioSources.single.codec, 'flac');
        expect(song.audioSources.single.bitDepth, 24);
      },
    );

    test('- drops artist references without an id', () {
      final song = SubsonicChildDTO.fromJson({
        'id': 's1',
        'title': 'Various',
        'artist': 'Unknown Artist',
        'artists': [
          {'id': '', 'name': 'Nameless'},
          {'id': 'ar-2', 'name': 'Named'},
        ],
      }).toLibraryItem();

      expect(song.artists, [const ArtistRef(id: 'ar-2', name: 'Named')]);
      expect(song.albumArtists, isEmpty);
      expect(song.albumArtist, 'Unknown Artist');
    });
  });

  group('playlist entry ids', () {
    test('- encode the index and song id and decode them back', () {
      final id = subsonicPlaylistEntryId(7, 'abc:def');
      expect(id, '7:abc:def');
      expect(subsonicPlaylistEntryOf(id), (index: 7, songId: 'abc:def'));
    });

    test('- reject foreign entry ids', () {
      expect(subsonicPlaylistEntryOf('no-colon'), isNull);
      expect(subsonicPlaylistEntryOf('x:song'), isNull);
      expect(subsonicPlaylistEntryOf('-1:song'), isNull);
    });
  });

  test('SubsonicAlbumDTO.toLibraryItem maps album fields', () {
    final album = SubsonicAlbumDTO.fromJson({
      'id': '7v5oTkdcIEWmzlnS3TnrmZ',
      'name': 'Netherworlds',
      'artist': 'Insomnium',
      'artistId': '4klmAi1GYLIVuzBiUxu6re',
      'songCount': 1,
      'duration': 375,
      'created': '2026-09-11T07:56:12.268534116Z',
      'genre': 'Metal',
      'genres': [
        {'name': 'Metal'},
      ],
      'musicBrainzId': '',
      'artists': [
        {'id': '4klmAi1GYLIVuzBiUxu6re', 'name': 'Insomnium'},
      ],
      'displayArtist': 'Insomnium',
      'starred': '2026-09-18T14:52:59Z',
      'playCount': 2,
      'releaseTypes': ['Album', 'Live'],
      'originalReleaseDate': {'year': 2026, 'month': 9, 'day': 5},
    }).toLibraryItem();

    expect(album.kind, ItemKind.album);
    expect(album.albumId, album.id);
    expect(album.albumArtist, 'Insomnium');
    expect(album.albumArtists.single.id, '4klmAi1GYLIVuzBiUxu6re');
    expect(album.artistLabel, 'Insomnium');
    expect(album.genres, ['Metal']);
    expect(album.duration, const Duration(seconds: 375));
    expect(album.songCount, 1);
    expect(album.images.primary, 'al-7v5oTkdcIEWmzlnS3TnrmZ');
    expect(album.userData.isFavorite, isTrue);
    expect(album.userData.playCount, 2);
    expect(album.externalIds, isEmpty);
    expect(album.releaseTypes, ['Album', 'Live']);
    expect(album.originalReleaseDate, DateTime(2026, 9, 5));
  });

  test('SubsonicArtistDTO.toLibraryItem maps artist fields', () {
    final artist = SubsonicArtistDTO.fromJson({
      'id': 'ar1',
      'name': 'Insomnium',
      'coverArt': 'ar-ar1_9b51ff9d4a89241c',
      'albumCount': 1,
      'musicBrainzId': 'mbid-1',
    }).toLibraryItem();

    expect(artist.kind, ItemKind.artist);
    expect(artist.images.primary, 'ar-ar1_9b51ff9d4a89241c');
    expect(artist.images.backdrops, isEmpty);
    expect(artist.externalIds, {
      ExternalIdProvider.musicBrainzArtist: 'mbid-1',
    });

    final bare = SubsonicArtistDTO.fromJson({
      'id': 'ar2',
      'name': 'No Art',
    }).toLibraryItem();
    expect(bare.images.primary, 'ar-ar2');
  });

  test('ids that already name their type are used as cover ids', () {
    final album = SubsonicAlbumDTO.fromJson({
      'id': 'album-4',
      'name': 'Blue',
      'artistId': 'artist-1',
      'artist': 'Joni Mitchell',
    }).toLibraryItem();
    final artist = SubsonicArtistDTO.fromJson({
      'id': 'artist-1',
      'name': 'Joni Mitchell',
    }).toLibraryItem();
    final playlist = SubsonicPlaylistDTO.fromJson({
      'id': 'pl-7',
      'name': 'Road trip',
    }).toLibraryItem();

    expect(album.images.primary, 'album-4');
    expect(artist.images.primary, 'artist-1');
    expect(playlist.images.primary, 'pl-7');
    expect(
      subsonicArtIdFor(
        'deadbeef-1234-4abc-8def-0123456789ab',
        prefix: subsonicPlaylistArtPrefix,
      ),
      'pl-deadbeef-1234-4abc-8def-0123456789ab',
    );
  });

  test('Navidrome smart playlists come through as read-only', () {
    LibraryItem playlistWith(Map<String, Object?> extra) =>
        SubsonicPlaylistDTO.fromJson({
          'id': 'pl1',
          'name': 'Rated rock',
          ...extra,
        }).toLibraryItem();

    expect(playlistWith({'readonly': true}).readOnly, isTrue);
    expect(playlistWith({}).readOnly, isFalse);
  });

  test('SubsonicPlaylistDTO.toLibraryItem maps playlist fields', () {
    final playlist = SubsonicPlaylistDTO.fromJson({
      'id': 'pl1',
      'name': 'Road trip',
      'comment': 'windows down',
      'public': true,
      'songCount': 12,
      'duration': 3000,
      'coverArt': 'pl-pl1',
    }).toLibraryItem();

    expect(playlist.kind, ItemKind.playlist);
    expect(playlist.overview, 'windows down');
    expect(playlist.duration, const Duration(seconds: 3000));
    expect(playlist.images.primary, 'pl-pl1');
  });

  test('subsonicPlainText strips tags and entities from biographies', () {
    expect(
      subsonicPlainText('Hello <a href="x">there</a> &amp; &quot;you&quot;'),
      'Hello there & "you"',
    );
    expect(subsonicPlainText('  <p></p> '), isNull);
    expect(subsonicPlainText(null), isNull);
  });

  test('genres and music folders become browsable items', () {
    final genre = const SubsonicGenreDTO(
      value: 'Heavy Metal',
      songCount: 96,
      albumCount: 9,
    ).toLibraryItem();
    expect(genre.kind, ItemKind.genre);
    expect(genre.id, 'Heavy Metal');
    expect(genre.name, 'Heavy Metal');

    final library = SubsonicMusicFolderDTO.fromJson({
      'id': 1,
      'name': 'Music Library',
    }).toLibraryItem();
    expect(library.kind, ItemKind.library);
    expect(library.id, '1');
    expect(library.collectionType, 'music');
  });
}

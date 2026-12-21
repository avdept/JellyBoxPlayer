import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/letter_index.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/jellyfin/jellyfin_client.dart';
import 'package:jplayer/src/data/backend/mappers/item_dto_mapper.dart';
import 'package:jplayer/src/data/backend/remote_access.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/dto/dto.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:mocktail/mocktail.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

void main() {
  late JellyfinClient client;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
    registerFallbackValue(const Stream<Uint8List>.empty());
  });

  setUp(() {
    client = JellyfinClient(
      dio: Dio(),
      baseUrl: 'http://jelly.local:8096',
      userId: 'user-1',
      token: 'token-1',
      deviceId: 'device-1',
    );
  });

  LibraryItem songWith({
    String? container,
    String? codec,
    int? bitRate,
    int? sampleRate,
    int? bitDepth,
  }) => ItemDTO.fromJson({
    'Id': 'song-1',
    'Name': 'Roads',
    'Type': 'Audio',
    'MediaSources': [
      {
        'Container': container,
        'MediaStreams': [
          {
            'Type': 'Audio',
            'Codec': codec,
            'BitRate': bitRate,
            'SampleRate': sampleRate,
            'BitDepth': bitDepth,
          },
        ],
      },
    ],
  }).toLibraryItem();

  LibraryItem imageSong({
    String? primary,
    String? albumId,
    String? albumPrimary,
  }) => LibraryItem(
    id: 'song-1',
    name: 'Roads',
    kind: ItemKind.song,
    albumId: albumId,
    images: ImageRefs(primary: primary, albumPrimary: albumPrimary),
  );

  LibraryItem albumWith({
    required String id,
    String? primary,
    List<String> backdrops = const [],
  }) => LibraryItem(
    id: id,
    name: 'Dummy',
    kind: ItemKind.album,
    images: ImageRefs(primary: primary, backdrops: backdrops),
  );

  group('getLyrics', () {
    late MockHttpClientAdapter mockAdapter;
    late JellyfinClient lyricsClient;

    setUp(() {
      mockAdapter = MockHttpClientAdapter();
      lyricsClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = mockAdapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
    });

    void respondWith(int statusCode, Object? body) {
      when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer(
        (_) async => ResponseBody.fromString(
          jsonEncode(body),
          statusCode,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
    }

    test('- maps the payload onto synced lyrics', () async {
      respondWith(200, {
        'Metadata': {'IsSynced': true},
        'Lyrics': [
          {'Text': 'first line', 'Start': 0},
          {'Text': 'second line', 'Start': 100000000},
        ],
      });

      final lyrics = await lyricsClient.getLyrics('song-1');

      expect(lyrics!.isSynced, isTrue);
      expect(lyrics.lines.map((line) => line.text), [
        'first line',
        'second line',
      ]);
      expect(lyrics.lines.last.start, const Duration(seconds: 10));
    });

    test('- returns null when the track has no lyrics', () async {
      respondWith(404, {'error': 'not found'});

      expect(await lyricsClient.getLyrics('song-1'), isNull);
    });

    test('- returns null when the server predates the endpoint', () async {
      respondWith(400, {'error': 'bad request'});

      expect(await lyricsClient.getLyrics('song-1'), isNull);
    });

    test('- surfaces any other failure', () async {
      respondWith(500, {'error': 'boom'});

      await expectLater(
        lyricsClient.getLyrics('song-1'),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('resolveStreamSource', () {
    StreamTargetProfile capped(int kbps) => StreamTargetProfile.localPlayer(
      isAndroid: false,
    ).withPreference(StreamPreference(maxBitRate: kbps));

    test('- plays a radio station straight from its remote URL', () async {
      final station = ItemDTO.fromJson({
        'Id': 'radio-1',
        'Name': 'TECHNO',
        'Type': 'Audio',
        'Path': 'https://radio.example/stream',
        'MediaSources': [
          {'Id': 'mediasource_radio-1', 'Container': 'strm'},
        ],
      }).toLibraryItem();

      final source = await client.resolveStreamSource(
        station,
        playSessionId: 'session-1',
        target: capped(128),
      );

      expect(source.uri, Uri.parse('https://radio.example/stream'));
      expect(source.location, isNull);
      expect(source.isHls, isFalse);
      expect(source.requiresTranscode, isFalse);
      expect(source.mimeType, 'audio/mpeg');
    });

    test('- caps a source over the limit and reports what arrives', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'flac', codec: 'flac', bitRate: 1000000),
        playSessionId: 'session-1',
        target: capped(192),
      );

      expect(source.requiresTranscode, isTrue);
      expect(source.uri.path, '/Audio/song-1/main.m3u8');
      expect(source.uri.queryParameters['AudioCodec'], 'aac');
      expect(source.uri.queryParameters['MaxStreamingBitrate'], '192000');
      expect(source.uri.queryParameters['AudioBitRate'], '192000');
      expect(source.delivered?.codec, 'aac');
      expect(source.delivered?.bitRate, 192000);
    });

    test('- reports no more than the 256k Jellyfin encodes to', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'flac', codec: 'flac', bitRate: 1000000),
        playSessionId: 'session-1',
        target: capped(320),
      );

      expect(source.uri.queryParameters['AudioBitRate'], '320000');
      expect(source.delivered?.bitRate, 256000);
    });

    test('- direct plays a source under the limit', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'mp3', codec: 'mp3', bitRate: 128000),
        playSessionId: 'session-1',
        target: capped(192),
      );

      expect(source.requiresTranscode, isFalse);
      expect(source.uri.path, '/Audio/song-1/universal');
      expect(
        source.uri.queryParameters.containsKey('MaxStreamingBitrate'),
        isFalse,
      );
      expect(source.uri.queryParameters.containsKey('AudioBitRate'), isFalse);
      expect(source.delivered?.codec, 'mp3');
      expect(source.delivered?.bitRate, 128000);
    });

    test(
      '- leaves the server no room to transcode a source exactly at the cap',
      () async {
        final source = await client.resolveStreamSource(
          songWith(container: 'mp3', codec: 'mp3', bitRate: 320000),
          playSessionId: 'session-1',
          target: capped(320),
        );

        expect(source.requiresTranscode, isFalse);
        expect(source.mimeType, 'audio/mpeg');
        expect(
          source.uri.queryParameters.containsKey('MaxStreamingBitrate'),
          isFalse,
        );
        expect(source.uri.queryParameters['Container'], contains('mp3'));
      },
    );

    test('- caps a forced transcode', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'mp3', codec: 'mp3', bitRate: 128000),
        playSessionId: 'session-1',
        target: capped(192),
        forceTranscode: true,
      );

      expect(source.requiresTranscode, isTrue);
      expect(source.uri.queryParameters['AudioBitRate'], '192000');
    });

    test('- sends no bitrate when uncapped', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'flac', codec: 'flac', bitRate: 1000000),
        playSessionId: 'session-1',
        target: StreamTargetProfile.localPlayer(isAndroid: false),
      );

      expect(
        source.uri.queryParameters.containsKey('MaxStreamingBitrate'),
        isFalse,
      );
      expect(source.uri.queryParameters.containsKey('AudioBitRate'), isFalse);
      expect(source.delivered?.bitRate, 1000000);
    });

    test(
      '- returns a direct-play universal URL for a supported container',
      () async {
        final source = await client.resolveStreamSource(
          songWith(container: 'mp3', codec: 'mp3'),
          playSessionId: 'session-1',
          target: StreamTargetProfile.localPlayer(isAndroid: false),
        );

        expect(source.isHls, isFalse);
        expect(source.outputContainer, 'mp3');
        expect(source.mimeType, 'audio/mpeg');
        expect(source.uri.path, '/Audio/song-1/universal');
        expect(source.uri.queryParameters['UserId'], 'user-1');
        expect(source.uri.queryParameters['ApiKey'], 'token-1');
        expect(source.uri.queryParameters['DeviceId'], 'device-1');
        expect(source.uri.queryParameters['PlaySessionId'], 'session-1');
        expect(source.uri.queryParameters['MediaSourceId'], 'song-1');
        expect(source.uri.queryParameters['TranscodingProtocol'], 'http');
        expect(
          source.uri.queryParameters.containsKey('SegmentContainer'),
          isFalse,
        );
      },
    );

    test(
      '- serves a renderer that wants extensions a static file URL',
      () async {
        final source = await client.resolveStreamSource(
          songWith(container: 'flac', codec: 'flac', sampleRate: 44100),
          playSessionId: 'session-1',
          target: StreamTargetProfile.renderer(
            sinkMimeTypes: const {'audio/mpeg', 'audio/flac'},
          ).constrained(extensionInPath: true, maxSampleRate: 48000),
        );

        expect(source.uri.path, '/Audio/song-1/stream.flac');
        expect(source.uri.queryParameters['static'], 'true');
        expect(source.uri.queryParameters['ApiKey'], 'token-1');
        expect(source.uri.queryParameters['MediaSourceId'], 'song-1');
        expect(source.uri.queryParameters.containsKey('Container'), isFalse);
        expect(source.requiresTranscode, isFalse);
        expect(source.mimeType, 'audio/flac');
      },
    );

    test(
      '- transcodes hi-res FLAC for a limited renderer, with the extension',
      () async {
        final source = await client.resolveStreamSource(
          songWith(
            container: 'flac',
            codec: 'flac',
            sampleRate: 96000,
            bitDepth: 24,
          ),
          playSessionId: 'session-1',
          target: StreamTargetProfile.renderer(
            sinkMimeTypes: const {'audio/mpeg', 'audio/flac'},
          ).constrained(extensionInPath: true, maxSampleRate: 48000),
        );

        expect(source.uri.path, '/Audio/song-1/stream.flac');
        expect(source.uri.queryParameters['static'], 'false');
        expect(source.uri.queryParameters['AudioCodec'], 'flac');
        expect(source.uri.queryParameters['AudioSampleRate'], '48000');
        expect(source.requiresTranscode, isTrue);
      },
    );

    test('- transcodes an unsupported container to HLS', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'wma', codec: 'wmav2'),
        playSessionId: 'session-1',
        target: StreamTargetProfile.localPlayer(isAndroid: false),
      );

      expect(source.isHls, isTrue);
      expect(source.outputContainer, 'm4a');
      expect(source.mimeType, 'application/vnd.apple.mpegurl');
      expect(source.uri.path, '/Audio/song-1/main.m3u8');
      expect(source.uri.queryParameters['AudioCodec'], 'aac');
      expect(source.uri.queryParameters['SegmentContainer'], 'ts');
      expect(
        source.uri.queryParameters.containsKey('TranscodingProtocol'),
        isFalse,
      );
    });

    test(
      '- falls back to a progressive stream when HLS is not preferred, '
      'even for a source that would otherwise transcode to HLS',
      () async {
        final source = await client.resolveStreamSource(
          songWith(container: 'wma', codec: 'wmav2'),
          playSessionId: 'session-1',
          target: StreamTargetProfile.download(isAndroid: false),
        );

        expect(source.isHls, isFalse);
        expect(source.uri.path, '/Audio/song-1/universal');
        expect(source.uri.queryParameters['TranscodingContainer'], 'aac');
        expect(source.outputContainer, 'aac');
        expect(source.mimeType, 'audio/aac');
        expect(source.delivered?.container, 'aac');
      },
    );

    test('- streams Opus over HLS in fMP4 segments', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'flac', codec: 'flac', bitRate: 1000000),
        playSessionId: 'session-1',
        target: StreamTargetProfile.localPlayer(isAndroid: true).withPreference(
          const StreamPreference(
            maxBitRate: 128,
            codec: TranscodeTarget.opus,
          ),
        ),
      );

      expect(source.isHls, isTrue);
      expect(source.uri.path, '/Audio/song-1/main.m3u8');
      expect(source.uri.queryParameters['AudioCodec'], 'opus');
      expect(source.uri.queryParameters['SegmentContainer'], 'mp4');
      expect(source.uri.queryParameters['AudioBitRate'], '128000');
    });

    test('- downloads Opus as progressive Ogg', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'flac', codec: 'flac', bitRate: 1000000),
        playSessionId: 'session-1',
        target: StreamTargetProfile.download(isAndroid: true).withPreference(
          const StreamPreference(
            maxBitRate: 128,
            codec: TranscodeTarget.opus,
          ),
        ),
      );

      expect(source.isHls, isFalse);
      expect(source.uri.path, '/Audio/song-1/universal');
      expect(source.uri.queryParameters['AudioCodec'], 'opus');
      expect(source.uri.queryParameters['TranscodingContainer'], 'ogg');
      expect(source.outputContainer, 'ogg');
      expect(source.mimeType, 'audio/ogg');
    });

    test('- downloads Dolby Digital in m4a on Android as ADTS', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'm4a', codec: 'eac3', bitRate: 768000),
        playSessionId: 'session-1',
        target: StreamTargetProfile.download(isAndroid: true),
      );

      expect(source.isHls, isFalse);
      expect(source.requiresTranscode, isTrue);
      expect(source.uri.queryParameters['AudioCodec'], 'aac');
      expect(source.uri.queryParameters['TranscodingContainer'], 'aac');
      expect(source.outputContainer, 'aac');
    });

    test('- direct-plays Dolby Digital in m4a off Android', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'm4a', codec: 'eac3', bitRate: 768000),
        playSessionId: 'session-1',
        target: StreamTargetProfile.download(isAndroid: false),
      );

      expect(source.requiresTranscode, isFalse);
      expect(source.outputContainer, 'm4a');
      expect(source.uri.queryParameters['Container'], contains('m4a|eac3'));
    });
    test(
      '- routes ALAC on Android through a lossless HLS transcode',
      () async {
        final source = await client.resolveStreamSource(
          songWith(container: 'm4a', codec: 'alac'),
          playSessionId: 'session-1',
          target: StreamTargetProfile.localPlayer(isAndroid: true),
        );

        expect(source.isHls, isTrue);
        expect(source.outputContainer, 'flac');
        expect(source.uri.path, '/Audio/song-1/main.m3u8');
        expect(source.uri.queryParameters['AudioCodec'], 'flac');
        expect(source.uri.queryParameters['SegmentContainer'], 'mp4');
      },
    );

    test('- downloads ALAC on Android as progressive FLAC', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'm4a', codec: 'alac'),
        playSessionId: 'session-1',
        target: StreamTargetProfile.download(isAndroid: true),
      );

      expect(source.isHls, isFalse);
      expect(source.outputContainer, 'flac');
      expect(source.mimeType, 'audio/flac');
      expect(source.uri.path, '/Audio/song-1/universal');
      expect(source.uri.queryParameters['AudioCodec'], 'flac');
      expect(source.uri.queryParameters['TranscodingContainer'], 'flac');
      expect(
        source.uri.queryParameters['Container'],
        'mp3,aac,m4a|aac,m4b|aac,flac,wav,'
        'ogg|vorbis,ogg|opus,oga|vorbis,oga|opus,opus',
      );
    });

    test('- direct-plays the same ALAC file off Android', () async {
      final source = await client.resolveStreamSource(
        songWith(container: 'm4a', codec: 'alac'),
        playSessionId: 'session-1',
        target: StreamTargetProfile.localPlayer(isAndroid: false),
      );

      expect(source.isHls, isFalse);
      expect(source.outputContainer, 'm4a');
      expect(source.uri.queryParameters['Container'], contains('m4a|alac'));
    });

    test(
      '- asks for a progressive mp3 transcode for an mp3-only renderer',
      () async {
        final source = await client.resolveStreamSource(
          songWith(container: 'flac', codec: 'flac'),
          playSessionId: 'session-1',
          target: StreamTargetProfile.renderer(
            sinkMimeTypes: const {'audio/mpeg'},
          ),
        );

        expect(source.isHls, isFalse);
        expect(source.outputContainer, 'mp3');
        expect(source.mimeType, 'audio/mpeg');
        expect(source.uri.path, '/Audio/song-1/universal');
        expect(source.uri.queryParameters['AudioCodec'], 'mp3');
        expect(source.uri.queryParameters['TranscodingContainer'], 'mp3');
        expect(source.uri.queryParameters['Container'], 'mp3');
        expect(source.uri.queryParameters['ApiKey'], 'token-1');
      },
    );
  });

  group('imageUri', () {
    test('- builds a primary image URL from the item own tag', () {
      final uri = client.imageUri(albumWith(id: 'album-1', primary: 'tag-1'));

      expect(uri!.path, '/Items/album-1/Images/Primary');
      expect(uri.queryParameters['tag'], 'tag-1');
      expect(uri.queryParameters['fillHeight'], '420');
      expect(uri.queryParameters['fillWidth'], '420');
    });

    test('- falls back to the album image for a song without its own', () {
      final uri = client.imageUri(
        imageSong(albumId: 'album-1', albumPrimary: 'tag-1'),
      );

      expect(uri!.path, '/Items/album-1/Images/Primary');
      expect(uri.queryParameters['tag'], 'tag-1');
    });

    test('- prefers the album image when the album kind is asked for', () {
      final uri = client.imageUri(
        imageSong(primary: 'own', albumId: 'album-1', albumPrimary: 'tag-1'),
        kind: ImageKind.album,
      );

      expect(uri!.path, '/Items/album-1/Images/Primary');
      expect(uri.queryParameters['tag'], 'tag-1');
    });

    test('- returns null when the item has no image reference', () {
      expect(client.imageUri(imageSong()), isNull);
    });

    test('- builds a backdrop image URL at a custom size', () {
      final uri = client.imageUri(
        albumWith(id: 'album-1', backdrops: const ['tag-1']),
        kind: ImageKind.backdrop,
        size: 800,
      );

      expect(uri!.path, '/Items/album-1/Images/Backdrop');
      expect(uri.queryParameters['fillHeight'], '800');
    });
  });

  group('resizedImageUri', () {
    test('- rewrites the fill params and leaves the rest alone', () {
      final uri = client.resizedImageUri(
        Uri.parse(
          'http://jelly.local/Items/a/Images/Primary'
          '?fillWidth=420&fillHeight=420&quality=96&tag=t1',
        ),
        1024,
      );

      expect(uri.queryParameters['fillWidth'], '1024');
      expect(uri.queryParameters['fillHeight'], '1024');
      expect(uri.queryParameters['quality'], '96');
      expect(uri.queryParameters['tag'], 't1');
    });

    test('- leaves a url without size params untouched', () {
      final original = Uri.parse('http://jelly.local/Items/a/Images/Primary');

      expect(client.resizedImageUri(original, 1024), original);
    });
  });

  group('artist scope', () {
    late MockHttpClientAdapter mockAdapter;
    late JellyfinClient scopedClient;

    setUp(() {
      mockAdapter = MockHttpClientAdapter();
      scopedClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = mockAdapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
      when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer(
        (_) async => ResponseBody.fromString(
          jsonEncode({'Items': <Object>[], 'TotalRecordCount': 0}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
    });

    String requestedPath() {
      final captured = verify(
        () => mockAdapter.fetch(captureAny(), any(), any()),
      ).captured.single;
      return (captured as RequestOptions).uri.path;
    }

    test('- browses album artists through the AlbumArtists endpoint', () async {
      await scopedClient.getArtists(
        const LibraryQuery(artistScope: ArtistScope.albumArtists),
      );

      expect(requestedPath(), '/Artists/AlbumArtists');
    });

    test('- browses every artist through the Artists endpoint', () async {
      await scopedClient.getArtists(
        const LibraryQuery(artistScope: ArtistScope.allArtists),
      );

      expect(requestedPath(), '/Artists');
    });

    test('- scopes artists to the selected library', () async {
      await scopedClient.getArtists(
        const LibraryQuery(
          libraryId: 'lib-1',
          artistScope: ArtistScope.albumArtists,
        ),
      );

      final captured = verify(
        () => mockAdapter.fetch(captureAny(), any(), any()),
      ).captured.single;
      final uri = (captured as RequestOptions).uri;
      expect(uri.path, '/Artists/AlbumArtists');
      expect(uri.queryParameters['ParentId'], 'lib-1');
    });

    test(
      '- searches album artists through the AlbumArtists endpoint',
      () async {
        await scopedClient.searchArtists(
          const SearchQuery(
            term: 'portishead',
            artistScope: ArtistScope.albumArtists,
          ),
        );

        expect(requestedPath(), '/Artists/AlbumArtists');
      },
    );

    test('- searches every artist through the Artists endpoint', () async {
      await scopedClient.searchArtists(
        const SearchQuery(
          term: 'portishead',
          artistScope: ArtistScope.allArtists,
        ),
      );

      expect(requestedPath(), '/Artists');
    });

    test('- scopes the artist search to the selected library', () async {
      await scopedClient.searchArtists(
        const SearchQuery(
          term: 'portishead',
          libraryId: 'lib-1',
          artistScope: ArtistScope.allArtists,
        ),
      );

      final captured = verify(
        () => mockAdapter.fetch(captureAny(), any(), any()),
      ).captured.single;
      final uri = (captured as RequestOptions).uri;
      expect(uri.path, '/Artists');
      expect(uri.queryParameters['ParentId'], 'lib-1');
    });

    test('- advertises both scopes', () {
      expect(scopedClient.capabilities.artistScopes, {
        ArtistScope.albumArtists,
        ArtistScope.allArtists,
      });
    });
  });

  group('getInstantMix', () {
    late MockHttpClientAdapter mockAdapter;
    late JellyfinClient mixClient;

    setUp(() {
      mockAdapter = MockHttpClientAdapter();
      mixClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = mockAdapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
      when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer(
        (_) async => ResponseBody.fromString(
          jsonEncode({
            'Items': [
              {'Id': 'song-1', 'Name': 'Roads', 'Type': 'Audio'},
              {'Id': 'song-2', 'Name': 'Glory Box', 'Type': 'Audio'},
            ],
            'TotalRecordCount': 2,
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
    });

    Uri requestedUri() {
      final captured = verify(
        () => mockAdapter.fetch(captureAny(), any(), any()),
      ).captured.single;
      return (captured as RequestOptions).uri;
    }

    test('- seeds the mix from any item id', () async {
      final songs = await mixClient.getInstantMix('album-1', limit: 25);

      final uri = requestedUri();
      expect(uri.path, '/Items/album-1/InstantMix');
      expect(uri.queryParameters['userId'], 'user-1');
      expect(uri.queryParameters['Limit'], '25');
      expect(uri.queryParametersAll['Fields'], [
        'MediaSources',
        'ProviderIds',
      ]);
      expect(uri.queryParameters['EnableUserData'], 'true');
      expect(uri.queryParameters['EnableImages'], 'true');
      expect(uri.queryParametersAll['EnableImageTypes'], ['Primary']);
      expect(songs.map((song) => song.id), ['song-1', 'song-2']);
      expect(songs.first.kind, ItemKind.song);
    });
  });

  group('playlist songs', () {
    late MockHttpClientAdapter mockAdapter;
    late JellyfinClient playlistClient;
    final requests = <RequestOptions>[];

    ResponseBody json(Object body, [int status = 200]) =>
        ResponseBody.fromString(
          jsonEncode(body),
          status,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );

    setUp(() {
      requests.clear();
      mockAdapter = MockHttpClientAdapter();
      playlistClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = mockAdapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
    });

    void answer(ResponseBody Function(RequestOptions options) respond) {
      when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer((
        invocation,
      ) async {
        final options = invocation.positionalArguments.first as RequestOptions;
        requests.add(options);
        return respond(options);
      });
    }

    List<String> ids(int count) => [for (var i = 1; i <= count; i++) 'song-$i'];

    ResponseBody itemsFor(
      RequestOptions options, {
      Set<String> missing = const {},
    }) {
      final requested = options.uri.queryParameters['Ids']!.split(',');
      return json({
        'Items': [
          for (final id in requested.reversed)
            if (!missing.contains(id)) {'Id': id, 'Name': id, 'Type': 'Audio'},
        ],
        'TotalRecordCount': requested.length,
      });
    }

    test('- streams the playlist in order, hydrating ids in batches', () async {
      answer(
        (options) => options.uri.path == '/Playlists/list-1'
            ? json({
                'OpenAccess': false,
                'Shares': <Object>[],
                'ItemIds': ids(650),
              })
            : itemsFor(options),
      );

      final batches = await playlistClient
          .streamPlaylistSongs('list-1')
          .toList();

      expect(batches.map((batch) => batch.songs.length), [200, 200, 200, 50]);
      expect(batches.map((batch) => batch.expectedTotal), [650, 650, 650, 650]);
      final songs = [for (final batch in batches) ...batch.songs];
      expect(songs.map((song) => song.id), ids(650));
      final hydrations = requests.skip(1).toList();
      expect(hydrations, hasLength(7));
      expect(hydrations.first.uri.path, '/Users/user-1/Items');
      expect(
        hydrations.first.uri.queryParameters['Ids'],
        ids(100).join(','),
      );
      expect(hydrations.first.uri.queryParametersAll['Fields'], [
        'MediaSources',
        'ArtistItems',
        'ProviderIds',
        'Genres',
        'DateCreated',
      ]);
    });

    test(
      '- getPlaylistSongs returns the whole list and skips dropped ids',
      () async {
        answer(
          (options) => options.uri.path == '/Playlists/list-1'
              ? json({'ItemIds': ids(3)})
              : itemsFor(options, missing: {'song-2'}),
        );

        final page = await playlistClient.getPlaylistSongs('list-1');

        expect(page.items.map((song) => song.id), ['song-1', 'song-3']);
        expect(page.totalRecordCount, 2);
      },
    );

    test('- falls back to the items endpoint on servers without ids', () async {
      answer(
        (options) => options.uri.path == '/Playlists/list-1'
            ? json({'error': 'not found'}, 404)
            : json({
                'Items': [
                  {'Id': 'song-9', 'Name': 'Roads', 'Type': 'Audio'},
                ],
                'TotalRecordCount': 1,
              }),
      );

      final batches = await playlistClient
          .streamPlaylistSongs('list-1')
          .toList();

      expect(batches, hasLength(1));
      expect(batches.single.songs.map((song) => song.id), ['song-9']);
      expect(batches.single.expectedTotal, 1);
      expect(requests.last.uri.path, '/Playlists/list-1/Items');
    });

    test('- surfaces other failures of the ids request', () async {
      answer((_) => json({'error': 'boom'}, 500));

      await expectLater(
        playlistClient.getPlaylistSongs('list-1'),
        throwsA(isA<DioException>()),
      );
    });

    test('- creating a playlist returns the id the server assigned', () async {
      answer((_) => json({'Id': 'list-9'}));

      final id = await playlistClient.createPlaylist(
        const PlaylistData(name: 'Mix', userId: 'user-1', isPublic: false),
      );

      expect(id, 'list-9');
    });

    test('- replaces the whole contents in one request', () async {
      answer((_) => ResponseBody.fromString('', 204));

      await playlistClient.replacePlaylistItems(
        playlistId: 'list-1',
        itemIds: ids(450),
      );

      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/Playlists/list-1');
      expect((request.data as Map<String, dynamic>)['Ids'], ids(450));
    });
  });

  group('searchBySound', () {
    late MockHttpClientAdapter mockAdapter;
    late JellyfinClient soundClient;
    final requests = <RequestOptions>[];

    ResponseBody json(Object body, [int status = 200]) =>
        ResponseBody.fromString(
          jsonEncode(body),
          status,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );

    setUp(() {
      requests.clear();
      mockAdapter = MockHttpClientAdapter();
      soundClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = mockAdapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
    });

    void answer(ResponseBody Function(RequestOptions options) respond) {
      when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer((
        invocation,
      ) async {
        final options = invocation.positionalArguments.first as RequestOptions;
        requests.add(options);
        return respond(options);
      });
    }

    test('- posts the query and hydrates ids in similarity order', () async {
      answer(
        (options) => options.path.endsWith('/AudioMuseAI/clap/search')
            ? json({
                'query': 'calm piano',
                'count': 2,
                'results': [
                  {
                    'item_id': 'song-2',
                    'title': 'Glory Box',
                    'similarity': 0.9,
                  },
                  {'item_id': 'song-1', 'title': 'Roads', 'similarity': 0.7},
                ],
              })
            : json({
                'Items': [
                  {'Id': 'song-1', 'Name': 'Roads', 'Type': 'Audio'},
                  {'Id': 'song-2', 'Name': 'Glory Box', 'Type': 'Audio'},
                ],
                'TotalRecordCount': 2,
              }),
      );

      final songs = await soundClient.searchBySound('calm piano', limit: 30);

      final search = requests.first;
      expect(search.method, 'POST');
      expect(
        search.uri.toString(),
        'http://jelly.local:8096/AudioMuseAI/clap/search',
      );
      expect(search.data, {'query': 'calm piano', 'limit': 30});
      final hydrate = requests.last;
      expect(hydrate.uri.path, '/Users/user-1/Items');
      expect(hydrate.uri.queryParameters['Ids'], 'song-2,song-1');
      expect(songs.map((song) => song.id), ['song-2', 'song-1']);
    });

    test('- treats a disabled or unready index as no matches', () async {
      for (final status in [400, 503]) {
        answer((_) => json({'error': 'not ready'}, status));

        expect(await soundClient.searchBySound('calm piano'), isEmpty);
      }
      expect(requests, hasLength(2));
    });

    test('- surfaces any other failure', () async {
      answer((_) => json({'error': 'boom'}, 500));

      await expectLater(
        soundClient.searchBySound('calm piano'),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('resolveCapabilities', () {
    late MockHttpClientAdapter mockAdapter;
    late JellyfinClient probeClient;

    setUp(() {
      mockAdapter = MockHttpClientAdapter();
      probeClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = mockAdapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
    });

    void respondWith(int statusCode) {
      when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer(
        (_) async => ResponseBody.fromString(
          jsonEncode({'version': '0.1.52'}),
          statusCode,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
    }

    test('- enables sound search when the AudioMuse plugin answers', () async {
      respondWith(200);

      final capabilities = await probeClient.resolveCapabilities();

      final probe =
          verify(
                () => mockAdapter.fetch(captureAny(), any(), any()),
              ).captured.single
              as RequestOptions;
      expect(probe.uri.path, '/AudioMuseAI/info');
      expect(capabilities.soundSearch, isTrue);
      expect(capabilities.artistScopes, probeClient.capabilities.artistScopes);
    });

    test('- keeps the defaults when the plugin is absent', () async {
      respondWith(404);

      expect((await probeClient.resolveCapabilities()).soundSearch, isFalse);
    });

    test('- probes once', () async {
      respondWith(200);

      await probeClient.resolveCapabilities();
      await probeClient.resolveCapabilities();

      verify(() => mockAdapter.fetch(any(), any(), any())).called(1);
    });
  });

  group('letterOffset', () {
    late MockHttpClientAdapter mockAdapter;
    late JellyfinClient countingClient;
    final requests = <Uri>[];

    setUp(() {
      requests.clear();
      mockAdapter = MockHttpClientAdapter();
      countingClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = mockAdapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
      when(() => mockAdapter.fetch(any(), any(), any())).thenAnswer((
        invocation,
      ) async {
        final uri =
            (invocation.positionalArguments.first as RequestOptions).uri;
        requests.add(uri);
        final filtered = uri.queryParameters.containsKey('NameLessThan');
        return ResponseBody.fromString(
          jsonEncode({
            'Items': <Object>[],
            'TotalRecordCount': filtered ? 420 : 1200,
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });
    });

    test('- ascending counts the names below the letter once', () async {
      final offset = await countingClient.letterOffset(
        ItemKind.album,
        const LibraryQuery(libraryId: 'lib-1'),
        'M',
      );

      expect(offset, const LetterOffset(420));
      final uri = requests.single;
      expect(uri.path, '/Users/user-1/Items');
      expect(uri.queryParameters['IncludeItemTypes'], 'MusicAlbum');
      expect(uri.queryParameters['ParentId'], 'lib-1');
      expect(uri.queryParameters['SortBy'], 'SortName');
      expect(uri.queryParameters['NameLessThan'], 'm');
      expect(uri.queryParameters['Limit'], '1');
    });

    test('- # needs no request', () async {
      expect(
        await countingClient.letterOffset(
          ItemKind.album,
          const LibraryQuery(),
          '#',
        ),
        const LetterOffset(0),
      );
      expect(requests, isEmpty);
    });

    test('- descending subtracts the next letter from the total', () async {
      final offset = await countingClient.letterOffset(
        ItemKind.artist,
        const LibraryQuery(direction: SortDirection.descending),
        'M',
      );

      expect(offset, const LetterOffset(780, total: 1200));
      expect(requests.map((uri) => uri.path), ['/Artists', '/Artists']);
      expect(
        requests.map((uri) => uri.queryParameters['NameLessThan']),
        [isNull, 'n'],
      );
    });

    test('- songs count by the same SortName they are listed by', () async {
      await countingClient.getAllSongs(const LibraryQuery());
      await countingClient.letterOffset(
        ItemKind.song,
        const LibraryQuery(),
        'B',
      );

      expect(
        requests.map((uri) => uri.queryParameters['SortBy']),
        ['SortName', 'SortName'],
      );
      expect(requests.last.queryParameters['IncludeItemTypes'], 'Audio');
    });

    test('- is unavailable for other sort orders', () async {
      expect(
        await countingClient.letterOffset(
          ItemKind.album,
          const LibraryQuery(sort: ItemSort.dateCreated),
          'M',
        ),
        isNull,
      );
      expect(requests, isEmpty);
    });
  });

  group('remoteAccess', () {
    late MockHttpClientAdapter adapter;
    late JellyfinClient remoteClient;

    setUp(() {
      adapter = MockHttpClientAdapter();
      remoteClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = adapter,
        baseUrl: 'http://jelly.local:8096/jf',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
    });

    void respond(int status, Object body) {
      when(() => adapter.fetch(any(), any(), any())).thenAnswer(
        (_) async => ResponseBody.fromString(
          jsonEncode(body),
          status,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
    }

    test('- reads the address the plugin publishes', () async {
      respond(200, {
        'Url': 'https://abc.tunnel.jellybox.app',
        'Fingerprint': 'AB12',
        'Connected': true,
        'PluginVersion': '0.12.0.0',
      });

      expect(
        await remoteClient.remoteAccess(),
        const RemoteAccessResult(
          access: RemoteAccess(
            url: 'https://abc.tunnel.jellybox.app',
            fingerprint: 'ab12',
          ),
        ),
      );
      final request =
          verify(
                () => adapter.fetch(captureAny(), any(), any()),
              ).captured.single
              as RequestOptions;
      expect(request.uri.path, '/jf/JellyboxRemote/Info');
    });

    test(
      '- does not mistake a network failure for having no address',
      () async {
        when(() => adapter.fetch(any(), any(), any())).thenThrow(
          DioException.connectionError(
            requestOptions: RequestOptions(path: '/'),
            reason: 'unreachable',
          ),
        );

        await expectLater(
          remoteClient.remoteAccess(),
          throwsA(isA<DioException>()),
        );
      },
    );

    test('- has no address without a fingerprint to pin', () async {
      respond(200, {'Url': 'https://abc.tunnel.jellybox.app'});

      expect((await remoteClient.remoteAccess())?.access, isNull);
    });

    test('- carries the reason when this user gets no seat', () async {
      respond(200, {
        'Url': null,
        'Fingerprint': 'ab12',
        'Reason': 'plan_full',
        'PluginVersion': '0.12.0.0',
      });

      expect(
        await remoteClient.remoteAccess(),
        const RemoteAccessResult(denied: 'plan_full'),
      );
    });

    test('- passes on what the relay told the plugin', () async {
      respond(200, {
        'Url': null,
        'PluginVersion': '0.12.0.0',
        'Notice': {
          'Code': 'update_available',
          'Level': 'warning',
          'Message': 'Update the plugin.',
        },
      });

      expect(
        (await remoteClient.remoteAccess())?.notice,
        const PluginNotice(
          code: 'update_available',
          message: 'Update the plugin.',
        ),
      );
    });

    test('- takes a plugin that reports no version for outdated', () async {
      respond(200, {'Url': null, 'Fingerprint': 'ab12'});

      expect(
        (await remoteClient.remoteAccess())?.notice,
        PluginNotice.outdated,
      );
    });

    test('- is null on a server without the plugin', () async {
      respond(404, {'error': 'not found'});

      expect(await remoteClient.remoteAccess(), isNull);
    });
  });

  group('setRating', () {
    late MockHttpClientAdapter mockAdapter;
    late JellyfinClient ratingClient;

    setUp(() {
      mockAdapter = MockHttpClientAdapter();
      ratingClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = mockAdapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
      when(
        () => mockAdapter.fetch(any(), any(), any()),
      ).thenAnswer((_) async => ResponseBody.fromString('', 204));
    });

    RequestOptions request() =>
        verify(
              () => mockAdapter.fetch(captureAny(), any(), any()),
            ).captured.single
            as RequestOptions;

    test('- saves stars as the 0-10 user rating', () async {
      await ratingClient.setRating('song-1', 4);

      final options = request();
      expect(options.method, 'POST');
      expect(options.uri.path, '/UserItems/song-1/UserData');
      expect(options.uri.queryParameters['userId'], 'user-1');
      expect(options.data, {'Rating': 8.0});
    });

    test('- deletes the rating when cleared', () async {
      await ratingClient.setRating('song-1', 0);

      final options = request();
      expect(options.method, 'DELETE');
      expect(options.uri.path, '/UserItems/song-1/Rating');
      expect(options.uri.queryParameters['userId'], 'user-1');
    });
  });

  test('- advertises ratings', () {
    expect(client.capabilities.ratings, isTrue);
  });

  test('- does not offer a recently played album sort', () {
    expect(client.capabilities.albumPlayedSort, isFalse);
  });

  group('getItemsByIds', () {
    late MockHttpClientAdapter adapter;
    late JellyfinClient idsClient;

    setUp(() {
      adapter = MockHttpClientAdapter();
      idsClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = adapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) {
        final options = invocation.positionalArguments.first as RequestOptions;
        final ids = options.uri.queryParameters['Ids']!.split(',');
        return Future.value(
          ResponseBody.fromString(
            jsonEncode({
              'Items': [
                for (final id in ids.reversed)
                  if (id != 'missing') {'Id': id, 'Name': id, 'Type': 'Audio'},
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          ),
        );
      });
    });

    List<Uri> requested() => [
      for (final options in verify(
        () => adapter.fetch(captureAny(), any(), any()),
      ).captured)
        (options as RequestOptions).uri,
    ];

    test('splits a long id list over several requests', () async {
      final ids = [for (var i = 0; i < 250; i++) 'song-$i'];

      final items = await idsClient.getItemsByIds(ids);

      final uris = requested();
      expect(uris, hasLength(3));
      expect(uris.map((uri) => uri.queryParameters['Ids']!.split(',').length), [
        100,
        100,
        50,
      ]);
      expect(items.map((item) => item.id), ids);
    });

    test('keeps the requested order and drops unknown ids', () async {
      final items = await idsClient.getItemsByIds(['b', 'missing', 'a']);

      expect(items.map((item) => item.id), ['b', 'a']);
    });
  });

  group('playlist songs', () {
    test(
      '- gives every song a playlist entry id the server can remove',
      () async {
        final adapter = MockHttpClientAdapter();
        final playlistClient = JellyfinClient(
          dio: Dio()..httpClientAdapter = adapter,
          baseUrl: 'http://jelly.local:8096',
          userId: 'user-1',
          token: 'token-1',
          deviceId: 'device-1',
        );
        ResponseBody json(Object body) => ResponseBody.fromString(
          jsonEncode(body),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
        when(() => adapter.fetch(any(), any(), any())).thenAnswer((
          invocation,
        ) async {
          final options =
              invocation.positionalArguments.first as RequestOptions;
          if (options.uri.path == '/Playlists/pl-1') {
            return json({
              'ItemIds': ['song-a', 'song-b'],
            });
          }
          return json({
            'Items': [
              {'Id': 'song-b', 'Name': 'B', 'Type': 'Audio'},
              {'Id': 'song-a', 'Name': 'A', 'Type': 'Audio'},
            ],
            'TotalRecordCount': 2,
          });
        });

        final page = await playlistClient.getPlaylistSongs('pl-1');

        expect(page.items.map((song) => song.playlistItemId), [
          'song-a',
          'song-b',
        ]);
      },
    );
  });

  group('artists by rating', () {
    late MockHttpClientAdapter adapter;
    late JellyfinClient ratingClient;
    final requests = <RequestOptions>[];
    final ratings = <String, int>{
      'Artist 002': 6,
      'artist 001': 10,
      'Artist 502': 10,
    };
    final names = [
      for (var i = 0; i < 503; i++) 'Artist ${i.toString().padLeft(3, '0')}',
    ]..[1] = 'artist 001';

    setUp(() {
      requests.clear();
      adapter = MockHttpClientAdapter();
      ratingClient = JellyfinClient(
        dio: Dio()..httpClientAdapter = adapter,
        baseUrl: 'http://jelly.local:8096',
        userId: 'user-1',
        token: 'token-1',
        deviceId: 'device-1',
      );
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((
        invocation,
      ) async {
        final options = invocation.positionalArguments.first as RequestOptions;
        requests.add(options);
        final query = options.uri.queryParameters;
        final start = int.tryParse(query['StartIndex'] ?? '') ?? 0;
        final limit = int.tryParse(query['Limit'] ?? '') ?? 100;
        return ResponseBody.fromString(
          jsonEncode({
            'Items': [
              for (final name in names.skip(start).take(limit))
                {
                  'Id': name,
                  'Name': name,
                  'Type': 'MusicArtist',
                  'UserData': {'Rating': ratings[name] ?? 0},
                },
            ],
            'TotalRecordCount': names.length,
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });
    });

    List<RequestOptions> artistRequests() => [
      for (final request in requests)
        if (request.uri.path.startsWith('/Artists')) request,
    ];

    test('- loads every artist once and pages them highest first', () async {
      const query = LibraryQuery(
        sort: ItemSort.rating,
        direction: SortDirection.descending,
        limit: 4,
      );

      final first = await ratingClient.getArtists(query);
      final second = await ratingClient.getArtists(
        query.copyWith(startIndex: 4),
      );

      expect(first.items.map((a) => a.name), [
        'artist 001',
        'Artist 502',
        'Artist 002',
        'Artist 000',
      ]);
      expect(first.totalRecordCount, 503);
      expect(second.items.map((a) => a.name), [
        'Artist 003',
        'Artist 004',
        'Artist 005',
        'Artist 006',
      ]);
      final loads = artistRequests();
      expect(loads, hasLength(2));
      expect(loads.map((r) => r.uri.queryParameters['StartIndex']), [
        '0',
        '500',
      ]);
      expect(loads.first.uri.queryParameters['SortBy'], 'SortName');
      expect(
        loads.first.uri.queryParametersAll['Fields'],
        isNot(
          contains('Overview'),
        ),
      );
    });

    test('- a new rating reloads the list on the next page', () async {
      const query = LibraryQuery(
        sort: ItemSort.rating,
        direction: SortDirection.descending,
        limit: 4,
      );
      await ratingClient.getArtists(query);

      await ratingClient.setRating('Artist 100', 5);
      await ratingClient.getArtists(query.copyWith(startIndex: 4));

      expect(artistRequests(), hasLength(4));
    });
  });
}

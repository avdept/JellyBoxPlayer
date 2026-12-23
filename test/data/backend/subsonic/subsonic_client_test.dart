import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/audio_container_mime.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/data/backend/letter_index.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/media_server_exception.dart';
import 'package:jplayer/src/data/backend/playback_report.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/backend/subsonic/mappers/subsonic_item_mapper.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/dto/subsonic/subsonic_dto.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:mocktail/mocktail.dart';

import 'subsonic_test_support.dart';

void main() {
  late SubsonicFakeServer server;
  late SubsonicClient client;
  var now = DateTime.utc(2026, 9, 18, 12);

  setUpAll(registerSubsonicFallbacks);

  setUp(() {
    server = SubsonicFakeServer();
    now = DateTime.utc(2026, 9, 18, 12);
    client = SubsonicClient(
      dio: server.dio,
      baseUrl: 'http://music.local:4533',
      userId: 'joe',
      token: 'tok:salt',
      deviceId: 'device-1',
      now: () => now,
    );
  });

  void extensions(List<String> names) =>
      server.ok('getOpenSubsonicExtensions', {
        'openSubsonicExtensions': [
          for (final name in names)
            {
              'name': name,
              'versions': [1],
            },
        ],
      });

  LibraryItem song({String suffix = 'mp3', int bitDepth = 0}) =>
      SubsonicChildDTO.fromJson(
        childJson('song-1', suffix: suffix, bitDepth: bitDepth),
      ).toLibraryItem();

  group('resolveStreamSource', () {
    StreamTargetProfile capped(int kbps) => StreamTargetProfile.localPlayer(
      isAndroid: false,
    ).withPreference(StreamPreference(maxBitRate: kbps));

    test('- asks for a content length estimate only for the player', () async {
      final played = await client.resolveStreamSource(
        song(),
        playSessionId: 'session-1',
        target: capped(128),
      );
      final fetched = await client.resolveStreamSource(
        song(),
        playSessionId: 'session-1',
        target: StreamTargetProfile.download(
          isAndroid: false,
        ).withPreference(const StreamPreference(maxBitRate: 128)),
      );

      expect(played.uri.queryParameters['estimateContentLength'], 'true');
      expect(fetched.uri.queryParameters['estimateContentLength'], 'false');
    });

    test('- re-encodes to the cap when the source is over it', () async {
      final source = await client.resolveStreamSource(
        song(),
        playSessionId: 'session-1',
        target: capped(128),
      );

      expect(source.requiresTranscode, isTrue);
      expect(source.outputContainer, 'mp3');
      expect(source.uri.queryParameters['format'], 'mp3');
      expect(source.uri.queryParameters['maxBitRate'], '128');
      expect(source.delivered?.codec, 'mp3');
      expect(source.delivered?.container, 'mp3');
      expect(source.delivered?.bitRate, 128000);
    });

    test('- turns a lossless source lossy under a cap', () async {
      final source = await client.resolveStreamSource(
        song(suffix: 'flac', bitDepth: 16),
        playSessionId: 'session-1',
        target: capped(128),
      );

      expect(source.uri.queryParameters['format'], 'mp3');
      expect(source.uri.queryParameters['maxBitRate'], '128');
    });

    test('- serves the raw file when the source fits the cap', () async {
      final source = await client.resolveStreamSource(
        song(),
        playSessionId: 'session-1',
        target: capped(320),
      );

      expect(source.requiresTranscode, isFalse);
      expect(source.uri.queryParameters['format'], 'raw');
      expect(source.delivered?.bitRate, 320000);
    });

    test('- asks for Opus when the preference picks it', () async {
      final source = await client.resolveStreamSource(
        song(),
        playSessionId: 'session-1',
        target: StreamTargetProfile.localPlayer(isAndroid: true).withPreference(
          const StreamPreference(
            maxBitRate: 128,
            codec: TranscodeTarget.opus,
          ),
        ),
      );

      expect(source.uri.queryParameters['format'], 'opus');
      expect(source.uri.queryParameters['maxBitRate'], '128');
      expect(source.outputContainer, 'opus');
      expect(source.delivered?.sampleRate, 48000);
    });

    test('- falls back to mp3 when Opus is preferred on Apple', () async {
      final source = await client.resolveStreamSource(
        song(),
        playSessionId: 'session-1',
        target:
            StreamTargetProfile.localPlayer(
              isAndroid: false,
              isDarwin: true,
            ).withPreference(
              const StreamPreference(
                maxBitRate: 128,
                codec: TranscodeTarget.opus,
              ),
            ),
      );

      expect(source.uri.queryParameters['format'], 'mp3');
    });

    test(
      '- direct plays without a format and keeps the source container',
      () async {
        final source = await client.resolveStreamSource(
          song(suffix: 'flac', bitDepth: 16),
          playSessionId: 'session-1',
          target: StreamTargetProfile.localPlayer(isAndroid: false),
        );

        expect(source.isHls, isFalse);
        expect(source.requiresTranscode, isFalse);
        expect(source.outputContainer, 'flac');
        expect(source.mimeType, mimeTypeForContainer('flac'));
        expect(source.uri.path, '/rest/stream');
        expect(source.uri.queryParameters['id'], 'song-1');
        expect(source.uri.queryParameters['u'], 'joe');
        expect(source.uri.queryParameters['t'], 'tok');
        expect(source.uri.queryParameters['s'], 'salt');
        expect(source.uri.queryParameters['format'], 'raw');
        expect(source.uri.queryParameters.containsKey('maxBitRate'), isFalse);
      },
    );

    test('- asks for flac when a lossless source needs transcoding', () async {
      final source = await client.resolveStreamSource(
        song(suffix: 'm4a', bitDepth: 16),
        playSessionId: 'session-1',
        target: StreamTargetProfile.localPlayer(isAndroid: true),
      );

      expect(source.requiresTranscode, isTrue);
      expect(source.outputContainer, 'flac');
      expect(source.mimeType, mimeTypeForContainer('flac'));
      expect(source.uri.queryParameters['format'], 'flac');
      expect(source.uri.queryParameters.containsKey('maxBitRate'), isFalse);
    });

    test('- asks for mp3 when the target has no lossless option', () async {
      final source = await client.resolveStreamSource(
        song(suffix: 'flac', bitDepth: 16),
        playSessionId: 'session-1',
        target: StreamTargetProfile.renderer(sinkMimeTypes: {'audio/mpeg'}),
      );

      expect(source.requiresTranscode, isTrue);
      expect(source.outputContainer, 'mp3');
      expect(source.uri.queryParameters['format'], 'mp3');
      expect(source.uri.queryParameters['maxBitRate'], '320');
    });

    test('- lets ALAC direct play where the platform decodes it', () async {
      final source = await client.resolveStreamSource(
        song(suffix: 'm4a', bitDepth: 16),
        playSessionId: 'session-1',
        target: StreamTargetProfile.localPlayer(isAndroid: false),
      );

      expect(source.requiresTranscode, isFalse);
      expect(source.outputContainer, 'm4a');
    });
  });

  group('images', () {
    test('- resolve cover art ids with a size', () {
      final item = LibraryItem(
        id: 's',
        name: 's',
        kind: ItemKind.song,
        images: const ImageRefs(primary: 'mf-s', albumPrimary: 'al-a'),
      );

      final primary = client.imageUri(item, size: 64)!;
      expect(primary.path, '/rest/getCoverArt');
      expect(primary.queryParameters['id'], 'mf-s');
      expect(primary.queryParameters['size'], '64');
      expect(primary.queryParameters['u'], 'joe');

      final album = client.imageUri(item, kind: ImageKind.album)!;
      expect(album.queryParameters['id'], 'al-a');
      expect(album.queryParameters['size'], '420');

      expect(client.imageUri(item, kind: ImageKind.backdrop), isNull);
      expect(
        client.imageUri(
          const LibraryItem(id: 'x', name: 'x', kind: ItemKind.album),
        ),
        isNull,
      );
    });

    test('- rewrite the size on an existing URL', () {
      final item = LibraryItem(
        id: 's',
        name: 's',
        kind: ItemKind.album,
        images: const ImageRefs(primary: 'al-a'),
      );
      final resized = client.resizedImageUri(client.imageUri(item)!, 128);
      expect(resized.queryParameters['size'], '128');
      expect(resized.queryParameters['id'], 'al-a');
    });
  });

  group('validateSession', () {
    test('- is valid on a successful ping', () async {
      server.ok('ping', {});
      expect(await client.validateSession(), SessionStatus.valid);
    });

    test('- is invalid on a wrong-password envelope', () async {
      server.on(
        'ping',
        (_) => subsonicFailed(40, 'Wrong username or password'),
      );
      expect(await client.validateSession(), SessionStatus.invalid);
    });

    test('- is invalid when the stored token cannot be decoded', () async {
      server.ok('ping', {});
      final broken = SubsonicClient(
        dio: server.dio,
        baseUrl: 'http://music.local:4533',
        userId: 'joe',
        token: 'legacy-mediabrowser-token',
        deviceId: 'device-1',
      );

      expect(await broken.validateSession(), SessionStatus.invalid);
      expect(server.requests, isEmpty);
    });

    test('- is unreachable on a transport error', () async {
      when(() => server.adapter.fetch(any(), any(), any())).thenThrow(
        DioException.connectionError(
          requestOptions: RequestOptions(path: '/'),
          reason: 'refused',
        ),
      );
      expect(await client.validateSession(), SessionStatus.unreachable);
    });
  });

  group('albums', () {
    test('- browse through getAlbumList2 with an open-ended total', () async {
      server.ok('getAlbumList2', {
        'albumList2': {
          'album': [albumJson('a1', name: 'One'), albumJson('a2', name: 'Two')],
        },
      });

      final page = await client.getAlbums(
        const LibraryQuery(
          libraryId: '1',
          sort: ItemSort.dateCreated,
          startIndex: 100,
          limit: 2,
        ),
      );

      expect(page.items.map((a) => a.id), ['a1', 'a2']);
      expect(page.totalRecordCount, 102);
      final uri = server.calls('getAlbumList2').single;
      expect(uri.queryParameters['type'], 'newest');
      expect(uri.queryParameters['size'], '2');
      expect(uri.queryParameters['offset'], '100');
      expect(uri.queryParameters['musicFolderId'], '1');
    });

    test('- recently played browses the recent album list', () async {
      server.ok('getAlbumList2', {
        'albumList2': {
          'album': [albumJson('a2', name: 'Two'), albumJson('a1', name: 'One')],
        },
      });

      expect(client.capabilities.albumPlayedSort, isTrue);
      final page = await client.getAlbums(
        LibraryQuery(
          libraryId: '1',
          sort: ItemSort.datePlayed,
          direction: SortDirection.descending,
          startIndex: 40,
          limit: 2,
        ),
      );

      expect(page.items.map((a) => a.id), ['a2', 'a1']);
      final uri = server.calls('getAlbumList2').single;
      expect(uri.queryParameters['type'], 'recent');
      expect(uri.queryParameters['size'], '2');
      expect(uri.queryParameters['offset'], '40');
    });

    test('- a combined library id asks for every folder in it', () async {
      server.ok('getAlbumList2', {
        'albumList2': {
          'album': [albumJson('a1')],
        },
      });

      await client.getAlbums(
        LibraryQuery(
          libraryId: LibraryScope.combine(['3', '1']),
          sort: ItemSort.dateCreated,
        ),
      );

      final uri = server.calls('getAlbumList2').single;
      expect(uri.queryParametersAll['musicFolderId'], ['1', '3']);
    });

    test('- recent releases walk byYear down from the current year', () async {
      server.ok('getAlbumList2', {
        'albumList2': {
          'album': [albumJson('a1', name: 'One'), albumJson('a2', name: 'Two')],
        },
      });

      final albums = await client.getRecentReleases(libraryId: '1', limit: 6);

      expect(albums.map((a) => a.id), ['a1', 'a2']);
      final uri = server.calls('getAlbumList2').single;
      expect(uri.queryParameters['type'], 'byYear');
      expect(uri.queryParameters['fromYear'], '2026');
      expect(uri.queryParameters['toYear'], '1900');
      expect(uri.queryParameters['size'], '6');
      expect(uri.queryParameters['musicFolderId'], '1');
    });

    test(
      '- albums by release date page through byYear in the asked order',
      () async {
        server.ok('getAlbumList2', {
          'albumList2': {
            'album': [albumJson('a1', name: 'One')],
          },
        });

        await client.getAlbums(
          const LibraryQuery(
            sort: ItemSort.releaseDate,
            direction: SortDirection.descending,
            startIndex: 40,
          ),
        );
        await client.getAlbums(
          const LibraryQuery(
            sort: ItemSort.releaseDate,
            direction: SortDirection.ascending,
          ),
        );

        final calls = server.calls('getAlbumList2');
        expect(calls.first.queryParameters['type'], 'byYear');
        expect(calls.first.queryParameters['fromYear'], '2026');
        expect(calls.first.queryParameters['toYear'], '1900');
        expect(calls.first.queryParameters['offset'], '40');
        expect(calls.last.queryParameters['fromYear'], '1900');
        expect(calls.last.queryParameters['toYear'], '2026');
      },
    );

    test('- favourites come from getStarred2 with a real total', () async {
      server.ok('getStarred2', {
        'starred2': {
          'album': [
            albumJson('b', name: 'Beta'),
            albumJson('a', name: 'Alpha'),
            albumJson('c', name: 'Gamma'),
          ],
        },
      });

      final page = await client.getAlbums(
        const LibraryQuery(filters: {ItemFilterFlag.favorite}, limit: 2),
      );

      expect(page.items.map((a) => a.name), ['Alpha', 'Beta']);
      expect(page.totalRecordCount, 3);
    });

    test('- by id fan out to getAlbum and skip missing ones', () async {
      server.on('getAlbum', (uri) {
        final id = uri.queryParameters['id']!;
        if (id == 'gone') return subsonicFailed(70, 'not found');
        return subsonicOk({'album': albumJson(id, name: 'Album $id')});
      });

      final page = await client.getAlbums(
        const LibraryQuery(ids: ['a1', 'gone', 'a2'], limit: 3),
      );

      expect(page.items.map((a) => a.id), ['a1', 'a2']);
      expect(page.totalRecordCount, 2);
    });

    test(
      '- by rating list the rated albums first, then the rest by name',
      () async {
        const byName = ['b1', 'r2', 'b2', 'b3', 'r1', 'b4', 'b5'];
        server.on('getAlbumList2', (uri) {
          final type = uri.queryParameters['type'];
          final offset = int.parse(uri.queryParameters['offset'] ?? '0');
          final size = int.parse(uri.queryParameters['size']!);
          final ids = type == 'highest'
              ? const ['r1', 'r2']
              : byName.skip(offset).take(size).toList();
          return subsonicOk({
            'albumList2': {
              'album': [for (final id in ids) albumJson(id, name: id)],
            },
          });
        });
        const query = LibraryQuery(
          libraryId: '1',
          sort: ItemSort.rating,
          direction: SortDirection.descending,
          limit: 4,
        );

        final first = await client.getAlbums(query);
        final second = await client.getAlbums(query.copyWith(startIndex: 4));
        final third = await client.getAlbums(query.copyWith(startIndex: 8));

        expect(first.items.map((a) => a.id), ['r1', 'r2', 'b1', 'b2']);
        expect(second.items.map((a) => a.id), ['b3', 'b4', 'b5']);
        expect(third.items, isEmpty);
        final calls = server.calls('getAlbumList2');
        expect(calls.first.queryParameters['type'], 'highest');
        expect(calls.first.queryParameters['musicFolderId'], '1');
        expect(
          calls.where((c) => c.queryParameters['type'] == 'highest'),
          hasLength(1),
        );
        expect(
          calls
              .where((c) => c.queryParameters['type'] == 'alphabeticalByName')
              .map((c) => c.queryParameters['offset']),
          ['0', '3', '7'],
        );
      },
    );

    test('- by genre use the genre name', () async {
      server.ok('getAlbumList2', {
        'albumList2': {
          'album': [albumJson('a1')],
        },
      });

      await client.getAlbums(
        const LibraryQuery(genreIds: ['Heavy Metal'], limit: 30),
      );

      final uri = server.calls('getAlbumList2').single;
      expect(uri.queryParameters['type'], 'byGenre');
      expect(uri.queryParameters['genre'], 'Heavy Metal');
    });

    test('- by artist keep only album-artist albums', () async {
      server.ok('getArtist', {
        'artist': {
          'id': 'ar1',
          'name': 'Adele',
          'album': [
            albumJson('own', artistId: 'ar1', year: 2011),
            albumJson(
              'comp',
              artistId: 'va',
              artists: [
                {'id': 'va', 'name': 'Various Artists'},
              ],
              year: 2012,
            ),
          ],
        },
      });

      final page = await client.getAlbums(
        const LibraryQuery(artistIds: ['ar1']),
      );

      expect(page.items.map((a) => a.id), ['own']);
      expect(page.totalRecordCount, 1);
    });

    test('- by artist trust the artists list over artistId', () async {
      server.ok('getArtist', {
        'artist': {
          'id': 'ar1',
          'name': 'Artist',
          'album': [
            albumJson(
              'collab',
              artistId: 'ar2',
              artists: [
                {'id': 'ar2', 'name': 'Other'},
                {'id': 'ar1', 'name': 'Artist'},
              ],
            ),
          ],
        },
      });

      final page = await client.getAlbums(
        const LibraryQuery(artistIds: ['ar1']),
      );

      expect(page.items.map((a) => a.id), ['collab']);
    });

    test('- appears-on returns the albums of other album artists', () async {
      server.ok('getArtist', {
        'artist': {
          'id': 'ar1',
          'name': 'Adele',
          'album': [
            albumJson('own', artistId: 'ar1'),
            albumJson(
              'comp',
              artistId: 'va',
              artists: [
                {'id': 'va', 'name': 'Various Artists'},
              ],
            ),
          ],
        },
      });

      final page = await client.getAlbums(
        const LibraryQuery(appearsOnArtistId: 'ar1'),
      );

      expect(page.items.map((a) => a.id), ['comp']);
      expect(server.calls('getArtist').single.queryParameters['id'], 'ar1');
    });
  });

  group('artists', () {
    test('- reuse the index within the cache window and page it', () async {
      server.ok('getArtists', {
        'artists': {
          'index': [
            {
              'name': 'A',
              'artist': [
                {'id': 'ar2', 'name': 'Bob'},
                {'id': 'ar1', 'name': 'Alice'},
              ],
            },
            {
              'name': 'Z',
              'artist': [
                {'id': 'ar3', 'name': 'Zed'},
              ],
            },
          ],
        },
      });

      final first = await client.getArtists(const LibraryQuery(limit: 2));
      final second = await client.getArtists(
        const LibraryQuery(startIndex: 2, limit: 2),
      );

      expect(first.items.map((a) => a.name), ['Alice', 'Bob']);
      expect(first.totalRecordCount, 3);
      expect(second.items.map((a) => a.name), ['Zed']);
      expect(server.calls('getArtists'), hasLength(1));

      now = now.add(SubsonicClient.artistIndexTtl);
      await client.getArtists(const LibraryQuery());
      expect(server.calls('getArtists'), hasLength(2));
    });

    test('- rating sort puts the highest rated first, then by name', () async {
      server.ok('getArtists', {
        'artists': {
          'index': [
            {
              'name': 'A',
              'artist': [
                {'id': 'ar1', 'name': 'Alice'},
                {'id': 'ar2', 'name': 'Bob', 'userRating': 3},
                {'id': 'ar3', 'name': 'Cleo', 'userRating': 5},
                {'id': 'ar4', 'name': 'Dee', 'userRating': 3},
                {'id': 'ar5', 'name': 'Eve'},
              ],
            },
          ],
        },
      });

      final page = await client.getArtists(
        const LibraryQuery(
          sort: ItemSort.rating,
          direction: SortDirection.descending,
        ),
      );

      expect(page.items.map((a) => a.name), [
        'Cleo',
        'Bob',
        'Dee',
        'Alice',
        'Eve',
      ]);
      expect(page.items.first.userData.rating, 5);
    });

    test('- a new rating refetches the index', () async {
      server
        ..ok('getArtists', {
          'artists': {
            'index': [
              {
                'name': 'A',
                'artist': [
                  {'id': 'ar1', 'name': 'Alice'},
                ],
              },
            ],
          },
        })
        ..ok('setRating', {});

      await client.getArtists(const LibraryQuery());
      await client.setRating('ar1', 4);
      await client.getArtists(const LibraryQuery());

      expect(server.calls('getArtists'), hasLength(2));
    });

    test('- index is fetched and cached per library', () async {
      server.ok('getArtists', {
        'artists': {
          'index': [
            {
              'name': 'A',
              'artist': [
                {'id': 'ar1', 'name': 'Alice'},
              ],
            },
          ],
        },
      });

      await client.getArtists(const LibraryQuery(libraryId: '1'));
      await client.getArtists(const LibraryQuery(libraryId: '1'));
      await client.getArtists(const LibraryQuery(libraryId: '2'));

      final calls = server.calls('getArtists');
      expect(calls, hasLength(2));
      expect(calls.first.queryParameters['musicFolderId'], '1');
      expect(calls.last.queryParameters['musicFolderId'], '2');
    });
  });

  group('songs', () {
    test('- all songs page through search3 in natural order', () async {
      server.ok('search3', {
        'searchResult3': {
          'song': [childJson('s1'), childJson('s2')],
        },
      });

      final page = await client.getAllSongs(
        const LibraryQuery(libraryId: '1', startIndex: 200, limit: 2),
      );

      expect(page.items.map((s) => s.id), ['s1', 's2']);
      expect(page.totalRecordCount, 202);
      final uri = server.calls('search3').single;
      expect(uri.queryParameters['query'], '');
      expect(uri.queryParameters['songCount'], '2');
      expect(uri.queryParameters['songOffset'], '200');
      expect(uri.queryParameters['albumCount'], '0');
      expect(uri.queryParameters['artistCount'], '0');
      expect(uri.queryParameters['musicFolderId'], '1');
    });

    test('- liked songs can be ordered by when they were liked', () async {
      server.ok('getStarred2', {
        'starred2': {
          'song': [
            {...childJson('old'), 'starred': '2026-01-05T09:00:00Z'},
            {...childJson('new'), 'starred': '2026-04-10T21:30:00.123Z'},
            {...childJson('mid'), 'starred': '2026-02-20T12:00:00Z'},
          ],
        },
      });

      final page = await client.getAllSongs(
        const LibraryQuery(
          filters: {ItemFilterFlag.favorite},
          sort: ItemSort.dateLiked,
          direction: SortDirection.descending,
        ),
      );

      expect(client.capabilities.likedTimestamp, isTrue);
      expect(page.items.map((s) => s.id), ['new', 'mid', 'old']);
    });

    test('- random songs use getRandomSongs', () async {
      server.ok('getRandomSongs', {
        'randomSongs': {
          'song': [childJson('s1')],
        },
      });

      await client.getAllSongs(
        const LibraryQuery(sort: ItemSort.random, limit: 7),
      );

      expect(
        server.calls('getRandomSongs').single.queryParameters['size'],
        '7',
      );
    });

    test(
      '- played songs by play count come from the frequent albums',
      () async {
        server.ok('getAlbumList2', {
          'albumList2': {
            'album': [
              albumJson('a1', playCount: 9),
              albumJson('a2', playCount: 4),
            ],
          },
        });
        server.on('getAlbum', (uri) {
          final id = uri.queryParameters['id']!;
          return subsonicOk({
            'album': albumJson(
              id,
              songs: [
                childJson(
                  '$id-hot',
                  albumId: id,
                  playCount: id == 'a1' ? 7 : 3,
                ),
                childJson('$id-cold', albumId: id),
              ],
            ),
          });
        });

        final page = await client.getAllSongs(
          const LibraryQuery(
            libraryId: '1',
            sort: ItemSort.playCount,
            direction: SortDirection.descending,
            filters: {ItemFilterFlag.played},
            limit: 200,
          ),
        );

        expect(page.items.map((s) => s.id), ['a1-hot', 'a2-hot']);
        expect(page.totalRecordCount, 2);
        final list = server.calls('getAlbumList2').single;
        expect(list.queryParameters['type'], 'frequent');
        expect(list.queryParameters['musicFolderId'], '1');
        expect(server.calls('getAlbum'), hasLength(2));
      },
    );

    test('- a random genre set samples with getRandomSongs', () async {
      server.on('getRandomSongs', (uri) {
        final genre = uri.queryParameters['genre']!;
        return subsonicOk({
          'randomSongs': {
            'song': [
              for (var i = 0; i < 6; i++)
                childJson(
                  '$genre-$i',
                  genres: [genre],
                  playCount: i.isEven ? 1 : 0,
                ),
            ],
          },
        });
      });

      final page = await client.getSongsOfSet(
        const LibraryQuery(
          libraryId: '1',
          genreIds: ['Rock', 'rock'],
          sort: ItemSort.random,
          limit: 40,
        ),
      );

      expect(page.items, hasLength(12));
      final calls = server.calls('getRandomSongs');
      expect(calls.map((c) => c.queryParameters['genre']), ['Rock', 'rock']);
      expect(calls.first.queryParameters['size'], '40');
      expect(calls.first.queryParameters['musicFolderId'], '1');
      expect(server.calls('getSongsByGenre'), isEmpty);
    });

    test(
      '- a filtered genre set over-fetches and trims to the limit',
      () async {
        server.on('getRandomSongs', (uri) {
          return subsonicOk({
            'randomSongs': {
              'song': [
                for (var i = 0; i < 30; i++)
                  childJson('s$i', playCount: i < 10 ? 2 : 0),
              ],
            },
          });
        });

        final page = await client.getSongsOfSet(
          const LibraryQuery(
            genreIds: ['Rock'],
            filters: {ItemFilterFlag.unplayed},
            sort: ItemSort.random,
            limit: 5,
          ),
        );

        expect(page.items, hasLength(5));
        expect(page.items.every((s) => s.userData.playCount == 0), isTrue);
        expect(
          server.calls('getRandomSongs').single.queryParameters['size'],
          '25',
        );
      },
    );

    test('- an album plays in disc and track order', () async {
      server.ok('getAlbum', {
        'album': albumJson(
          'a1',
          songs: [
            childJson('s3', disc: 2, track: 1),
            childJson('s2', disc: 1, track: 2),
            childJson('s1', disc: 1, track: 1),
          ],
        ),
      });

      final page = await client.getSongs('a1');

      expect(page.items.map((s) => s.id), ['s1', 's2', 's3']);
      expect(page.totalRecordCount, 3);
    });

    test('- album songs carry their disc title and artwork', () async {
      server.ok('getAlbum', {
        'album': albumJson(
          'a1',
          discTitles: [
            {'disc': 1, 'title': 'Definitely Maybe', 'coverArt': 'mf-d1'},
            {'disc': 2, 'title': ''},
          ],
          songs: [
            childJson('s1', disc: 1, track: 1),
            childJson('s2', disc: 2, track: 1),
            childJson('s3', disc: 3, track: 1),
          ],
        ),
      });

      final page = await client.getSongs('a1');

      final byId = {for (final song in page.items) song.id: song};
      expect(byId['s1']!.discTitle, 'Definitely Maybe');
      expect(byId['s1']!.discCoverArt, 'mf-d1');
      expect(byId['s2']!.discTitle, isNull);
      expect(byId['s2']!.discCoverArt, isNull);
      expect(byId['s3']!.discTitle, isNull);
    });

    test('- an artist set walks own albums oldest first', () async {
      server.ok('getArtist', {
        'artist': {
          'id': 'ar1',
          'name': 'Artist',
          'album': [
            albumJson('new', artistId: 'ar1', year: 2020),
            albumJson('old', artistId: 'ar1', year: 1999),
            albumJson(
              'comp',
              artistId: 'va',
              artists: [
                {'id': 'va', 'name': 'Various Artists'},
              ],
              year: 2005,
            ),
          ],
        },
      });
      server.on('getAlbum', (uri) {
        final id = uri.queryParameters['id']!;
        return subsonicOk({
          'album': albumJson(id, songs: [childJson('$id-1', track: 1)]),
        });
      });

      final page = await client.getSongsOfSet(
        const LibraryQuery(artistIds: ['ar1'], sort: ItemSort.albumOrder),
      );

      expect(page.items.map((s) => s.id), ['old-1', 'new-1']);
    });
  });

  group('playlists', () {
    test('- replacing sends the first songs with createPlaylist and adds '
        'the rest in batches', () async {
      server.ok('createPlaylist', {});
      server.ok('updatePlaylist', {});
      final songs = [for (var i = 0; i < 450; i++) 's$i'];

      await client.replacePlaylistItems(playlistId: 'pl1', itemIds: songs);

      final create = server.calls('createPlaylist').single;
      expect(create.queryParameters['playlistId'], 'pl1');
      expect(create.queryParameters['name'], isNull);
      final updates = server.calls('updatePlaylist');
      expect([
        ...create.queryParametersAll['songId']!,
        for (final update in updates)
          ...update.queryParametersAll['songIdToAdd']!,
      ], songs);
      expect(updates, hasLength(2));
    });

    test('- replacing with nothing removes every entry', () async {
      server.ok('getPlaylist', {
        'playlist': {
          'id': 'pl1',
          'name': 'Mix',
          'entry': [childJson('s1'), childJson('s2'), childJson('s3')],
        },
      });
      server.ok('updatePlaylist', {});

      await client.replacePlaylistItems(playlistId: 'pl1', itemIds: const []);

      expect(server.calls('createPlaylist'), isEmpty);
      expect(
        server
            .calls('updatePlaylist')
            .single
            .queryParametersAll['songIndexToRemove'],
        ['0', '1', '2'],
      );
    });

    test(
      '- entries carry a verifiable entry id and playlist position',
      () async {
        server.ok('getPlaylist', {
          'playlist': {
            'id': 'pl1',
            'name': 'Mix',
            'entry': [childJson('s1', track: 9), childJson('s2', track: 2)],
          },
        });

        final page = await client.getPlaylistSongs('pl1');

        expect(page.items.map((s) => s.playlistItemId), ['0:s1', '1:s2']);
        expect(page.items.map((s) => s.indexNumber), [1, 2]);
      },
    );

    test('- removal sends the verified index', () async {
      server.ok('getPlaylist', {
        'playlist': {
          'id': 'pl1',
          'name': 'Mix',
          'entry': [childJson('s1'), childJson('s2'), childJson('s3')],
        },
      });
      server.ok('updatePlaylist', {});

      await client.removePlaylistItem(playlistId: 'pl1', entryId: '1:s2');

      final uri = server.calls('updatePlaylist').single;
      expect(uri.queryParameters['songIndexToRemove'], '1');
    });

    test('- removal re-locates the song when the list shifted', () async {
      server.ok('getPlaylist', {
        'playlist': {
          'id': 'pl1',
          'name': 'Mix',
          'entry': [childJson('s0'), childJson('s1'), childJson('s2')],
        },
      });
      server.ok('updatePlaylist', {});

      await client.removePlaylistItem(playlistId: 'pl1', entryId: '1:s2');

      expect(
        server
            .calls('updatePlaylist')
            .single
            .queryParameters['songIndexToRemove'],
        '2',
      );
    });

    test('- removal refuses to guess between duplicates', () async {
      server.ok('getPlaylist', {
        'playlist': {
          'id': 'pl1',
          'name': 'Mix',
          'entry': [childJson('s2'), childJson('s1'), childJson('s2')],
        },
      });

      await expectLater(
        client.removePlaylistItem(playlistId: 'pl1', entryId: '1:s2'),
        throwsA(
          isA<MediaServerException>().having(
            (e) => e.isNotFound,
            'notFound',
            true,
          ),
        ),
      );
      expect(server.calls('updatePlaylist'), isEmpty);
    });

    test('- creation marks the playlist public afterwards', () async {
      server.ok('createPlaylist', {
        'playlist': {'id': 'pl9', 'name': 'Shared'},
      });
      server.ok('updatePlaylist', {});

      final id = await client.createPlaylist(
        const PlaylistData(name: 'Shared', userId: 'joe', isPublic: true),
      );

      expect(id, 'pl9');
      expect(
        server.calls('createPlaylist').single.queryParameters['name'],
        'Shared',
      );
      final update = server.calls('updatePlaylist').single;
      expect(update.queryParameters['playlistId'], 'pl9');
      expect(update.queryParameters['public'], 'true');
    });

    test('- search filters the playlist list by name', () async {
      server.ok('getPlaylists', {
        'playlists': {
          'playlist': [
            {'id': 'p1', 'name': 'Road Trip'},
            {'id': 'p2', 'name': 'Sleep'},
          ],
        },
      });

      final page = await client.searchPlaylists(
        const SearchQuery(term: 'trip'),
      );

      expect(page.items.map((p) => p.id), ['p1']);
    });

    test(
      '- favourite playlists are empty since playlists cannot be starred',
      () async {
        server.ok('getPlaylists', {
          'playlists': {
            'playlist': [
              {'id': 'p1', 'name': 'Road Trip'},
            ],
          },
        });

        final page = await client.getPlaylists(
          const LibraryQuery(filters: {ItemFilterFlag.favorite}),
        );

        expect(page.items, isEmpty);
        expect(server.calls('getPlaylists'), isEmpty);
      },
    );
  });

  test(
    'playlist creation finds the playlist by name when no body comes back',
    () async {
      server.ok('createPlaylist', {});
      server.ok('getPlaylists', {
        'playlists': {
          'playlist': [
            {'id': 'old', 'name': 'Shared', 'created': '2026-01-01T00:00:00Z'},
            {'id': 'new', 'name': 'Shared', 'created': '2026-09-19T00:00:00Z'},
            {'id': 'other', 'name': 'Other', 'created': '2026-09-19T00:00:00Z'},
          ],
        },
      });
      server.ok('updatePlaylist', {});

      await client.createPlaylist(
        const PlaylistData(name: 'Shared', userId: 'joe', isPublic: true),
      );

      final update = server.calls('updatePlaylist').single;
      expect(update.queryParameters['playlistId'], 'new');
      expect(update.queryParameters['public'], 'true');
    },
  );

  group('artist details', () {
    setUp(() {
      server.ok('getArtist', {
        'artist': {'id': 'ar1', 'name': 'Insomnium', 'coverArt': 'ar-ar1'},
      });
    });

    test('- merge the biography from getArtistInfo2', () async {
      server.ok('getArtistInfo2', {
        'artistInfo2': {
          'biography':
              'Formed in <b>Joensuu</b>. <a href="https://last.fm/x">Read more on Last.fm</a> &amp; enjoy',
          'similarArtist': <Object?>[],
        },
      });

      final artist = await client.getItem('ar1', kind: ItemKind.artist);

      expect(
        artist.overview,
        'Formed in Joensuu. Read more on Last.fm & enjoy',
      );
      expect(
        server.calls('getArtistInfo2').single.queryParameters['id'],
        'ar1',
      );
    });

    test('- keep the artist when the info call fails or is empty', () async {
      server.on('getArtistInfo2', (_) => subsonicFailed(0, 'no agent'));
      expect(
        (await client.getItem('ar1', kind: ItemKind.artist)).overview,
        isNull,
      );

      server.ok('getArtistInfo2', {'artistInfo2': <String, Object?>{}});
      expect(
        (await client.getItem('ar1', kind: ItemKind.artist)).overview,
        isNull,
      );
    });
  });

  group('album details', () {
    setUp(() {
      server.ok('getAlbum', {
        'album': {'id': 'al1', 'name': 'Shadows', 'coverArt': 'al-al1'},
      });
    });

    test('- merge the notes from getAlbumInfo2', () async {
      server.ok('getAlbumInfo2', {
        'albumInfo': {
          'notes':
              'Recorded in <b>Helsinki</b>. <a href="https://last.fm/x">Read more on Last.fm</a> &amp; enjoy',
        },
      });

      final album = await client.getItem('al1', kind: ItemKind.album);

      expect(album.name, 'Shadows');
      expect(
        album.overview,
        'Recorded in Helsinki. Read more on Last.fm & enjoy',
      );
      expect(
        server.calls('getAlbumInfo2').single.queryParameters['id'],
        'al1',
      );
    });

    test('- keep the album when the info call fails or is empty', () async {
      server.on('getAlbumInfo2', (_) => subsonicFailed(0, 'no agent'));
      final failed = await client.getItem('al1', kind: ItemKind.album);
      expect(failed.name, 'Shadows');
      expect(failed.overview, isNull);

      server.ok('getAlbumInfo2', {'albumInfo': <String, Object?>{}});
      expect(
        (await client.getItem('al1', kind: ItemKind.album)).overview,
        isNull,
      );
    });
  });

  test('artist images become the artist page backdrop', () async {
    server.ok('getArtist', {
      'artist': {
        'id': 'ar1',
        'name': 'Insomnium',
        'coverArt': 'ar-ar1_abc',
        'artistImageUrl': 'http://music.local:4533/share/img/token?size=600',
      },
    });

    final artist = await client.getItem('ar1', kind: ItemKind.artist);

    expect(artist.images.hasBackdrop, isTrue);
    expect(
      client.imageUri(artist, kind: ImageKind.backdrop),
      Uri.parse('http://music.local:4533/share/img/token?size=600'),
    );
    expect(
      client.imageUri(artist)!.queryParameters['id'],
      'ar-ar1_abc',
    );
  });

  test(
    'a missing extension endpoint is not re-asked on every report',
    () async {
      server.on(
        'getOpenSubsonicExtensions',
        (_) => subsonicFailed(70, 'not found'),
      );
      server.ok('scrobble', {});
      const report = PlaybackReport(itemId: 'song-1', playSessionId: 's');

      await client.reportPlaybackStarted(report);
      await client.reportPlaybackProgress(report);
      await client.reportPlaybackProgress(report);
      expect(server.calls('getOpenSubsonicExtensions'), hasLength(1));
      expect(server.calls('scrobble'), hasLength(1));

      now = now.add(SubsonicClient.extensionRetryInterval);
      await client.reportPlaybackProgress(report);
      expect(server.calls('getOpenSubsonicExtensions'), hasLength(2));
    },
  );

  group('capabilities', () {
    test('- turn lyrics off when the server lacks the extension', () async {
      extensions(['formPost']);

      final resolved = await client.resolveCapabilities();

      expect(resolved.lyrics, isFalse);
      expect(resolved.similarAlbums, isFalse);
      expect(client.capabilities.lyrics, isFalse);

      server.ok('getSong', {'song': childJson('s1')});
      final item = await client.getItem('s1', kind: ItemKind.song);
      expect(item.hasLyrics, isFalse);
    });

    test('- allow several libraries at once on Navidrome', () async {
      extensions(['formPost']);

      final resolved = await client.resolveCapabilities();

      expect(resolved.multiLibrarySelection, isTrue);
    });

    test('- keep one library at a time on other Subsonic servers', () async {
      server.on(
        'getOpenSubsonicExtensions',
        (_) => {
          'subsonic-response': {
            'status': 'ok',
            'version': '1.16.1',
            'type': 'gonic',
            'openSubsonic': true,
            'openSubsonicExtensions': <Object?>[],
          },
        },
      );

      final resolved = await client.resolveCapabilities();

      expect(resolved.multiLibrarySelection, isFalse);
    });

    test(
      '- keep the defaults when the extension list cannot be read',
      () async {
        when(() => server.adapter.fetch(any(), any(), any())).thenThrow(
          DioException.connectionError(
            requestOptions: RequestOptions(path: '/'),
            reason: 'refused',
          ),
        );

        final resolved = await client.resolveCapabilities();

        expect(resolved.lyrics, isTrue);
      },
    );
  });

  group('playback reporting', () {
    const report = PlaybackReport(
      itemId: 'song-1',
      playSessionId: 'session',
      position: Duration(seconds: 130),
      duration: Duration(seconds: 200),
    );

    test('- uses reportPlayback when the server advertises it', () async {
      extensions(['playbackReport']);
      server.ok('reportPlayback', {});

      await client.reportPlaybackStarted(report);
      await client.reportPlaybackProgress(report);
      await client.reportPlaybackStopped(report);

      final states = [
        for (final uri in server.calls('reportPlayback'))
          uri.queryParameters['state'],
      ];
      expect(states, ['starting', 'playing', 'stopped']);
      expect(
        server.calls('reportPlayback').last.queryParameters['positionMs'],
        '130000',
      );
      expect(
        [
          for (final uri in server.calls('reportPlayback'))
            uri.queryParameters['ignoreScrobble'],
        ],
        ['true', 'true', 'true'],
      );
      expect(server.calls('scrobble'), isEmpty);
    });

    test('- a suspended session is cleared without a scrobble', () async {
      extensions(['playbackReport']);
      server.ok('reportPlayback', {});

      await client.reportPlaybackSuspended(report);

      final params = server.calls('reportPlayback').single.queryParameters;
      expect(params['state'], 'stopped');
      expect(params['ignoreScrobble'], 'true');
      expect(params['positionMs'], '130000');
      expect(server.calls('scrobble'), isEmpty);
    });

    test('- suspending is silent without the extension', () async {
      extensions([]);
      server.ok('scrobble', {});

      await client.reportPlaybackSuspended(report);

      expect(server.calls('scrobble'), isEmpty);
      expect(server.calls('reportPlayback'), isEmpty);
    });

    test('- without the extension only now playing is sent', () async {
      extensions([]);
      server.ok('scrobble', {});

      await client.reportPlaybackStarted(report);
      await client.reportPlaybackProgress(report);
      await client.reportPlaybackStopped(report);

      final call = server.calls('scrobble').single;
      expect(call.queryParameters['submission'], 'false');
      expect(call.queryParameters['id'], 'song-1');
    });

    test('- submits plays in one scrobble call with their times', () async {
      server.ok('scrobble', {});
      final first = DateTime.utc(2026, 12, 17, 10);
      final second = DateTime.utc(2026, 12, 17, 10, 4);

      await client.submitPlays([
        (itemId: 'song-1', playedAt: first),
        (itemId: 'song-2', playedAt: second),
      ]);

      final call = server.calls('scrobble').single;
      expect(call.queryParameters['submission'], 'true');
      expect(call.queryParametersAll['id'], ['song-1', 'song-2']);
      expect(call.queryParametersAll['time'], [
        '${first.millisecondsSinceEpoch}',
        '${second.millisecondsSinceEpoch}',
      ]);
    });
  });

  test('libraries come from the music folders', () async {
    server.ok('getMusicFolders', {
      'musicFolders': {
        'musicFolder': [
          {'id': 1, 'name': 'Music Library'},
        ],
      },
    });

    final page = await client.getLibraries();

    expect(page.items.single.id, '1');
    expect(page.items.single.kind, ItemKind.library);
    expect(page.items.single.collectionType, 'music');
  });

  group('no music folders', () {
    setUp(() {
      server.ok('getMusicFolders', {
        'musicFolders': <String, Object?>{},
      });
    });

    test('- one whole-catalog library when albums are still served', () async {
      server.ok('getAlbumList2', {
        'albumList2': {
          'album': [albumJson('a1')],
        },
      });

      final page = await client.getLibraries();
      final library = page.items.single;

      expect(library.kind, ItemKind.library);
      expect(library.collectionType, 'music');
      expect(
        server.calls('getAlbumList2').single.queryParameters,
        isNot(contains('musicFolderId')),
      );

      await client.getAlbums(
        LibraryQuery(libraryId: library.id, sort: ItemSort.dateCreated),
      );
      expect(
        server.calls('getAlbumList2').last.queryParameters,
        isNot(contains('musicFolderId')),
      );

      final fetched = await client.getItem(library.id, kind: ItemKind.library);
      expect(fetched.id, library.id);
    });

    test('- artists come from search3 because getArtists fails', () async {
      server
        ..ok('getAlbumList2', {
          'albumList2': {
            'album': [albumJson('a1')],
          },
        })
        ..on('getArtists', (_) => subsonicFailed(70, 'Library not found'))
        ..ok('search3', {
          'searchResult3': {
            'artist': [
              {'id': 'ar-1', 'name': 'Artist One'},
            ],
          },
        });

      final library = (await client.getLibraries()).items.single;
      final page = await client.getArtists(
        LibraryQuery(libraryId: library.id, sort: ItemSort.name),
      );

      expect(page.items.single.id, 'ar-1');
      expect(server.calls('getArtists'), isEmpty);
      final search = server.calls('search3').single.queryParameters;
      expect(search['query'], '');
      expect(search, isNot(contains('musicFolderId')));
    });

    test('- no library when the server serves nothing either', () async {
      server.ok('getAlbumList2', {'albumList2': <String, Object?>{}});

      final page = await client.getLibraries();

      expect(page.items, isEmpty);
    });
  });

  test('ratings are advertised and sent as setRating', () async {
    server.ok('setRating', {});

    expect(client.capabilities.ratings, isTrue);

    await client.setRating('s-1', 4);
    await client.setRating('s-1', 0);
    await client.setRating('s-1', 9);

    final calls = server.calls('setRating');
    expect(calls.map((c) => c.queryParameters['id']), ['s-1', 's-1', 's-1']);
    expect(calls.map((c) => c.queryParameters['rating']), ['4', '0', '5']);
  });

  test('favourites star and unstar by id', () async {
    server.ok('star', {});
    server.ok('unstar', {});

    await client.setFavorite('al-1', favorite: true);
    await client.setFavorite('al-1', favorite: false);

    expect(server.calls('star').single.queryParameters['id'], 'al-1');
    expect(server.calls('unstar').single.queryParameters['id'], 'al-1');
  });

  test('lyrics prefer the synced variant and map offsets', () async {
    server.ok('getLyricsBySongId', {
      'lyricsList': {
        'structuredLyrics': [
          {
            'lang': 'eng',
            'synced': false,
            'line': [
              {'value': 'plain'},
            ],
          },
          {
            'lang': 'eng',
            'synced': true,
            'offset': 250,
            'line': [
              {'start': 1000, 'value': 'first'},
              {'start': 2500, 'value': 'second'},
            ],
          },
        ],
      },
    });

    final lyrics = await client.getLyrics('s1');

    expect(lyrics?.isSynced, isTrue);
    expect(lyrics?.offset, const Duration(milliseconds: 250));
    expect(lyrics?.lines.map((l) => l.text), ['first', 'second']);
    expect(lyrics?.lines.first.start, const Duration(seconds: 1));
  });

  test('lyrics are null when the server has none', () async {
    server.ok('getLyricsBySongId', {'lyricsList': <String, Object?>{}});
    expect(await client.getLyrics('s1'), isNull);

    server.on('getLyricsBySongId', (_) => subsonicFailed(70, 'not found'));
    expect(await client.getLyrics('s1'), isNull);
  });

  group('getInstantMix', () {
    test('- maps similar songs for any seed id', () async {
      server.ok('getSimilarSongs', {
        'similarSongs': {
          'song': [childJson('song-1'), childJson('song-2')],
        },
      });

      final songs = await client.getInstantMix('album-1', limit: 25);

      final uri = server.calls('getSimilarSongs').single;
      expect(uri.queryParameters['id'], 'album-1');
      expect(uri.queryParameters['count'], '25');
      expect(songs.map((song) => song.id), ['song-1', 'song-2']);
      expect(songs.first.kind, ItemKind.song);
    });

    test('- returns nothing when the server knows no similar songs', () async {
      server.ok('getSimilarSongs', {'similarSongs': <String, Object?>{}});

      expect(await client.getInstantMix('song-1'), isEmpty);
    });
  });

  group('getTopSongs', () {
    LibraryItem artist() => const LibraryItem(
      id: 'artist-1',
      name: 'Portishead',
      kind: ItemKind.artist,
    );

    test('- asks by artist name when the id extension is missing', () async {
      extensions(['songLyrics']);
      server.ok('getTopSongs', {
        'topSongs': {
          'song': [childJson('song-1'), childJson('song-2')],
        },
      });

      final songs = await client.getTopSongs(artist(), limit: 7);

      final uri = server.calls('getTopSongs').single;
      expect(uri.queryParameters['artist'], 'Portishead');
      expect(uri.queryParameters.containsKey('id'), isFalse);
      expect(uri.queryParameters['count'], '7');
      expect(songs.map((song) => song.id), ['song-1', 'song-2']);
      expect(songs.first.kind, ItemKind.song);
    });

    test('- adds the artist id when the server supports it', () async {
      extensions([SubsonicClient.topSongsByArtistIdExtension]);
      server.ok('getTopSongs', {'topSongs': <String, Object?>{}});

      expect(await client.getTopSongs(artist()), isEmpty);

      final uri = server.calls('getTopSongs').single;
      expect(uri.queryParameters['artist'], 'Portishead');
      expect(uri.queryParameters['id'], 'artist-1');
    });
  });

  group('letterOffset', () {
    test('- artists come from the cached index', () async {
      server.ok('getArtists', {
        'artists': {
          'index': [
            {
              'name': 'A',
              'artist': [
                {'id': 'ar2', 'name': 'Bob'},
                {'id': 'ar1', 'name': 'Alice'},
                {'id': 'ar4', 'name': 'The Cure', 'sortName': 'cure'},
              ],
            },
            {
              'name': 'Z',
              'artist': [
                {'id': 'ar3', 'name': 'Zed'},
              ],
            },
          ],
        },
      });

      await client.getArtists(const LibraryQuery());
      final ascending = await client.letterOffset(
        ItemKind.artist,
        const LibraryQuery(),
        'C',
      );
      final descending = await client.letterOffset(
        ItemKind.artist,
        const LibraryQuery(direction: SortDirection.descending),
        'B',
      );

      expect(ascending, const LetterOffset(2, total: 4));
      expect(descending, const LetterOffset(2, total: 4));
      expect(server.calls('getArtists'), hasLength(1));
    });

    test('- albums are found by probing the alphabetical list', () async {
      const names = [
        '1999',
        'Abbey Road',
        'Aja',
        'Blue',
        'Kid A',
        'Rumours',
        'Zen Arcade',
      ];
      server.on('getAlbumList2', (uri) {
        final offset = int.parse(uri.queryParameters['offset'] ?? '0');
        final size = int.parse(uri.queryParameters['size'] ?? '10');
        return subsonicOk({
          'albumList2': {
            'album': [
              for (var i = offset; i < offset + size && i < names.length; i++)
                albumJson('al-$i', name: names[i]),
            ],
          },
        });
      });

      final offset = await client.letterOffset(
        ItemKind.album,
        const LibraryQuery(libraryId: '1'),
        'K',
      );

      expect(offset, const LetterOffset(4, total: 7));
      final calls = server.calls('getAlbumList2');
      expect(calls.length, lessThanOrEqualTo(10));
      for (final call in calls) {
        expect(call.queryParameters['type'], 'alphabeticalByName');
        expect(call.queryParameters['size'], '1');
        expect(call.queryParameters['musicFolderId'], '1');
      }

      final again = await client.letterOffset(
        ItemKind.album,
        const LibraryQuery(libraryId: '1'),
        'Z',
      );
      expect(again, const LetterOffset(6, total: 7));
      expect(
        server.calls('getAlbumList2').length - calls.length,
        lessThanOrEqualTo(3),
      );
    });

    test(
      '- albums have no index when the server order is not by name',
      () async {
        expect(
          await client.letterOffset(
            ItemKind.album,
            const LibraryQuery(direction: SortDirection.descending),
            'K',
          ),
          isNull,
        );
        expect(
          await client.letterOffset(ItemKind.song, const LibraryQuery(), 'K'),
          isNull,
        );
        expect(server.requests, isEmpty);
      },
    );
  });
}

@Tags(['subsonic'])
library;

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_backends.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/server_session.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';

void main() {
  final env = Platform.environment;
  final baseUrl = env['SUBSONIC_URL'] ?? 'http://localhost:4533';
  final apiKey = env['SUBSONIC_API_KEY'];
  final expectedUser = env['SUBSONIC_USER'];
  final skip = apiKey == null ? 'set SUBSONIC_API_KEY' : false;

  late Dio dio;
  late ServerSession session;
  late MediaServerClient client;

  MediaServerClient clientWithToken(String token) => clientFor(
    ServerType.subsonic,
    dio: dio,
    baseUrl: baseUrl,
    userId: session.userId,
    token: token,
    deviceId: 'jellybox-live-test',
  );

  setUpAll(() async {
    if (apiKey == null) return;
    dio = Dio(BaseOptions(contentType: 'application/json'));
    session = await apiKeyAuthenticatorFor(
      ServerType.subsonic,
      dio: dio,
    )!.signInWithApiKey(apiKey, serverUrl: baseUrl);
    client = clientWithToken(session.token);
  });

  test('probe reports API key support', () async {
    final identity = await ServerProbeService().discover(baseUrl);
    expect(identity?.serverType, ServerType.subsonic);
    expect(identity?.apiKeyAuth, isTrue);
  }, skip: skip);

  test('signing in with the key learns its owner', () {
    expect(session.userId, isNotEmpty);
    if (expectedUser != null) expect(session.userId, expectedUser);
    expect(session.token, 'apikey:$apiKey');
  }, skip: skip);

  test('the key alone browses the library', () async {
    expect(await client.validateSession(), SessionStatus.valid);
    final libraries = await client.getLibraries();
    expect(libraries.items, isNotEmpty);
    final songs = await client.getAllSongs(
      LibraryQuery(libraryId: libraries.items.first.id, limit: 1),
    );
    expect(songs.items, hasLength(1));
  }, skip: skip);

  test('stream and cover URLs carry only the key and play', () async {
    final songs = await client.getAllSongs(const LibraryQuery(limit: 1));
    final song = songs.items.single;

    final source = await client.resolveStreamSource(
      song,
      playSessionId: 'live',
      target: StreamTargetProfile.localPlayer(isAndroid: false),
    );
    expect(source.uri.queryParameters['apiKey'], apiKey);
    expect(source.uri.queryParameters.keys, isNot(contains('u')));
    final head = await Dio().headUri<void>(source.uri);
    expect(head.statusCode, 200);
    expect(head.headers.value('content-type'), source.mimeType);

    final cover = client.imageUri(song, kind: ImageKind.album, size: 64)!;
    expect(cover.queryParameters.keys, isNot(contains('u')));
    final art = await Dio().headUri<void>(cover);
    expect(art.headers.value('content-type'), startsWith('image/'));
  }, skip: skip);

  test('an unknown key is refused and expires a saved session', () async {
    const unknown = 'nds_0000000000000000000000';
    await expectLater(
      apiKeyAuthenticatorFor(
        ServerType.subsonic,
        dio: dio,
      )!.signInWithApiKey(unknown, serverUrl: baseUrl),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    expect(
      await clientWithToken('apikey:$unknown').validateSession(),
      SessionStatus.invalid,
    );
  }, skip: skip);
}

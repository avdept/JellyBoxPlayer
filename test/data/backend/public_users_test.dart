import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/media_server_backends.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:mocktail/mocktail.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

void main() {
  late MockHttpClientAdapter adapter;
  late Dio dio;
  late List<RequestOptions> requests;

  const serverUrl = 'http://media.local:8096';

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
    registerFallbackValue(const Stream<Uint8List>.empty());
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    requests = [];
    dio = Dio()..httpClientAdapter = adapter;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((
      invocation,
    ) async {
      requests.add(invocation.positionalArguments.first as RequestOptions);
      return ResponseBody.fromString(
        jsonEncode([
          {'Id': 'u1', 'Name': 'Anna', 'PrimaryImageTag': 'tag'},
          {'Id': 'u2', 'Name': 'Ben'},
        ]),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });
  });

  test('Jellyfin lists the public users with their pictures', () async {
    final users = await authenticatorFor(
      ServerType.jellyfin,
      dio: dio,
    ).publicUsers(serverUrl: serverUrl);

    expect(requests.single.uri.toString(), '$serverUrl/Users/Public');
    expect(users.map((user) => user.name), ['Anna', 'Ben']);
    expect(users.first.imageUrl, '$serverUrl/UserImage?userId=u1');
    expect(users.last.imageUrl, isNull);
  });

  test('Emby uses its own picture address', () async {
    final users = await authenticatorFor(
      ServerType.emby,
      dio: dio,
    ).publicUsers(serverUrl: serverUrl);

    expect(users.first.imageUrl, '$serverUrl/Users/u1/Images/Primary');
  });

  test('Navidrome has no public user list', () async {
    final users = await authenticatorFor(
      ServerType.subsonic,
      dio: dio,
    ).publicUsers(serverUrl: serverUrl);

    expect(users, isEmpty);
    expect(requests, isEmpty);
  });
}

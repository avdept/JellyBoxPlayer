import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/lyrics/server_lyrics_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/lyrics_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    deviceId = 'test-device';
    registerFallbackValue(RequestOptions(path: '/'));
    registerFallbackValue(const Stream<Uint8List>.empty());
  });

  test(
    'nothing is asked of the server while a switch has no session',
    () async {
      SharedPreferences.setMockInitialValues({});
      final adapter = MockHttpClientAdapter();
      final container = createProviderContainer(
        overrides: [
          dioProvider.overrideWithValue(Dio()..httpClientAdapter = adapter),
        ],
      );

      await container.read(resolvedCapabilitiesProvider.future);

      expect(
        container.read(lyricsSourcesProvider).whereType<ServerLyricsSource>(),
        isEmpty,
      );
      verifyNever(() => adapter.fetch(any(), any(), any()));
    },
  );
}

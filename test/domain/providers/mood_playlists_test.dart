import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audiomuse/mood_playlists.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/playlist_cover_files.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/mood_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';

class MockMediaServerClient extends Mock implements MediaServerClient {}

class MockCurrentLibraryNotifier extends AutoDisposeAsyncNotifier<LibraryItem?>
    with Mock
    implements CurrentLibraryNotifier {}

LibraryItem playlist(String id, String name) =>
    LibraryItem(id: id, name: name, kind: ItemKind.playlist).withMoodName();

void main() {
  group('moodNameOf', () {
    test('- strips the AudioMuse suffix', () {
      expect(moodNameOf('Joyful Rock_automatic'), 'Joyful Rock');
      expect(moodNameOf('  Calm Jazz_AUTOMATIC '), 'Calm Jazz');
      expect(
        moodNameOf('Electronic_Indie_Energetic_automatic'),
        'Electronic Indie Energetic',
      );
      expect(moodNameOf('Rock__ Chill_automatic'), 'Rock Chill');
    });

    test('- ignores names without the suffix or with nothing before it', () {
      expect(moodNameOf('Road trip'), isNull);
      expect(moodNameOf('automatic'), isNull);
      expect(moodNameOf('_automatic'), isNull);
      expect(moodNameOf('__automatic'), isNull);
    });
  });

  group('LibraryItem.withMoodName', () {
    test('- renames mood playlists and keys their cover by name', () {
      final first = playlist('id-1', 'Joyful Rock_automatic');
      final regenerated = playlist('id-2', 'joyful rock_automatic');

      expect(first.name, 'Joyful Rock');
      expect(first.isMood, isTrue);
      expect(first.coverKey, regenerated.coverKey);
    });

    test('- leaves other playlists and other kinds alone', () {
      final regular = playlist('id-1', 'Road trip');
      const album = LibraryItem(
        id: 'album-1',
        name: 'Live_automatic',
        kind: ItemKind.album,
      );

      expect(regular.isMood, isFalse);
      expect(regular.coverKey, 'id-1');
      expect(album.withMoodName(), album);
    });

    test('- cleans playlists saved before moods existed', () {
      final saved = LibraryItem.fromJson(const {
        'id': 'id-1',
        'name': 'Joyful Indie_automatic',
        'kind': 'playlist',
      });

      expect(saved.name, 'Joyful Indie');
      expect(saved.isMood, isTrue);
    });

    test('- tidies moods saved with underscores', () {
      final saved = LibraryItem.fromJson(const {
        'id': 'id-1',
        'name': 'Electronic_Indie',
        'kind': 'playlist',
        'isMood': true,
      });

      expect(saved.name, 'Electronic Indie');
    });

    test('- keeps the flag through JSON', () {
      final mood = playlist('id-1', 'Joyful Rock_automatic');

      final restored = LibraryItem.fromJson(mood.toJson());

      expect(restored.isMood, isTrue);
      expect(restored.name, 'Joyful Rock');
    });
  });

  test('the generated cover is the same for the same mood name', () {
    expect(moodCoverSeed('Joyful Rock'), moodCoverSeed('joyful rock '));
    expect(moodCoverSeed('Joyful Rock'), isNot(moodCoverSeed('Calm Jazz')));
    expect(moodCoverSeed('Joyful Rock'), 1982488681);
  });

  group('playlist lists', () {
    late MockMediaServerClient client;
    late AppSettingsNotifier settings;
    late List<LibraryItem> served;

    setUpAll(() => registerFallbackValue(const LibraryQuery()));

    setUp(() {
      client = MockMediaServerClient();
      settings = AppSettingsNotifier(null);
      served = [
        playlist('p-1', 'Calm Jazz_automatic'),
        playlist('p-2', 'Gym'),
        playlist('p-3', 'Joyful Rock_automatic'),
        playlist('p-4', 'Road trip'),
      ];
      when(() => client.getPlaylists(any())).thenAnswer((invocation) async {
        final query = invocation.positionalArguments.first as LibraryQuery;
        return LibraryPage(
          items: served.skip(query.startIndex).take(query.limit).toList(),
          totalRecordCount: served.length,
        );
      });
    });

    ProviderContainer container() {
      final library = MockCurrentLibraryNotifier();
      when(library.build).thenReturn(null);
      return createProviderContainer(
        overrides: [
          mediaServerClientProvider.overrideWithValue(client),
          appSettingsProvider.overrideWith((_) => settings),
          baseUrlProvider.overrideWith((_) => 'http://jellyfin.local'),
          currentUserProvider.overrideWith(
            (_) => const User(userId: 'user-1', token: 't'),
          ),
          isOfflineProvider.overrideWithValue(false),
          currentLibraryProvider.overrideWith(() => library),
          serverCapabilitiesProvider.overrideWithValue(
            const MediaServerCapabilities(
              artistScopes: {ArtistScope.allArtists},
            ),
          ),
          artistBrowseScopeProvider.overrideWithValue(ArtistScope.allArtists),
        ],
      );
    }

    List<String> names(Iterable<LibraryItem> items) => [
      for (final item in items) item.name,
    ];

    test('- moods get their own list and leave the regular ones', () async {
      final ref = container();

      expect(
        names(await ref.read(moodPlaylistsProvider.future)),
        ['Calm Jazz', 'Joyful Rock'],
      );
      expect(names(await ref.read(homePlaylistsProvider.future)), [
        'Gym',
        'Road trip',
      ]);
      ref.listen(playlistsProvider, (_, _) {});
      final page = await ref.read(playlistsProvider.future);
      expect(page.totalCount, 2);
      expect(names(page.items.nonNulls), ['Gym', 'Road trip']);
    });

    test('- with moods shown among playlists there is no Moods list', () async {
      settings.setEnabled(AppSetting.moodsWithPlaylists, value: true);
      final ref = container();

      expect(await ref.read(moodPlaylistsProvider.future), isEmpty);
      expect(names(await ref.read(homePlaylistsProvider.future)), [
        'Calm Jazz',
        'Gym',
        'Joyful Rock',
        'Road trip',
      ]);
      ref.listen(playlistsProvider, (_, _) {});
      final page = await ref.read(playlistsProvider.future);
      expect(page.totalCount, 4);
    });

    test('- the A–Z ruler counts only the playlists shown', () async {
      final ref = container();
      ref
          .read(filterProvider.notifier)
          .filter(field: EntityFilter.sortName, desc: false);
      ref.listen(playlistsProvider, (_, _) {});
      await ref.read(playlistsProvider.future);

      final notifier = ref.read(playlistsProvider.notifier);

      expect(await notifier.indexOfLetter('R'), 1);
    });
  });

  group('MoodCoversNotifier', () {
    late Directory directory;
    late List<PlaylistCoverDesign> rendered;
    late MoodCoversNotifier notifier;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('mood_covers');
      rendered = [];
      notifier = MoodCoversNotifier(
        PlaylistCoverFiles(directory: () async => directory),
        render: (design) async {
          rendered.add(design);
          return Uint8List.fromList(design.title.codeUnits);
        },
      );
    });

    tearDown(() async {
      notifier.dispose();
      if (directory.existsSync()) await directory.delete(recursive: true);
    });

    Future<void> settle(MoodCoversNotifier covers, LibraryItem mood) async {
      for (var i = 0; i < 200 && covers.coverFor(mood) == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    test(
      '- draws one cover per mood name and reuses it after a re-run',
      () async {
        final first = playlist('id-1', 'Joyful Rock_automatic');
        final regenerated = playlist('id-2', 'Joyful Rock_automatic');

        expect(notifier.coverFor(first), isNull);
        await settle(notifier, first);
        final file = notifier.coverFor(first);

        expect(file, isNotNull);
        expect(file!.existsSync(), isTrue);
        expect(notifier.coverFor(regenerated), file);
        expect(rendered.map((design) => design.title), ['Joyful Rock']);
      },
    );

    test('- reuses a cover already on disk', () async {
      final mood = playlist('id-1', 'Joyful Rock_automatic');
      await settle(notifier, mood);

      final next = MoodCoversNotifier(
        PlaylistCoverFiles(directory: () async => directory),
        render: (design) async {
          rendered.add(design);
          return Uint8List(0);
        },
      );
      addTearDown(next.dispose);
      await settle(next, mood);

      expect(next.coverFor(mood)?.path, notifier.coverFor(mood)?.path);
      expect(rendered, hasLength(1));
    });

    test('- leaves regular playlists alone', () async {
      notifier.coverFor(playlist('id-1', 'Road trip'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(rendered, isEmpty);
      expect(notifier.state, isEmpty);
    });
  });
}

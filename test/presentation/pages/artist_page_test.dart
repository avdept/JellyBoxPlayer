import 'dart:math';

import 'package:faker_dart/faker_dart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/presentation/pages/artist_page.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import 'package:jplayer/src/data/backend/library_query.dart';

class MockMediaServerClient extends Mock implements MediaServerClient {}

class MockUser extends Mock implements User {}

class MockCatalogSource extends Mock implements CatalogSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MediaServerClient mockMediaServerClient;
  late User mockUser;

  final faker = Faker.instance;
  final mockBaseUrl = faker.internet.url();
  final mockArtist = LibraryItem(
    id: faker.datatype.uuid(),
    name: faker.name.fullName(),
    kind: ItemKind.artist,
    albumArtist: faker.name.fullName(),
    images: ImageRefs(primary: faker.datatype.uuid()),
  );
  final mockAlbums = LibraryPage(
    items: List.generate(
      5,
      (_) => LibraryItem(
        id: faker.datatype.uuid(),
        name: faker.lorem.sentence(),
        kind: ItemKind.album,
        productionYear: faker.date.past(DateTime.now()).year,
        albumArtist: faker.name.fullName(),
      ),
    ),
    totalRecordCount: faker.datatype.number(),
  );
  final mockAppearsOn = LibraryPage(
    items: List.generate(
      5,
      (_) => LibraryItem(
        id: faker.datatype.uuid(),
        name: faker.lorem.sentence(),
        kind: ItemKind.album,
        productionYear: faker.date.past(DateTime.now()).year,
        albumArtist: faker.name.fullName(),
      ),
    ),
    totalRecordCount: faker.datatype.number(),
  );
  final mockUserId = faker.datatype.uuid();

  Widget getWidgetUT({
    required LibraryItem artist,
    List<Override> overrides = const [],
  }) => createTestApp(
    providerContainer: createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWith((_) => mockMediaServerClient),
        baseUrlProvider.overrideWith((_) => mockBaseUrl),
        currentUserProvider.overrideWith((_) => mockUser),
        ...overrides,
      ],
    ),
    home: ArtistPage(artist: artist),
  );

  Future<LibraryPage> mockGetAlbums({
    String? contributingArtistIds,
    List<String>? artistIds,
  }) {
    return mockMediaServerClient.getAlbums(
      any(
        that: predicate<LibraryQuery>((query) {
          if (contributingArtistIds != null &&
              query.appearsOnArtistId != contributingArtistIds) {
            return false;
          }
          if (artistIds != null &&
              query.artistIds.join(',') != artistIds.join(',')) {
            return false;
          }
          return true;
        }),
      ),
    );
  }

  setUpAll(() {
    registerFallbackValue(ImageKind.primary);
    registerFallbackValue(mockArtist);
    registerFallbackValue(const LibraryQuery());
  });

  setUp(() {
    mockMediaServerClient = MockMediaServerClient();
    mockUser = MockUser();
    when(
      () => mockMediaServerClient.capabilities,
    ).thenReturn(const MediaServerCapabilities());
    when(
      () => mockMediaServerClient.imageUri(
        any(),
        kind: any(named: 'kind'),
        size: any(named: 'size'),
      ),
    ).thenReturn(Uri.parse('https://example.com/image.jpg'));
    when(
      () => mockGetAlbums(artistIds: [mockArtist.id]),
    ).thenAnswer((_) async => mockAlbums);
    when(
      () => mockGetAlbums(contributingArtistIds: mockArtist.id),
    ).thenAnswer((_) async => mockAppearsOn);
    when(() => mockUser.userId).thenReturn(mockUserId);
    when(
      () => mockMediaServerClient.getItem(
        mockArtist.id,
        kind: ItemKind.artist,
      ),
    ).thenAnswer((_) async => mockArtist);
  });

  group('ArtistPage', () {
    testWidgets(
      '- displays artist details',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT(artist: mockArtist));
        await widgetTester.pump(Duration.zero);
        expect(find.text(mockArtist.name), findsAtLeastNWidgets(1));
        expect(find.text('Read more'), findsNothing);
      },
    );

    testWidgets(
      '- a long biography shows two lines and expands on Read more',
      (widgetTester) async {
        final bio = List.filled(20, 'Formed in a garage.').join(' ');
        final artist = mockArtist.copyWith(overview: bio);
        await widgetTester.pumpWidget(getWidgetUT(artist: artist));
        await widgetTester.pump(Duration.zero);
        expect(find.text(bio), findsOneWidget);
        expect(find.byType(SelectableText), findsNothing);

        await widgetTester.tap(find.text('Read more'));
        await widgetTester.pump();

        expect(find.byType(SelectableText), findsOneWidget);
        expect(find.text('Read less'), findsOneWidget);

        await widgetTester.tap(find.text('Read less'));
        await widgetTester.pump();

        expect(find.byType(SelectableText), findsNothing);
        expect(find.text('Read more'), findsOneWidget);
      },
    );

    testWidgets(
      '- displays list of albums',
      (widgetTester) async {
        when(
          () => mockGetAlbums(contributingArtistIds: mockArtist.id),
        ).thenAnswer((_) async => mockAppearsOn.copyWith(items: const []));
        await widgetTester.pumpWidget(getWidgetUT(artist: mockArtist));
        await widgetTester.pump(Duration.zero);
        await widgetTester.scrollUntilVisible(find.text('Albums'), 200);
        await widgetTester.pump();
        final albumUT = mockAlbums.items.first;
        final albumFinder = find.byType(AlbumView);
        expect(albumFinder, findsWidgets);
        expect(
          find.descendant(of: albumFinder, matching: find.text(albumUT.name)),
          findsOneWidget,
        );
        expect(find.text('Newest release'), findsNothing);
        expect(find.text('Albums'), findsOneWidget);
        expect(find.text('Appears On'), findsNothing);
      },
    );

    testWidgets(
      '- displays list of appears on',
      (widgetTester) async {
        when(
          () => mockGetAlbums(artistIds: [mockArtist.id]),
        ).thenAnswer((_) async => mockAlbums.copyWith(items: const []));
        await widgetTester.pumpWidget(getWidgetUT(artist: mockArtist));
        await widgetTester.pump(Duration.zero);
        await widgetTester.scrollUntilVisible(find.text('Appears On'), 200);
        await widgetTester.pump();
        final albumUT = mockAppearsOn.items.first;
        final albumFinder = find.byType(AlbumView);
        expect(albumFinder, findsWidgets);
        expect(
          find.descendant(of: albumFinder, matching: find.text(albumUT.name)),
          findsOneWidget,
        );
        expect(find.text('Appears On'), findsOneWidget);
        expect(find.text('Albums'), findsNothing);
      },
    );

    testWidgets(
      '- hidden popular songs are never requested or shown',
      (widgetTester) async {
        when(
          () => mockMediaServerClient.getTopSongs(any()),
        ).thenAnswer((_) async => mockAlbums.items);
        await widgetTester.pumpWidget(
          getWidgetUT(
            artist: mockArtist,
            overrides: [
              settingProvider(
                AppSetting.artistPopularHidden,
              ).overrideWithValue(true),
            ],
          ),
        );
        await widgetTester.pump(Duration.zero);
        verifyNever(() => mockMediaServerClient.getTopSongs(any()));
        expect(find.text('Popular'), findsNothing);
        expect(find.text('Newest release'), findsNothing);
      },
    );

    testWidgets(
      '- list layout shows albums as rows with their year',
      (widgetTester) async {
        when(
          () => mockGetAlbums(contributingArtistIds: mockArtist.id),
        ).thenAnswer((_) async => mockAppearsOn.copyWith(items: const []));
        await widgetTester.pumpWidget(
          getWidgetUT(
            artist: mockArtist,
            overrides: [
              artistAlbumLayoutProvider.overrideWithValue(BrowseLayout.rows),
            ],
          ),
        );
        await widgetTester.pump(Duration.zero);
        await widgetTester.scrollUntilVisible(find.text('Albums'), 200);
        await widgetTester.pump();
        final albumUT = mockAlbums.items.first;
        final rowFinder = find.byType(ItemRowView);
        expect(find.byType(AlbumView), findsNothing);
        expect(
          find.descendant(of: rowFinder, matching: find.text(albumUT.name)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: rowFinder,
            matching: find.text(albumUT.productionYear.toString()),
          ),
          findsWidgets,
        );
      },
    );

    testWidgets(
      '- list rows show year, song count and length in the subtitle',
      (widgetTester) async {
        widgetTester.view
          ..physicalSize = const Size(400, 900)
          ..devicePixelRatio = 1;
        addTearDown(widgetTester.view.reset);
        const album = LibraryItem(
          id: 'album-1',
          name: 'Dummy',
          kind: ItemKind.album,
          productionYear: 1994,
          songCount: 11,
          duration: Duration(hours: 1, minutes: 12),
        );
        when(
          () => mockGetAlbums(artistIds: [mockArtist.id]),
        ).thenAnswer((_) async => mockAlbums.copyWith(items: [album]));
        when(
          () => mockGetAlbums(contributingArtistIds: mockArtist.id),
        ).thenAnswer((_) async => mockAppearsOn.copyWith(items: const []));
        await widgetTester.pumpWidget(
          getWidgetUT(
            artist: mockArtist,
            overrides: [
              artistAlbumLayoutProvider.overrideWithValue(BrowseLayout.rows),
            ],
          ),
        );
        await widgetTester.pump(Duration.zero);
        await widgetTester.scrollUntilVisible(find.text('Dummy'), 200);
        await widgetTester.pump();
        expect(find.text('1994 · 11 songs · 1 h 12 min'), findsOneWidget);
      },
    );

    testWidgets(
      '- list layout shows albums missing from the library as rows',
      (widgetTester) async {
        final key = (artistId: mockArtist.id, name: mockArtist.name);
        final missing = CatalogAlbum(
          source: 'catalog',
          id: 'catalog-1',
          title: 'Unowned EP',
          releaseType: CatalogReleaseType.ep,
          releaseDate: DateTime(2023, 11, 17),
        );
        await widgetTester.pumpWidget(
          getWidgetUT(
            artist: mockArtist,
            overrides: [
              artistAlbumLayoutProvider.overrideWithValue(BrowseLayout.rows),
              catalogSourcesProvider.overrideWithValue([MockCatalogSource()]),
              missingAlbumsProvider(key).overrideWith((_) async => [missing]),
              similarArtistsProvider(key).overrideWith((_) async => []),
            ],
          ),
        );
        await widgetTester.pump(Duration.zero);
        await widgetTester.scrollUntilVisible(find.text('Unowned EP'), 200);
        await widgetTester.pump();
        final row = find.byType(ItemRowView);
        expect(find.byType(CatalogAlbumCard), findsNothing);
        expect(
          find.descendant(of: row, matching: find.text('EP · 2023')),
          findsOneWidget,
        );
      },
    );

    for (final (label, size, stars) in [
      ('desktop', const Size(1400, 1000), false),
      ('mobile', const Size(400, 1600), false),
      ('mobile with ratings', const Size(400, 1600), true),
      ('a wide phone', const Size(560, 1600), false),
    ]) {
      testWidgets(
        '- expanding the biography keeps the artist name in place on $label',
        (widgetTester) async {
          widgetTester.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          addTearDown(widgetTester.view.reset);
          final bio = List.filled(40, 'Formed in a garage.').join(' ');
          final artist = mockArtist.copyWith(overview: bio);
          await widgetTester.pumpWidget(
            getWidgetUT(
              artist: artist,
              overrides: [ratingsEnabledProvider.overrideWith((_) => stars)],
            ),
          );
          await widgetTester.pump(Duration.zero);
          final title = find.descendant(
            of: find.byType(ArtistHeaderBody),
            matching: find.text(artist.name),
          );
          final collapsed = widgetTester.getTopLeft(title);
          final excerptTop = widgetTester.getTopLeft(find.text(bio)).dy;
          final avatarFinder = find.descendant(
            of: find.byType(ArtistHeaderBody),
            matching: find.byType(ClipOval),
          );
          if (label != 'desktop') {
            expect(
              widgetTester.getCenter(title).dy,
              closeTo(widgetTester.getCenter(avatarFinder).dy, 1),
            );
          }

          await widgetTester.tap(find.text('Read more'));
          await widgetTester.pump();

          expect(widgetTester.getTopLeft(title), collapsed);
          if (label == 'desktop') {
            expect(
              widgetTester.getTopLeft(find.byType(SelectableText)).dy,
              closeTo(excerptTop, 8),
            );
          } else {
            final head = find.descendant(
              of: find.byType(ArtistHeaderBody),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Text &&
                    (widget.data?.startsWith('Formed') ?? false),
              ),
            );
            final hasHead = head.evaluate().isNotEmpty;
            final rest = find.byType(SelectableText);
            final restText = widgetTester.widget<SelectableText>(rest).data!;
            final avatar = widgetTester.getRect(avatarFinder);
            final restRect = widgetTester.getRect(rest);

            expect(restRect.left, lessThan(avatar.right));
            expect(restRect.top, greaterThanOrEqualTo(avatar.bottom - 0.5));
            if (hasHead) {
              final headRect = widgetTester.getRect(head);
              expect(
                '${widgetTester.widget<Text>(head).data} $restText',
                bio,
              );
              expect(headRect.top, closeTo(excerptTop, 0.5));
              expect(headRect.left, greaterThan(avatar.right));
              expect(headRect.bottom, lessThanOrEqualTo(avatar.bottom));
              expect(restRect.top - headRect.bottom, lessThan(20));
            } else {
              expect(restText, bio);
              expect(
                restRect.top,
                closeTo(max(excerptTop, avatar.bottom), 0.5),
              );
            }
            expect(hasHead, label == 'a wide phone');
          }

          await widgetTester.tap(find.text('Read less'));
          await widgetTester.pump();

          expect(find.text('Read more'), findsOneWidget);
          expect(widgetTester.getTopLeft(title), collapsed);
        },
      );
    }

    testWidgets(
      '- shows the refreshed artist rating and saves a new one',
      (widgetTester) async {
        widgetTester.view
          ..physicalSize = const Size(1400, 1000)
          ..devicePixelRatio = 1;
        addTearDown(widgetTester.view.reset);
        when(
          () => mockMediaServerClient.getItem(
            mockArtist.id,
            kind: ItemKind.artist,
          ),
        ).thenAnswer(
          (_) async => mockArtist.copyWith(
            userData: const PlaybackUserData(rating: 2),
          ),
        );
        when(
          () => mockMediaServerClient.setRating(any(), any()),
        ).thenAnswer((_) async {});
        await widgetTester.pumpWidget(
          getWidgetUT(
            artist: mockArtist,
            overrides: [
              ratingsEnabledProvider.overrideWith((_) => true),
              isOfflineProvider.overrideWith((_) => false),
            ],
          ),
        );
        await widgetTester.pump(Duration.zero);
        final stars = find.descendant(
          of: find.byType(ArtistHeaderBody),
          matching: find.byType(RatingStars),
        );
        expect(widgetTester.widget<RatingStars>(stars).rating, 2);

        final rect = widgetTester.getRect(stars);
        await widgetTester.tapAt(
          Offset(rect.left + rect.width * 0.7, rect.center.dy),
        );
        await widgetTester.pump();

        verify(
          () => mockMediaServerClient.setRating(mockArtist.id, 4),
        ).called(1);
        expect(widgetTester.widget<RatingStars>(stars).rating, 4);
      },
    );
  });
}

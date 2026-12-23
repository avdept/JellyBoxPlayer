import 'package:faker_dart/faker_dart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final faker = Faker.instance;
  final mockSong = LibraryItem(
    id: faker.datatype.uuid(),
    name: faker.lorem.sentence(),
    userData: PlaybackUserData(
      position: Duration(milliseconds: faker.datatype.number(min: 1000)),
      playCount: faker.datatype.number(),
      isFavorite: faker.datatype.boolean(),
      played: faker.datatype.boolean(),
    ),
    kind: ItemKind.song,
    albumArtist: faker.name.fullName(),
    albumName: faker.lorem.sentence(),
    albumId: faker.datatype.uuid(),
  );
  const keys = SongRowViewKeys(
    downloadedIcon: Key('downloadedIcon'),
    downloadProgressIndicator: Key('downloadProgressIndicator'),
  );

  Widget getWidgetUT({
    required LibraryItem song,
    required int position,
    bool isPlaying = false,
    bool isDownloaded = false,
    DownloadTask? task,
  }) {
    return createTestApp(
      providerContainer: createProviderContainer(
        overrides: [
          songDownloadTaskProvider.overrideWith((_, _) => task),
          isSongDownloadedProvider.overrideWith((_, _) async => isDownloaded),
        ],
      ),
      home: Center(
        child: SongRowView(
          song: song,
          position: position,
          isPlaying: isPlaying,
          testKeys: keys,
        ),
      ),
    );
  }

  DownloadTask createDownloadTask({
    String? id,
    DownloadStatus status = DownloadStatus.pending,
    double progress = 0,
  }) {
    return DownloadTask(
        id: id ?? mockSong.id,
        name: faker.lorem.sentence(),
        url: faker.internet.url(),
        destination: '/downloads/${faker.lorem.word()}.mp3',
      )
      ..status.value = status
      ..progress.value = progress;
  }

  setUpAll(() {
    deviceId = faker.datatype.uuid();
  });

  group('SongRowView', () {
    testWidgets(
      '- displays song details',
      (widgetTester) async {
        final position = faker.datatype.number(min: 1);
        await widgetTester.pumpWidget(
          getWidgetUT(song: mockSong, position: position),
        );
        await widgetTester.pump(Duration.zero);
        expect(find.text(position.toString()), findsOneWidget);
        expect(find.text(mockSong.name), findsOneWidget);
        if (mockSong.albumArtist != null) {
          expect(find.text(mockSong.albumArtist!), findsOneWidget);
        }
        expect(find.byKey(keys.downloadedIcon), findsNothing);
        expect(find.byKey(keys.downloadProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      '- on a phone, the long-press menu rates the song',
      (widgetTester) async {
        widgetTester.view
          ..physicalSize = const Size(400, 900)
          ..devicePixelRatio = 1;
        addTearDown(widgetTester.view.reset);
        final rated = <int>[];
        await widgetTester.pumpWidget(
          createTestApp(
            providerContainer: createProviderContainer(
              overrides: [
                songDownloadTaskProvider.overrideWith((_, _) => null),
                isSongDownloadedProvider.overrideWith((_, _) async => false),
                ratingsEnabledProvider.overrideWithValue(true),
              ],
            ),
            home: Center(
              child: SongRowView(
                song: mockSong.copyWith(name: 'Song'),
                position: 1,
                testKeys: keys,
                onRatingChanged: (_, rating) => rated.add(rating),
                optionsBuilder: (context) => [
                  ContextMenuAction(
                    entry: ContextMenuEntry.play,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Play'),
                    run: () async {},
                  ),
                ],
              ),
            ),
          ),
        );
        await widgetTester.pump(Duration.zero);
        await widgetTester.longPress(find.text('Song'));
        await widgetTester.pumpAndSettle();
        expect(find.text('Rate'), findsOneWidget);

        final stars = widgetTester.getRect(find.byType(RatingStars).last);
        await widgetTester.tapAt(
          stars.centerLeft + Offset(stars.width * 0.7, 0),
        );
        await widgetTester.pump();
        expect(rated, [4]);
        expect(find.text('Play'), findsOneWidget);
      },
    );

    testWidgets(
      '- on desktop, the right-click menu rates the song',
      (widgetTester) async {
        widgetTester.view
          ..physicalSize = const Size(1400, 900)
          ..devicePixelRatio = 1;
        addTearDown(widgetTester.view.reset);
        final rated = <int>[];
        await widgetTester.pumpWidget(
          createTestApp(
            providerContainer: createProviderContainer(
              overrides: [
                songDownloadTaskProvider.overrideWith((_, _) => null),
                isSongDownloadedProvider.overrideWith((_, _) async => false),
                ratingsEnabledProvider.overrideWithValue(true),
              ],
            ),
            home: Center(
              child: SongRowView(
                song: mockSong.copyWith(name: 'Song'),
                position: 1,
                testKeys: keys,
                onRatingChanged: (_, rating) => rated.add(rating),
                optionsBuilder: (context) => [
                  ContextMenuAction(
                    entry: ContextMenuEntry.play,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Play'),
                    run: () async {},
                  ),
                ],
              ),
            ),
          ),
        );
        await widgetTester.pump(Duration.zero);
        await widgetTester.tap(
          find.text('Song'),
          buttons: kSecondaryMouseButton,
        );
        await widgetTester.pumpAndSettle();
        expect(find.text('Rate'), findsOneWidget);

        final stars = widgetTester.getRect(
          find.descendant(
            of: find.byType(ContextMenuRating),
            matching: find.byType(RatingStars),
          ),
        );
        await widgetTester.tapAt(
          stars.centerLeft + Offset(stars.width * 0.5, 0),
        );
        await widgetTester.pump();
        expect(rated, [3]);
      },
    );

    testWidgets(
      '- displays downloaded state',
      (widgetTester) async {
        await widgetTester.pumpWidget(
          getWidgetUT(song: mockSong, position: 1, isDownloaded: true),
        );
        await widgetTester.pump(Duration.zero);
        expect(find.byKey(keys.downloadedIcon), findsOneWidget);
        expect(find.byKey(keys.downloadProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      '- displays downloading progress indicator',
      (widgetTester) async {
        final progress = faker.datatype.float(max: 1);
        final mockTask = createDownloadTask(
          status: DownloadStatus.downloading,
          progress: progress,
        );
        await widgetTester.pumpWidget(
          getWidgetUT(song: mockSong, position: 1, task: mockTask),
        );
        await widgetTester.pump(Duration.zero);
        final downloadProgressFinder = find.byKey(
          keys.downloadProgressIndicator,
        );
        expect(downloadProgressFinder, findsOneWidget);
        expect(
          widgetTester.widget<ProgressIndicator>(downloadProgressFinder).value,
          equals(progress),
        );
        expect(find.byKey(keys.downloadedIcon), findsNothing);
      },
    );
  });
}

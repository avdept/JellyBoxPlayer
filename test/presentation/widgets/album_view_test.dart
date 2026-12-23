import 'package:faker_dart/faker_dart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:mocktail/mocktail.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';

class _MockClient extends Mock implements MediaServerClient {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final faker = Faker.instance;
  final mockAlbum = LibraryItem(
    id: faker.datatype.uuid(),
    name: faker.lorem.sentence(),
    kind: ItemKind.album,
    albumArtist: faker.name.fullName(),
  );

  Widget getWidgetUT({
    Future<void> Function(LibraryItem)? onPlayPressed,
    void Function(LibraryItem)? onTap,
  }) {
    return createTestApp(
      providerContainer: createProviderContainer(),
      home: Center(
        child: SizedBox(
          width: 200,
          height: 260,
          child: AlbumView(
            album: mockAlbum,
            onTap: onTap,
            onPlayPressed: onPlayPressed,
          ),
        ),
      ),
    );
  }

  testWidgets('on a phone, the long-press menu rates the album', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = _MockClient();
    when(() => client.setRating(any(), any())).thenAnswer((_) async {});
    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(
          overrides: [
            ratingsEnabledProvider.overrideWithValue(true),
            mediaServerClientProvider.overrideWithValue(client),
          ],
        ),
        home: Center(
          child: SizedBox(
            width: 200,
            height: 260,
            child: AlbumView(
              album: mockAlbum,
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
      ),
    );
    await tester.pump(Duration.zero);
    await tester.longPress(find.byType(AlbumView));
    await tester.pumpAndSettle();

    final stars = tester.getRect(find.byType(RatingStars));
    await tester.tapAt(stars.centerLeft + Offset(stars.width * 0.7, 0));
    await tester.pump();
    verify(() => client.setRating(mockAlbum.id, 4)).called(1);

    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    await tester.longPress(find.byType(AlbumView));
    await tester.pumpAndSettle();
    expect(
      tester.widget<RatingStars>(find.byType(RatingStars)).rating,
      4,
    );
  });

  double playButtonOpacity(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(
          of: find.byType(MaterialButton),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  double playButtonScale(WidgetTester tester) => tester
      .widget<AnimatedScale>(
        find.descendant(
          of: find.byType(CirclePlayButton),
          matching: find.byType(AnimatedScale),
        ),
      )
      .scale;

  double cardScale(WidgetTester tester) => tester
      .widget<AnimatedScale>(
        find
            .descendant(
              of: find.byType(AlbumView),
              matching: find.byType(AnimatedScale),
            )
            .first,
      )
      .scale;

  Future<TestGesture> hoverOverCard(WidgetTester tester) async {
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.byType(AlbumView)));
    await tester.pumpAndSettle();
    return gesture;
  }

  group('AlbumView', () {
    testWidgets(
      '- has no play button when onPlayPressed is not set',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        expect(find.byType(MaterialButton), findsNothing);
      },
    );

    testWidgets(
      '- keeps the play button hidden until the card is hovered',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT(onPlayPressed: (_) async {}));
        await widgetTester.pump(Duration.zero);
        expect(playButtonOpacity(widgetTester), 0);

        await hoverOverCard(widgetTester);
        expect(playButtonOpacity(widgetTester), 1);
      },
    );

    testWidgets(
      '- zooms the play button while it is hovered itself',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT(onPlayPressed: (_) async {}));
        await widgetTester.pump(Duration.zero);

        final gesture = await hoverOverCard(widgetTester);
        expect(playButtonScale(widgetTester), 1);

        await gesture.moveTo(
          widgetTester.getCenter(find.byIcon(Icons.play_arrow_outlined)),
        );
        await widgetTester.pumpAndSettle();
        expect(playButtonScale(widgetTester), greaterThan(1));

        await gesture.moveTo(widgetTester.getTopLeft(find.byType(AlbumView)));
        await widgetTester.pumpAndSettle();
        expect(playButtonScale(widgetTester), 1);
      },
    );

    testWidgets(
      '- reports the album on play press without triggering onTap',
      (widgetTester) async {
        final played = <LibraryItem>[];
        var tapCounter = 0;
        await widgetTester.pumpWidget(
          getWidgetUT(
            onPlayPressed: (album) async => played.add(album),
            onTap: (_) => tapCounter++,
          ),
        );
        await widgetTester.pump(Duration.zero);
        await hoverOverCard(widgetTester);

        await widgetTester.tap(find.byIcon(Icons.play_arrow_outlined));
        await widgetTester.pumpAndSettle();

        expect(played, [mockAlbum]);
        expect(tapCounter, 0);
      },
    );
  });

  group('AlbumView hover zoom', () {
    testWidgets('- zooms the card slightly while hovered', (tester) async {
      await tester.pumpWidget(getWidgetUT(onPlayPressed: (_) async {}));
      expect(cardScale(tester), 1.0);

      final gesture = await hoverOverCard(tester);
      expect(cardScale(tester), greaterThan(1.0));
      expect(cardScale(tester), lessThan(1.1));

      await gesture.moveTo(const Offset(-100, -100));
      await tester.pumpAndSettle();
      expect(cardScale(tester), 1.0);
    });

    testWidgets('- zooms even without a play handler', (tester) async {
      await tester.pumpWidget(getWidgetUT());
      expect(cardScale(tester), 1.0);

      await hoverOverCard(tester);

      expect(cardScale(tester), greaterThan(1.0));
    });
  });
}

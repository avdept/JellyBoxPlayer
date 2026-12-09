import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/tv/widgets/tv_design_scale.dart';

typedef _Layout = ({
  Size laidOut,
  Size reported,
  double pixelRatio,
  Rect painted,
});

void main() {
  Future<_Layout> layOut(WidgetTester tester, Size screen) async {
    tester.view
      ..physicalSize = screen
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late Size laidOut;
    late Size reported;
    late double pixelRatio;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TvDesignScale(
            child: LayoutBuilder(
              builder: (context, constraints) {
                laidOut = constraints.biggest;
                reported = MediaQuery.sizeOf(context);
                pixelRatio = MediaQuery.devicePixelRatioOf(context);
                return const ColoredBox(
                  key: Key('content'),
                  color: Colors.red,
                );
              },
            ),
          ),
        ),
      ),
    );
    return (
      laidOut: laidOut,
      reported: reported,
      pixelRatio: pixelRatio,
      painted: tester.getRect(find.byKey(const Key('content'))),
    );
  }

  testWidgets('a 1080p screen lays out at the 960x540 design size', (
    tester,
  ) async {
    final layout = await layOut(tester, const Size(1920, 1080));

    expect(layout.laidOut, const Size(960, 540));
    expect(layout.reported, const Size(960, 540));
    expect(layout.pixelRatio, 2);
    expect(layout.painted, const Rect.fromLTWH(0, 0, 1920, 1080));
  });

  testWidgets('a wider window keeps the height and fills the width', (
    tester,
  ) async {
    final layout = await layOut(tester, const Size(1440, 1000));

    expect(layout.laidOut.width, closeTo(960, 0.01));
    expect(layout.laidOut.height, closeTo(666.67, 0.01));
    expect(layout.painted, const Rect.fromLTWH(0, 0, 1440, 1000));
  });

  testWidgets('the Android TV box size is left alone', (tester) async {
    final layout = await layOut(tester, const Size(960, 540));

    expect(layout.laidOut, const Size(960, 540));
    expect(layout.pixelRatio, 1);
    expect(layout.painted, const Rect.fromLTWH(0, 0, 960, 540));
  });
}

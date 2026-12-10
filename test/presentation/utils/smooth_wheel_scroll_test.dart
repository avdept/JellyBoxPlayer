import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/utils/smooth_wheel_scroll.dart';

void main() {
  group('SmoothWheelScroll', () {
    late List<PointerScrollEvent> dispatched;
    late List<FrameCallback> frames;
    late SmoothWheelScroll smooth;
    var now = Duration.zero;

    setUp(() {
      dispatched = [];
      frames = [];
      now = Duration.zero;
      smooth = SmoothWheelScroll(
        dispatch: (event) => dispatched.add(event as PointerScrollEvent),
        scheduleFrame: frames.add,
      );
    });

    void runFrames() {
      while (frames.isNotEmpty) {
        now += const Duration(milliseconds: 16);
        frames.removeAt(0)(now);
      }
    }

    PointerScrollEvent wheel(double dy) => PointerScrollEvent(
      position: const Offset(10, 20),
      scrollDelta: Offset(0, dy),
    );

    Offset total() =>
        dispatched.fold(Offset.zero, (sum, event) => sum + event.scrollDelta);

    test('- spreads one wheel tick over several frames', () {
      smooth.add(wheel(100));
      runFrames();

      expect(dispatched.length, greaterThan(3));
      expect(dispatched.first.scrollDelta.dy, lessThan(20));
      expect(total().dy, closeTo(100, 1e-9));
      expect(now, lessThanOrEqualTo(const Duration(milliseconds: 800)));
      expect(dispatched.every((e) => e.position == const Offset(10, 20)), true);
    });

    for (final (pace, framesPerNotch) in [('fast', 3), ('normal', 9)]) {
      test('- keeps a steady speed while the wheel turns at a $pace pace', () {
        for (var notch = 0; notch < 12; notch++) {
          smooth.add(wheel(53));
          for (var f = 0; f < framesPerNotch && frames.isNotEmpty; f++) {
            frames.removeAt(0)(now += const Duration(milliseconds: 16));
          }
        }
        final cruising = dispatched
            .skip(25)
            .take(4 * framesPerNotch)
            .map((event) => event.scrollDelta.dy);

        expect(cruising.reduce(max) / cruising.reduce(min), lessThan(1.6));
      });
    }

    test('- adds quick ticks together', () {
      smooth.add(wheel(100));
      frames.removeAt(0)(now += const Duration(milliseconds: 16));
      smooth.add(wheel(100));
      runFrames();

      expect(total().dy, closeTo(200, 1e-9));
    });

    test('- drops what is left when the direction reverses', () {
      smooth.add(wheel(100));
      frames.removeAt(0)(now += const Duration(milliseconds: 16));
      final first = total().dy;
      smooth.add(wheel(-60));
      runFrames();

      expect(total().dy, closeTo(first - 60, 1e-9));
    });

    test('- only treats mouse scroll signals as wheel input', () {
      expect(
        SmoothWheelScroll.isWheel(
          const ui.PointerData(
            signalKind: ui.PointerSignalKind.scroll,
            kind: ui.PointerDeviceKind.mouse,
          ),
        ),
        true,
      );
      expect(
        SmoothWheelScroll.isWheel(
          const ui.PointerData(
            change: ui.PointerChange.panZoomUpdate,
            kind: ui.PointerDeviceKind.trackpad,
          ),
        ),
        false,
      );
      expect(
        SmoothWheelScroll.isWheel(
          const ui.PointerData(
            change: ui.PointerChange.hover,
            kind: ui.PointerDeviceKind.mouse,
          ),
        ),
        false,
      );
    });

    testWidgets('- scrolls a list gradually to the full distance', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ListView.builder(
            controller: controller,
            itemCount: 100,
            itemBuilder: (_, i) => SizedBox(height: 50, child: Text('$i')),
          ),
        ),
      );
      SmoothWheelScroll(
        dispatch: tester.binding.handlePointerEvent,
        scheduleFrame: (callback) {
          SchedulerBinding.instance
            ..scheduleFrameCallback(callback)
            ..scheduleFrame();
        },
      ).add(
        PointerScrollEvent(
          position: tester.getCenter(find.byType(ListView)),
          scrollDelta: const Offset(0, 120),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
      final early = controller.offset;
      await tester.pumpAndSettle();

      expect(early, greaterThan(0));
      expect(early, lessThan(120));
      expect(controller.offset, closeTo(120, 1e-6));
    });
  });
}

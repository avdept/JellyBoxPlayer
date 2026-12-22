import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/tv/widgets/tv_focusable.dart';
import 'package:jplayer/src/presentation/tv/widgets/tv_text_field.dart';

void main() {
  testWidgets('keys typed while editing reach the text input', (tester) async {
    final controller = TextEditingController();
    final field = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(field.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: TvTextField(controller: controller, focusNode: field),
        ),
      ),
    );
    field.requestFocus();
    await tester.pump();

    for (final key in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.numpadEnter,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.select,
    ]) {
      expect(await tester.sendKeyDownEvent(key), isFalse, reason: '$key');
      await tester.sendKeyUpEvent(key);
    }
  });

  testWidgets('select still fires on the focused wrapper itself', (
    tester,
  ) async {
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: TvFocusable(
          autofocus: true,
          onSelect: () => selected++,
          builder: (_, _) => const SizedBox(width: 10, height: 10),
        ),
      ),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.select);

    expect(selected, 1);
  });
}

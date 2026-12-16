import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

Widget dismissOnEscape(BuildContext context, Widget child) =>
    _DismissOnEscape(child: child);

class _DismissOnEscape extends StatefulWidget {
  const _DismissOnEscape({required this.child});

  final Widget child;

  @override
  State<_DismissOnEscape> createState() => _DismissOnEscapeState();
}

class _DismissOnEscapeState extends State<_DismissOnEscape> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !mounted ||
        ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    Navigator.of(context).pop();
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

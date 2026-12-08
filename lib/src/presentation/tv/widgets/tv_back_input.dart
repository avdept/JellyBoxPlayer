import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class TvBackInput extends StatefulWidget {
  const TvBackInput({required this.onBack, required this.child, super.key});

  final VoidCallback onBack;
  final Widget child;

  static final Set<LogicalKeyboardKey> backKeys = {
    LogicalKeyboardKey.escape,
    LogicalKeyboardKey.goBack,
    LogicalKeyboardKey.browserBack,
  };

  static const int backButtons =
      kSecondaryMouseButton | kMiddleMouseButton | kBackMouseButton;

  @override
  State<TvBackInput> createState() => _TvBackInputState();
}

class _TvBackInputState extends State<TvBackInput> {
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
    if (!TvBackInput.backKeys.contains(event.logicalKey)) return false;
    if (event is KeyDownEvent) widget.onBack();
    return true;
  }

  void _onPointerDown(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    if (event.buttons & TvBackInput.backButtons != 0) widget.onBack();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _onPointerDown,
    child: widget.child,
  );
}

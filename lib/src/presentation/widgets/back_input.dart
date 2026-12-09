import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class BackInput extends StatefulWidget {
  const BackInput({
    required this.onBack,
    required this.child,
    this.keys = const {},
    this.buttons = desktopButtons,
    super.key,
  });

  final VoidCallback onBack;
  final Set<LogicalKeyboardKey> keys;
  final int buttons;
  final Widget child;

  static final Set<LogicalKeyboardKey> tvKeys = {
    LogicalKeyboardKey.escape,
    LogicalKeyboardKey.goBack,
    LogicalKeyboardKey.browserBack,
  };

  static const int desktopButtons = kBackMouseButton;

  static const int tvButtons =
      kSecondaryMouseButton | kMiddleMouseButton | kBackMouseButton;

  @override
  State<BackInput> createState() => _BackInputState();
}

class _BackInputState extends State<BackInput> {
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
    if (!widget.keys.contains(event.logicalKey)) return false;
    if (event is KeyDownEvent) widget.onBack();
    return true;
  }

  void _onPointerDown(PointerDownEvent event) {
    if (event.kind != PointerDeviceKind.mouse) return;
    if (event.buttons & widget.buttons != 0) widget.onBack();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _onPointerDown,
    child: widget.child,
  );
}

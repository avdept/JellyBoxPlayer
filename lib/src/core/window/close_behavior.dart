import 'dart:async';
import 'dart:io' show File, Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/close_action.dart';
import 'package:path/path.dart' as p;
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

class CloseBehavior with WindowListener, TrayListener {
  CloseBehavior({required this.quit});

  final Future<void> Function() quit;

  CloseAction? _action;
  var _trayShown = false;

  static const _showKey = 'show';
  static const _quitKey = 'quit';

  static bool get supported =>
      !kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS);

  static bool preventsClose(CloseAction action) =>
      Platform.isLinux || action != CloseAction.close;

  void start(CloseAction action) {
    windowManager.addListener(this);
    trayManager.addListener(this);
    if (!Platform.isMacOS) HardwareKeyboard.instance.addHandler(_onKey);
    unawaited(apply(action));
  }

  void dispose() {
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    if (!Platform.isMacOS) HardwareKeyboard.instance.removeHandler(_onKey);
  }

  Future<void> apply(CloseAction action) async {
    if (action == _action) return;
    _action = action;
    try {
      await windowManager.setPreventClose(preventsClose(action));
      await _setTray(visible: action == CloseAction.hideToTray);
    } on Object catch (error) {
      debugPrint('[CloseBehavior] apply $action failed: $error');
    }
  }

  @override
  void onWindowClose() {
    final action = _action ?? CloseAction.close;
    if (!preventsClose(action)) return;
    switch (action) {
      case CloseAction.hide || CloseAction.hideToTray:
        unawaited(windowManager.hide());
      case CloseAction.minimize:
        unawaited(windowManager.minimize());
      case CloseAction.close:
        unawaited(quit());
    }
  }

  @override
  void onTrayIconMouseDown() {
    if (Platform.isMacOS) {
      unawaited(trayManager.popUpContextMenu());
    } else {
      unawaited(showWindow());
    }
  }

  @override
  void onTrayIconRightMouseDown() {
    unawaited(trayManager.popUpContextMenu());
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case _showKey:
        unawaited(showWindow());
      case _quitKey:
        unawaited(quit());
    }
  }

  static Future<void> showWindow() async {
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.keyQ ||
        !HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isAltPressed ||
        HardwareKeyboard.instance.isShiftPressed) {
      return false;
    }
    unawaited(quit());
    return true;
  }

  Future<void> _setTray({required bool visible}) async {
    if (visible == _trayShown) return;
    _trayShown = visible;
    if (!visible) {
      await trayManager.destroy();
      return;
    }
    await trayManager.setIcon(_iconPath);
    if (!Platform.isLinux) await trayManager.setToolTip('JellyBox');
    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(key: _showKey, label: S.current.showJellybox),
          MenuItem.separator(),
          MenuItem(key: _quitKey, label: S.current.quitJellybox),
        ],
      ),
    );
  }

  static String get _iconPath {
    if (Platform.isWindows) return 'assets/tray/tray.ico';
    if (Platform.isMacOS) return 'assets/tray/tray.png';
    if (Platform.environment.containsKey('FLATPAK_ID')) {
      return 'com.prodigytech.jellybox';
    }
    return p.join(
      File(Platform.resolvedExecutable).parent.path,
      'data',
      'flutter_assets',
      'assets',
      'tray',
      'tray.png',
    );
  }
}

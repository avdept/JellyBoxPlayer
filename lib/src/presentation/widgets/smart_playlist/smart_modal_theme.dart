import 'package:flutter/material.dart';

class SmartModalTheme extends StatelessWidget {
  const SmartModalTheme({required this.child, super.key});

  final Widget child;

  static final WidgetStateProperty<MouseCursor?> _cursor =
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        textButtonTheme: TextButtonThemeData(
          style: (theme.textButtonTheme.style ?? const ButtonStyle()).copyWith(
            mouseCursor: _cursor,
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: (theme.iconButtonTheme.style ?? const ButtonStyle()).copyWith(
            mouseCursor: _cursor,
          ),
        ),
        listTileTheme: theme.listTileTheme.copyWith(mouseCursor: _cursor),
      ),
      child: child,
    );
  }
}

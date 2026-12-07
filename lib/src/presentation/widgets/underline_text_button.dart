import 'package:flutter/material.dart';

class UnderlineTextButton extends StatefulWidget {
  const UnderlineTextButton({
    required this.label,
    required this.onPressed,
    this.fontSize = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  @override
  State<UnderlineTextButton> createState() => _UnderlineTextButtonState();
}

class _UnderlineTextButtonState extends State<UnderlineTextButton> {
  static const _duration = Duration(milliseconds: 180);

  var _hovered = false;
  var _pressed = false;

  void _setHovered(bool hovered) {
    if (hovered != _hovered) setState(() => _hovered = hovered);
  }

  void _setPressed(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimary;
    final enabled = widget.onPressed != null;
    final active = enabled && _hovered;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: Padding(
          padding: widget.padding,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: AnimatedDefaultTextStyle(
                  duration: _duration,
                  style: DefaultTextStyle.of(context).style.merge(
                    TextStyle(
                      fontSize: widget.fontSize,
                      height: 1.1,
                      fontWeight: enabled && _pressed
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: enabled ? color : color.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(widget.label, textAlign: TextAlign.center),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Center(
                  child: AnimatedFractionallySizedBox(
                    duration: _duration,
                    curve: Curves.easeOut,
                    widthFactor: active ? 1 : 0,
                    child: Container(height: 1.5, color: color),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

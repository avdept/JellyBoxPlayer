import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';

class AppCheckbox extends StatefulWidget {
  const AppCheckbox({
    required this.value,
    required this.onChanged,
    this.label,
    this.expand = false,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;
  final bool expand;
  final EdgeInsetsGeometry padding;

  @override
  State<AppCheckbox> createState() => _AppCheckboxState();
}

class _AppCheckboxState extends State<AppCheckbox> {
  var _hovered = false;
  var _focused = false;

  bool get _enabled => widget.onChanged != null;

  void _toggle() => widget.onChanged?.call(!widget.value);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    final active = _enabled && (_hovered || _focused);
    final value = widget.value;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: value
            ? (active
                  ? Color.lerp(colors.primary, Colors.white, 0.2)
                  : colors.primary)
            : (active
                  ? colors.text.withValues(alpha: 0.08)
                  : Colors.transparent),
        borderRadius: BorderRadius.circular(3),
        border: value
            ? null
            : Border.all(
                width: 2,
                color: active ? colors.text : colors.secondaryText,
              ),
      ),
      child: value
          ? Icon(Icons.check, size: 14, color: colors.onPrimaryFill)
          : null,
    );
    final label = widget.label;
    final content = Opacity(
      opacity: _enabled ? 1 : 0.4,
      child: label == null
          ? Padding(padding: const EdgeInsets.all(3), child: box)
          : Row(
              mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
              children: [
                Padding(padding: const EdgeInsets.all(3), child: box),
                const SizedBox(width: 8),
                Flexible(child: label),
              ],
            ),
    );
    return Semantics(
      checked: value,
      enabled: _enabled,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (on) => setState(() => _hovered = on),
        onShowFocusHighlight: (on) => setState(() => _focused = on),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _enabled ? _toggle : null,
          child: Padding(padding: widget.padding, child: content),
        ),
      ),
    );
  }
}

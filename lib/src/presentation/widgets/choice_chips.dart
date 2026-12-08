import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/widgets/app_chip.dart';

class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.layout,
    super.key,
  });

  final List<T> values;
  final T selected;
  final Widget Function(T value) label;
  final ValueChanged<T> onSelected;
  final Widget Function(List<Widget> chips)? layout;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final value in values)
        AppChip(
          label: label(value),
          selected: value == selected,
          onPressed: () => onSelected(value),
        ),
    ];
    return layout?.call(chips) ??
        Wrap(spacing: 6, runSpacing: 6, children: chips);
  }
}

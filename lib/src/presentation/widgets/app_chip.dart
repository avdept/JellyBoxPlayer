import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/device_type.dart';

class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.avatar,
    super.key,
  });

  final Widget label;
  final VoidCallback? onPressed;
  final bool selected;
  final Widget? avatar;

  static const OutlinedBorder shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(8)),
  );

  static Color? color(BuildContext context, {required bool selected}) {
    final chipTheme = Theme.of(context).chipTheme;
    return selected ? chipTheme.selectedColor : chipTheme.backgroundColor;
  }

  static Color labelColor(BuildContext context, {required bool selected}) =>
      selected
      ? AppColors.from(context).onAccent
      : Theme.of(context).colorScheme.onPrimary;

  static TextStyle labelStyle(BuildContext context, {required bool selected}) {
    final mobile = DeviceType.fromScreenSize(
      MediaQuery.sizeOf(context),
    ).isMobile;
    return TextStyle(
      fontSize: mobile ? 14 : 16,
      fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
      color: labelColor(context, selected: selected),
    );
  }

  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: avatar,
    label: label,
    labelStyle: labelStyle(context, selected: selected),
    shape: shape,
    backgroundColor: color(context, selected: selected),
    onPressed: onPressed,
  );
}

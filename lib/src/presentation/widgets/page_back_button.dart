import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

class PageBackButton extends StatelessWidget {
  const PageBackButton({this.onPressed, super.key});

  final VoidCallback? onPressed;

  static Widget? ifCanPop(BuildContext context) =>
      canPop(context) ? const PageBackButton() : null;

  static bool canPop(BuildContext context) =>
      ModalRoute.of(context)?.impliesAppBarDismissal ?? false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    return HoverIconButton(
      icon: const BackButtonIcon(),
      onPressed: onPressed ?? () => Navigator.maybePop(context),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      color: colors.onPrimaryFill,
      hoverColor: colors.onPrimaryFill,
      style: IconButton.styleFrom(
        backgroundColor: colors.primary,
        fixedSize: const Size.square(36),
        minimumSize: const Size.square(36),
        padding: EdgeInsets.zero,
        shape: const CircleBorder(),
      ),
    );
  }
}

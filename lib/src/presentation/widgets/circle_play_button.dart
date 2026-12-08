import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';

class CirclePlayButton extends StatefulWidget {
  const CirclePlayButton({
    required this.size,
    this.onPressed,
    this.isLoading = false,
    this.isPlaying = false,
    super.key,
  });

  final double size;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isPlaying;

  @override
  State<CirclePlayButton> createState() => _CirclePlayButtonState();
}

class _CirclePlayButtonState extends State<CirclePlayButton> {
  var _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final size = widget.size;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.15 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: SizedBox.square(
          dimension: size,
          child: MaterialButton(
            onPressed: widget.isLoading ? null : widget.onPressed,
            mouseCursor: WidgetStateMouseCursor.clickable,
            color: AppColors.from(context).accent,
            disabledColor: AppColors.from(context).accent,
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
            elevation: _isHovered ? 8 : 4,
            child: widget.isLoading
                ? SizedBox.square(
                    dimension: size * 0.4,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.from(context).onAccent,
                    ),
                  )
                : Icon(
                    widget.isPlaying ? Icons.pause : Icons.play_arrow_outlined,
                    size: size * 0.65,
                    color: AppColors.from(context).onAccent,
                  ),
          ),
        ),
      ),
    );
  }
}

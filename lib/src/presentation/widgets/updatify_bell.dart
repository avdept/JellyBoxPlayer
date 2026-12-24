import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/presentation/themes/color_scheme_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/hover_zoom.dart';
import 'package:updatify_flutter/updatify_flutter.dart';

class UpdatifyBell extends ConsumerWidget {
  const UpdatifyBell({
    required this.isDesktop,
    this.iconSize = 28,
    super.key,
  });

  final bool isDesktop;
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = ref.watch(accentColorProvider);
    return HoverZoom(
      builder: (context, hovered) => IconTheme.merge(
        data: IconThemeData(size: iconSize),
        child: IconButtonTheme(
          data: IconButtonThemeData(
            style: IconButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size.square(40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: hovered ? accent : null,
              overlayColor: Colors.transparent,
            ),
          ),
          child: ReleaseNotesTrigger(
            isDesktop: isDesktop,
            builder: (context, icon, onPressed) =>
                IconButton(onPressed: onPressed, icon: icon),
          ),
        ),
      ),
    );
  }
}

class ReleaseNotesTrigger extends StatelessWidget {
  const ReleaseNotesTrigger({
    required this.isDesktop,
    required this.builder,
    super.key,
  });

  final bool isDesktop;
  final Widget Function(
    BuildContext context,
    Widget icon,
    VoidCallback onPressed,
  )
  builder;

  @override
  Widget build(BuildContext context) => UpdatifyTrigger(
    projectId: updatifyProjectId,
    audiences: updatifyAudiences,
    popupType: isDesktop
        ? UpdatifyPopupType.modal
        : UpdatifyPopupType.bottomSheet,
    backgroundColor: AppColors.from(context).surface,
    title: S.of(context).whatsNew,
    borderRadius: BorderRadius.circular(8),
    width: isDesktop ? MediaQuery.sizeOf(context).width / 2 : double.infinity,
    builder: (context, hasNewUpdates, openUpdates) => builder(
      context,
      Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_outlined),
          if (hasNewUpdates)
            const Positioned(
              top: -1,
              right: -1,
              child: SizedBox.square(
                dimension: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: PingColor.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
      openUpdates,
    ),
  );
}

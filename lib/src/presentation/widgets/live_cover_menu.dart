import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/animated_cover_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';

List<ContextMenuAction> liveCoverActions(WidgetRef ref, Uri url) {
  final hidden = ref.read(animatedCoverHiddenProvider(url));
  return [
    ContextMenuAction(
      entry: ContextMenuEntry.liveCover,
      icon: Icon(
        hidden
            ? Icons.motion_photos_on_outlined
            : Icons.motion_photos_off_outlined,
      ),
      label: Text(
        hidden ? S.current.showLiveCover : S.current.hideLiveCover,
      ),
      run: () => ref.read(hiddenAnimatedCoversProvider.notifier).toggle(url),
    ),
  ];
}

void showLiveCoverMenu(
  BuildContext context,
  WidgetRef ref,
  Uri url, {
  required Offset position,
  required bool longPress,
}) {
  final actions = liveCoverActions(ref, url);
  final isDesktop = DeviceType.fromScreenSize(
    MediaQuery.sizeOf(context),
  ).isDesktop;
  if (longPress && !isDesktop) {
    showLongPressContextMenuSheet(context, actions: actions).ignore();
  } else {
    showContextMenu(context, position: position, actions: actions);
  }
}

class LiveCoverMenuRegion extends ConsumerWidget {
  const LiveCoverMenuRegion({
    required this.url,
    required this.child,
    super.key,
  });

  final Uri? url;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = this.url;
    if (url == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPressStart: (details) => showLiveCoverMenu(
        context,
        ref,
        url,
        position: details.globalPosition,
        longPress: true,
      ),
      onSecondaryTapUp: (details) => showLiveCoverMenu(
        context,
        ref,
        url,
        position: details.globalPosition,
        longPress: false,
      ),
      child: child,
    );
  }
}

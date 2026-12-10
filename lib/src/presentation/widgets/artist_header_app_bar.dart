import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/utils/device_type.dart';
import 'package:jplayer/src/presentation/widgets/floating_panels.dart';
import 'package:jplayer/src/presentation/widgets/page_back_button.dart';
import 'package:jplayer/src/presentation/widgets/scroll_title_fade.dart';

({PreferredSizeWidget? navigationBar, Widget? sliver}) artistHeaderBars(
  BuildContext context, {
  required ScrollController controller,
  required ValueListenable<double> fade,
  required String name,
  required ImageProvider image,
  Color? barColor,
  Widget? trailing,
}) => FloatingPanels.enabled(context)
    ? (
        navigationBar: ArtistFloatingBar(
          fade: fade,
          name: name,
          titleImage: image,
          trailing: trailing,
        ),
        sliver: null,
      )
    : (
        navigationBar: null,
        sliver: ArtistHeaderAppBar(
          controller: controller,
          fade: fade,
          name: name,
          titleImage: image,
          barColor: barColor,
          trailing: trailing,
        ),
      );

class ArtistHeaderAppBar extends StatelessWidget {
  const ArtistHeaderAppBar({
    required this.controller,
    required this.fade,
    required this.name,
    required this.titleImage,
    this.barColor,
    this.trailing,
    super.key,
  });

  final ScrollController controller;
  final ValueListenable<double> fade;
  final String name;
  final ImageProvider titleImage;
  final Color? barColor;
  final Widget? trailing;

  static double heightOf(BuildContext context) =>
      kToolbarHeight +
      (FloatingPanels.enabled(context) ? FloatingPanels.margin : 0);

  double _barOpacity({required bool withTitle}) => withTitle
      ? fade.value
      : controller.hasClients
      ? (controller.offset / ScrollFadingPanel.fadeDistance).clamp(0.0, 1.0)
      : 0;

  Widget _hardBar(ThemeData theme, {required bool withTitle}) =>
      ListenableBuilder(
        listenable: withTitle ? fade : controller,
        builder: (context, _) {
          final opacity = _barOpacity(withTitle: withTitle);
          return ClipRect(
            child: BackdropFilter(
              enabled: opacity > 0,
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: ColoredBox(
                color: (barColor ?? theme.scaffoldBackgroundColor).withValues(
                  alpha: 0.9 * opacity,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mobile = DeviceType.fromScreenSize(
      MediaQuery.sizeOf(context),
    ).isMobile;
    return SliverAppBar(
      centerTitle: true,
      title: FadingNavTitle(
        opacity: fade,
        child: _ArtistTitle(name: name, image: titleImage),
      ),
      leading: PageBackButton.canPop(context)
          ? const Center(child: PageBackButton())
          : null,
      actions: [
        if (trailing case final trailing?)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Center(
              child: FadingNavAction(fade: fade, child: trailing),
            ),
          ),
      ],
      automaticallyImplyLeading: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      flexibleSpace: _hardBar(theme, withTitle: mobile),
    );
  }
}

class ArtistFloatingBar extends StatelessWidget implements PreferredSizeWidget {
  const ArtistFloatingBar({
    required this.fade,
    required this.name,
    required this.titleImage,
    this.trailing,
    super.key,
  });

  final ValueListenable<double> fade;
  final String name;
  final ImageProvider titleImage;
  final Widget? trailing;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Row(
      children: [
        SizedBox(
          width: 36,
          child: PageBackButton.ifCanPop(context),
        ),
        Expanded(
          child: Center(
            child: FadingNavTitle(
              opacity: fade,
              child: _ArtistTitle(name: name, image: titleImage),
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: switch (trailing) {
            final trailing? => FadingNavAction(fade: fade, child: trailing),
            null => null,
          },
        ),
      ],
    ),
  );
}

class _ArtistTitle extends StatelessWidget {
  const _ArtistTitle({required this.name, required this.image});

  final String name;
  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClipOval(
        child: Image(image: image, width: 32, height: 32, fit: BoxFit.cover),
      ),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    ],
  );
}

class ArtistHeaderBody extends StatelessWidget {
  const ArtistHeaderBody({
    required this.image,
    required this.panel,
    required this.headerHeight,
    required this.horizontalPadding,
    required this.isMobile,
    this.visibleHeight,
    super.key,
  });

  static const avatarSize = 120.0;
  static const avatarTop = 32.0;
  static const titleRowHeight = 48.0;
  static const _mobileLeft = 20.0;
  static const _mobileTop = 4.0;
  static const _mobilePanelPadding = 16.0;
  static const _mobileBottomPadding = 8.0;

  final Widget image;
  final Widget panel;
  final double headerHeight;
  final double horizontalPadding;
  final bool isMobile;
  final double? visibleHeight;

  static double mobileAvatarSize(double width, double height) => min(
    (width - _mobileLeft) / 4,
    height - _mobileTop - _mobileBottomPadding,
  );

  static double mobilePanelWidth(
    BuildContext context, {
    required double width,
    required double headerHeight,
  }) =>
      width -
      _mobileLeft -
      mobileAvatarSize(width, _boxHeight(context, headerHeight)) -
      2 * _mobilePanelPadding;

  static ({double top, double bottom}) mobileAvatarSpan(
    BuildContext context, {
    required double width,
    required double headerHeight,
  }) {
    final size = mobileAvatarSize(width, _boxHeight(context, headerHeight));
    final bottom = headerHeight - _mobileBottomPadding;
    return (top: bottom - size, bottom: bottom);
  }

  static double _boxHeight(BuildContext context, double headerHeight) =>
      headerHeight - ArtistHeaderAppBar.heightOf(context);

  @override
  Widget build(BuildContext context) {
    final height = _boxHeight(context, headerHeight);
    if (!isMobile) {
      return SliverToBoxAdapter(
        child: SizedBox(height: height, child: _desktop()),
      );
    }
    final content = LayoutBuilder(
      builder: (context, constraints) => _mobile(constraints.maxWidth, height),
    );
    return SliverToBoxAdapter(
      child: switch (visibleHeight) {
        null => content,
        final visible => SizedBox(
          height: visible,
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minHeight: 0,
            maxHeight: double.infinity,
            child: content,
          ),
        ),
      },
    );
  }

  Widget _mobile(double width, double height) {
    final avatar = mobileAvatarSize(width, height);
    return Padding(
      padding: EdgeInsets.only(
        left: _mobileLeft,
        top: height - _mobileBottomPadding - avatar,
        bottom: _mobileBottomPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(dimension: avatar, child: image),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: _mobilePanelPadding,
                right: _mobilePanelPadding,
                top: max(0, (avatar - titleRowHeight) / 2),
              ),
              child: panel,
            ),
          ),
        ],
      ),
    );
  }

  Widget _desktop() => Padding(
    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: avatarTop),
        SizedBox.square(dimension: avatarSize, child: image),
        const Spacer(),
        panel,
        const SizedBox(height: 8),
      ],
    ),
  );
}

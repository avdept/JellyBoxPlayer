import 'dart:async';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/window/mac_title_bar.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/shell_host.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/dev_tools_provider.dart';
import 'package:updatify_flutter/updatify_flutter.dart';
import 'package:window_manager/window_manager.dart' show kWindowCaptionHeight;

class MainPage extends ConsumerWidget {
  const MainPage({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const _browseBranch = 1;

  static Future<void> _showChangelog(BuildContext context) {
    final backgroundColor = AppColors.from(context).surface;
    final borderRadius = BorderRadius.circular(8);
    if (DeviceType.fromScreenSize(MediaQuery.sizeOf(context)).isDesktop) {
      return showUpdatifyDialog(
        context,
        projectId: updatifyProjectId,
        audiences: updatifyAudiences,
        backgroundColor: backgroundColor,
        title: S.of(context).whatsNew,
        borderRadius: borderRadius,
        width: MediaQuery.sizeOf(context).width / 2,
      );
    }
    return showUpdatifyBottomSheet(
      context,
      projectId: updatifyProjectId,
      audiences: updatifyAudiences,
      backgroundColor: backgroundColor,
      title: S.of(context).whatsNew,
      borderRadius: borderRadius,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShellHost(
    shell: shell,
    staleOnScopeChange: const {_browseBranch},
    showChangelog: _showChangelog,
    onSelect: (index) {
      ref.read(lyricsVisibleProvider.notifier).state = false;
      if (index == _browseBranch) {
        ref.read(browseTabSelectedProvider.notifier).state++;
      }
    },
    builder: (context, chrome) => _ClassicShell(chrome: chrome),
  );
}

class _ClassicShell extends ConsumerStatefulWidget {
  const _ClassicShell({required this.chrome});

  final ShellChrome chrome;

  @override
  ConsumerState<_ClassicShell> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<_ClassicShell> {
  late ThemeData _theme;
  late DeviceType _device;

  Set<(IconData, String)> get _menuItems => {
    (Icons.home_outlined, S.of(context).home),
    (JPlayer.play_circle_outlined, S.of(context).browse),
    (JPlayer.settings, S.of(context).settings),
    (JPlayer.download, S.of(context).downloads),
  };

  Widget _collapseButton(bool collapsed) {
    return RailTooltip(
      message: collapsed
          ? S.of(context).expandSidebar
          : S.of(context).collapseSidebar,
      child: IconButton(
        onPressed: () => ref
            .read(appSettingsProvider.notifier)
            .toggle(AppSetting.sidebarCollapsed),
        icon: const Icon(Icons.menu),
        color: _theme.colorScheme.onPrimary,
      ),
    );
  }

  static const _supportBranch = 4;

  Widget _supportButton(bool collapsed) {
    final selected = widget.chrome.currentIndex == _supportBranch;
    final button = RailItemButton(
      onPressed: () => _navigateToItem(_supportBranch),
      icon: const Icon(Icons.help_outline),
      label: Text(S.of(context).support),
      foregroundColor: selected
          ? _theme.colorScheme.primary
          : _theme.colorScheme.onPrimary,
      backgroundColor: selected ? AppColors.from(context).indicator : null,
      fontSize: 16,
      horizontalPadding: 30,
    );

    return RailTooltip(
      message: S.of(context).support,
      enabled: collapsed,
      child: button,
    );
  }

  Widget _offlineModeButton(bool collapsed) {
    final offline = ref.watch(manualOfflineProvider);
    final button = RailItemButton(
      onPressed: () => ref
          .read(appSettingsProvider.notifier)
          .toggle(AppSetting.manualOffline),
      icon: Icon(offline ? Icons.wifi_off : Icons.wifi),
      label: Text(S.of(context).offlineMode),
      foregroundColor: offline
          ? _theme.colorScheme.primary
          : _theme.colorScheme.onPrimary,
      fontSize: 16,
      horizontalPadding: 30,
    );

    return RailTooltip(
      message: offline
          ? S.of(context).leaveOfflineMode
          : S.of(context).goOffline,
      enabled: collapsed,
      child: button,
    );
  }

  Widget _releaseNotesButton(bool collapsed) => RailTooltip(
    message: S.of(context).releaseNotes,
    enabled: collapsed,
    child: ReleaseNotesTrigger(
      isDesktop: true,
      builder: (context, icon, onPressed) => RailItemButton(
        onPressed: onPressed,
        icon: icon,
        label: Text(S.of(context).releaseNotes),
        foregroundColor: _theme.colorScheme.onPrimary,
        fontSize: 16,
        horizontalPadding: 30,
      ),
    ),
  );

  Widget _switchUserButton(bool collapsed) {
    final button = RailItemButton(
      onPressed: () => context.go(Routes.profiles.path),
      icon: const ActiveProfileAvatar(size: 24),
      label: Text(S.of(context).switchUser),
      foregroundColor: _theme.colorScheme.onPrimary,
      fontSize: 16,
      horizontalPadding: 30,
    );

    return RailTooltip(
      message: S.of(context).switchUser,
      enabled: collapsed,
      child: button,
    );
  }

  Widget _devButton(bool collapsed) {
    final button = RailItemButton(
      onPressed: () =>
          _pushOnce(Routes.devQueues, const DevQueuesDestination()),
      icon: const Icon(Icons.bug_report_outlined),
      label: const Text('Dev'),
      foregroundColor: _theme.colorScheme.onPrimary,
      fontSize: 16,
      horizontalPadding: 30,
    );

    return RailTooltip(
      message: 'Saved queues (debug)',
      enabled: collapsed,
      child: button,
    );
  }

  Widget _logoutButton(bool collapsed) {
    final button = RailItemButton(
      onPressed: ref.read(authProvider.notifier).logout,
      icon: const Icon(JPlayer.log_out),
      label: Text(S.of(context).logOut),
      foregroundColor: _theme.colorScheme.onPrimary,
      fontSize: 16,
      horizontalPadding: 30,
    );

    return RailTooltip(
      message: S.of(context).logOut,
      enabled: collapsed,
      child: button,
    );
  }

  void _pushOnce(Routes route, Destination destination) {
    final location = GoRouter.of(context).state.matchedLocation;
    if (location.endsWith('/${route.path}')) return;
    context.open(destination);
  }

  void _navigateToItem(int index) => widget.chrome.onSelect(index);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  double _floatingPlayerHeight = 0;

  void _onFloatingPlayerSize(Size size) {
    if (!mounted || size.height == _floatingPlayerHeight) return;
    setState(() => _floatingPlayerHeight = size.height);
  }

  Widget _floatingBody({
    required Widget rail,
    required Widget? banner,
    required bool fullWidth,
    required bool translucent,
    required bool collapsed,
    required Widget Function(BuildContext) pageArea,
  }) {
    const margin = FloatingPanels.margin;
    final hasPlayer = _floatingPlayerHeight > 0;
    final captionInset = showsDesktopTitleBar && banner == null
        ? kWindowCaptionHeight
        : 0.0;
    final panels = FloatingPanels(
      radius: ref.watch(panelRadiusProvider),
      shadow: AppColors.from(context).isLight
          ? ref.watch(panelShadowProvider)
          : PanelShadow.none,
      contentInsets: fullWidth
          ? EdgeInsets.only(
              left:
                  (collapsed
                      ? CustomNavigationRail.defaultCollapsedWidth
                      : CustomNavigationRail.defaultWidth) +
                  margin * 2,
              bottom: hasPlayer ? _floatingPlayerHeight + margin * 2 : 0,
            )
          : EdgeInsets.zero,
      translucent: translucent,
      overlay: fullWidth,
      child: CustomMultiChildLayout(
        delegate: _FloatingLayout(fullWidth: fullWidth, top: captionInset),
        children: [
          LayoutId(
            id: _FloatingSlot.page,
            child: Builder(
              builder: (context) {
                final mediaQuery = MediaQuery.of(context);
                return MediaQuery(
                  data: mediaQuery.copyWith(
                    padding: mediaQuery.padding.copyWith(
                      top: mediaQuery.padding.top + captionInset,
                    ),
                  ),
                  child: Builder(builder: pageArea),
                );
              },
            ),
          ),
          LayoutId(
            id: _FloatingSlot.player,
            child: FloatingPanel(
              clip: false,
              visible: hasPlayer,
              child: SizeReporter(
                onSize: _onFloatingPlayerSize,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BottomPlayer(),
                    PlayingElsewhereStrip(),
                  ],
                ),
              ),
            ),
          ),
          LayoutId(
            id: _FloatingSlot.rail,
            child: FloatingPanel(child: rail),
          ),
        ],
      ),
    );
    if (banner == null) return panels;
    final mediaQuery = MediaQuery.of(context);
    return Column(
      children: [
        MediaQuery(
          data: mediaQuery.copyWith(
            padding: mediaQuery.padding.copyWith(
              top:
                  mediaQuery.padding.top +
                  (showsDesktopTitleBar ? kWindowCaptionHeight : 0),
            ),
          ),
          child: banner,
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: panels,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.chrome.currentIndex;
    final notice = widget.chrome.notice;
    final hasBanner = notice != null;
    final sidebarCollapsed = ref.watch(
      settingProvider(AppSetting.sidebarCollapsed),
    );

    final panelStyle = ref.watch(panelStyleProvider);
    final floating = _device.isDesktop && panelStyle.isFloating;
    final panelsTranslucent =
        panelStyle != PanelStyle.infiniteFloating ||
        ref.watch(settingProvider(AppSetting.panelTranslucent));
    MacTitleBar.sync(
      floating ? MacTitleBarLayout.floating : MacTitleBarLayout.standard,
    );

    final rail = CustomNavigationRail(
      backgroundColor: floating
          ? FloatingPanels.fill(context, translucent: panelsTranslucent)
          : null,
      padding: const EdgeInsets.symmetric(
        vertical: 30,
        horizontal: 20,
      ),
      collapsed: sidebarCollapsed,
      header: floating
          ? const RailSlot(
              child: LibrarySelectorButton(
                size: 28,
                showName: true,
                collapsible: true,
              ),
            )
          : null,
      selectedItemColor: _theme.colorScheme.primary,
      unselectedItemColor: _theme.colorScheme.onPrimary,
      selectedFontSize: 16,
      unselectedFontSize: 16,
      leading: Row(
        children: [
          const CollapsibleLabel(
            alignment: Alignment.centerLeft,
            slide: 0,
            child: Text(
              'JellyBox',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),
          _collapseButton(sidebarCollapsed),
        ],
      ),
      secondary: ref.watch(settingProvider(AppSetting.pinsEnabled))
          ? const PinnedItemsRailBox()
          : null,
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ref.watch(devToolsEnabledProvider)) _devButton(sidebarCollapsed),
          if (floating) ...[
            if (ref.watch(settingProvider(AppSetting.offlineModeToggle)))
              _offlineModeButton(sidebarCollapsed),
            _releaseNotesButton(sidebarCollapsed),
          ],
          if (ref.watch(settingProvider(AppSetting.multiUser)))
            _switchUserButton(sidebarCollapsed),
          _supportButton(sidebarCollapsed),
          _logoutButton(sidebarCollapsed),
        ],
      ),
      selectedIndex: currentIndex < _menuItems.length ? currentIndex : null,
      onDestinationSelected: _navigateToItem,
      destinations: List.generate(
        _menuItems.length,
        (index) => NavigationRailDestination(
          icon: Icon(_menuItems.elementAt(index).$1),
          label: Text(_menuItems.elementAt(index).$2),
          indicatorColor: AppColors.from(context).indicator,
          padding: const EdgeInsets.symmetric(
            vertical: 20,
            horizontal: 10,
          ),
        ),
      ),
    );

    final banner = switch (notice) {
      OfflineShellNotice() => const OfflineBanner(),
      ManualOfflineShellNotice() => const ManualOfflineBanner(),
      PluginShellNotice(:final notice) => PluginNoticeBanner(notice: notice),
      UpdateShellNotice(:final update) => UpdateBanner(update: update),
      null => null,
    };

    Widget pageArea(BuildContext context) => MediaQuery.removePadding(
      context: context,
      removeTop: hasBanner,
      child: Stack(
        children: [
          widget.chrome.body,
          if (_device.isDesktop)
            const Positioned.fill(
              child: FloatingInset(bottom: true, child: LyricsOverlay()),
            ),
        ],
      ),
    );

    final captionHeight = showsDesktopTitleBar ? kWindowCaptionHeight : 0.0;
    final railExtent = !_device.isDesktop || floating
        ? 0.0
        : sidebarCollapsed
        ? CustomNavigationRail.defaultCollapsedWidth
        : CustomNavigationRail.defaultWidth;
    final body = floating
        ? _floatingBody(
            rail: rail,
            banner: banner,
            fullWidth: panelStyle == PanelStyle.infiniteFloating,
            translucent: panelsTranslucent,
            collapsed: sidebarCollapsed,
            pageArea: pageArea,
          )
        : Row(
            children: [
              Visibility(visible: _device.isDesktop, child: rail),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: captionHeight),
                  child: Column(
                    children: [
                      ?banner,
                      Expanded(child: Builder(builder: pageArea)),
                      const BottomPlayer(),
                      const PlayingElsewhereStrip(),
                    ],
                  ),
                ),
              ),
            ],
          );

    final scaffold = Scaffold(
      body: Stack(
        children: [
          body,
          if (_device.isDesktop)
            Positioned.fill(top: captionHeight, child: const QueueSidebar()),
          if (showsDesktopTitleBar)
            AnimatedPositioned(
              duration: railCollapseDuration,
              curve: railWidthCurve,
              top: 0,
              left: railExtent,
              right: 0,
              child: const DesktopTitleBar(),
            ),
        ],
      ),
      bottomNavigationBar: Visibility(
        visible: !_device.isDesktop,
        child: CupertinoTabBar(
          activeColor: _theme.colorScheme.primary,
          inactiveColor: _theme.colorScheme.onPrimary,
          iconSize: _device.isMobile ? 28 : 24,
          height: _device.isMobile ? 56 : 50,
          currentIndex: min(currentIndex, _menuItems.length - 1),
          onTap: _navigateToItem,
          items: List.generate(
            _menuItems.length,
            (index) => BottomNavigationBarItem(
              icon: Icon(_menuItems.elementAt(index).$1),
              label: _menuItems.elementAt(index).$2,
            ),
          ),
        ),
      ),
    );

    if (_device.isMobile) return scaffold;

    final content = Stack(
      children: [
        scaffold,
        const Positioned.fill(child: StudioMode()),
      ],
    );

    return WindowResizeFrame(child: content);
  }
}

enum _FloatingSlot { page, player, rail }

class _FloatingLayout extends MultiChildLayoutDelegate {
  _FloatingLayout({required this.fullWidth, required this.top});

  final bool fullWidth;
  final double top;

  @override
  void performLayout(Size size) {
    const margin = FloatingPanels.margin;
    final railHeight = max<double>(0, size.height - top - margin * 2);
    final rail = layoutChild(
      _FloatingSlot.rail,
      BoxConstraints(
        maxWidth: size.width,
        minHeight: railHeight,
        maxHeight: railHeight,
      ),
    );
    positionChild(_FloatingSlot.rail, Offset(margin, top + margin));

    final left = rail.width + margin * 2;
    final player = layoutChild(
      _FloatingSlot.player,
      BoxConstraints.tightFor(width: max(0, size.width - left - margin)),
    );
    final bottom = player.height > 0 ? player.height + margin * 2 : 0.0;
    positionChild(
      _FloatingSlot.player,
      Offset(left, size.height - bottom + (player.height > 0 ? margin : 0)),
    );

    if (fullWidth) {
      layoutChild(_FloatingSlot.page, BoxConstraints.tight(size));
      positionChild(_FloatingSlot.page, Offset.zero);
    } else {
      layoutChild(
        _FloatingSlot.page,
        BoxConstraints.tight(
          Size(max(0, size.width - left), max(0, size.height - bottom)),
        ),
      );
      positionChild(_FloatingSlot.page, Offset(left, 0));
    }
  }

  @override
  bool shouldRelayout(_FloatingLayout oldDelegate) =>
      fullWidth != oldDelegate.fullWidth || top != oldDelegate.top;
}

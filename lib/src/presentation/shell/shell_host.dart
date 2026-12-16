import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/core/updates/release_checker.dart';
import 'package:jplayer/src/data/backend/remote_access.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';
import 'package:updatify_flutter/updatify_flutter.dart';

sealed class ShellNotice {
  const ShellNotice();
}

final class OfflineShellNotice extends ShellNotice {
  const OfflineShellNotice();
}

final class ManualOfflineShellNotice extends ShellNotice {
  const ManualOfflineShellNotice();
}

final class PluginShellNotice extends ShellNotice {
  const PluginShellNotice(this.notice);

  final PluginNotice notice;
}

final class UpdateShellNotice extends ShellNotice {
  const UpdateShellNotice(this.update);

  final AvailableUpdate update;
}

typedef ShellChrome = ({
  ShellNotice? notice,
  Widget body,
  int currentIndex,
  ValueChanged<int> onSelect,
});

class ShellHost extends ConsumerStatefulWidget {
  const ShellHost({
    required this.shell,
    required this.builder,
    this.homeBranch = 0,
    this.staleOnScopeChange = const {},
    this.onSelect,
    this.showChangelog,
    super.key,
  });

  final StatefulNavigationShell shell;
  final Widget Function(BuildContext context, ShellChrome chrome) builder;
  final int homeBranch;
  final Set<int> staleOnScopeChange;
  final ValueChanged<int>? onSelect;
  final Future<void> Function(BuildContext context)? showChangelog;

  @override
  ConsumerState<ShellHost> createState() => _ShellHostState();
}

class _ShellHostState extends ConsumerState<ShellHost> {
  late final AppLifecycleListener _lifecycle;
  bool _reviewRequesting = false;
  bool _changelogPending = true;
  String? _libraryScope;
  final _staleBranches = <int>{};

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _requestReviewIfDue);
    _libraryScope = ref.read(libraryScopeProvider);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_maybeShowChangelog()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _select(int index) {
    widget.onSelect?.call(index);
    final stale = _staleBranches.remove(index);
    widget.shell.goBranch(
      index,
      initialLocation: stale || index == widget.shell.currentIndex,
    );
  }

  void _onLibraryScopeChanged(String? scope) {
    if (scope == null) return;
    final previous = _libraryScope;
    _libraryScope = scope;
    if (previous == null || previous == scope) return;
    ref.read(searchProvider.notifier).state = null;
    _staleBranches.addAll(widget.staleOnScopeChange);
    widget.shell.goBranch(widget.homeBranch, initialLocation: true);
  }

  Future<void> _maybeShowChangelog() async {
    final show = widget.showChangelog;
    try {
      if (show == null || !mounted) return;
      final shouldShow = await shouldAutoShowUpdatify(
        updatifyProjectId,
        audiences: updatifyAudiences,
      );
      if (!shouldShow) return;
      if (!mounted) return;
      await show(context);
    } on Object {
      return;
    } finally {
      _changelogPending = false;
      if (mounted) _requestReviewIfDue();
    }
  }

  void _requestReviewIfDue() {
    if (ref.read(reviewPromptProvider)) unawaited(_requestReview());
  }

  Future<void> _requestReview() async {
    if (_reviewRequesting || _changelogPending) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _reviewRequesting = true;
    final review = InAppReview.instance;
    try {
      if (!await review.isAvailable()) return;
      if (!mounted ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      await ref.read(reviewPromptProvider.notifier).markPrompted();
      await review.requestReview();
    } on PlatformException {
      return;
    } finally {
      _reviewRequesting = false;
    }
  }

  ShellNotice? _notice() {
    if (ref.watch(isOfflineProvider)) return const OfflineShellNotice();
    if (ref.watch(manualOfflineProvider)) {
      return const ManualOfflineShellNotice();
    }
    final plugin = ref.watch(visiblePluginNoticeProvider);
    if (plugin != null) return PluginShellNotice(plugin);
    final update = ref.watch(visibleUpdateProvider);
    if (update != null) return UpdateShellNotice(update);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen<bool>(reviewPromptProvider, (_, due) {
        if (due) unawaited(_requestReview());
      })
      ..listen(
        libraryScopeProvider,
        (_, scope) => _onLibraryScopeChanged(scope),
      );
    return widget.builder(context, (
      notice: _notice(),
      body: widget.shell,
      currentIndex: widget.shell.currentIndex,
      onSelect: _select,
    ));
  }
}

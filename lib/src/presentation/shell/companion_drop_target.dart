import 'dart:async';
import 'dart:typed_data';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/companion_import_provider.dart';
import 'package:jplayer/src/domain/providers/companion_provider.dart';
import 'package:jplayer/src/presentation/shell/companion_import.dart';

class CompanionDropTarget extends ConsumerStatefulWidget {
  const CompanionDropTarget({
    required this.child,
    required this.dialogContext,
    required this.ui,
    super.key,
  });

  final Widget child;
  final BuildContext? Function() dialogContext;
  final CompanionUi ui;

  @override
  ConsumerState<CompanionDropTarget> createState() =>
      _CompanionDropTargetState();
}

class _CompanionDropTargetState extends ConsumerState<CompanionDropTarget> {
  StateController<bool> get _dragging =>
      ref.read(companionDraggingProvider.notifier);

  StateController<PendingDrop?> get _pending =>
      ref.read(pendingCompanionDropProvider.notifier);

  var _askingToSetUp = false;
  var _openImportWhenFree = false;

  Future<void> _dropped(DropDoneDetails details) async {
    _dragging.state = false;
    final paths = [for (final f in details.files) f.path];
    final bookmarks = [
      for (final f in details.files)
        if (f.extraAppleBookmark case final b? when b.isNotEmpty) b,
    ];
    if (paths.isEmpty) return;
    if (!ref.read(companionPairedProvider)) {
      _pending.state = PendingDrop(paths: paths, bookmarks: bookmarks);
      final context = widget.dialogContext();
      if (_askingToSetUp || context == null || !context.mounted) return;
      _askingToSetUp = true;
      try {
        if (!await widget.ui.askToSetUp(context)) _pending.state = null;
      } finally {
        _askingToSetUp = false;
      }
      return;
    }
    await _startAccess(bookmarks);
    final context = widget.dialogContext();
    if (context == null || !context.mounted) return;
    if (!await queuePathsForCompanion(ref, paths)) return;
    if (context.mounted) await widget.ui.showImport(context);
  }

  Future<void> _startAccess(List<Uint8List> bookmarks) async {
    for (final b in bookmarks) {
      await DesktopDrop.instance.startAccessingSecurityScopedResource(
        bookmark: b,
      );
    }
  }

  Future<void> _resume() async {
    final drop = _pending.state;
    if (drop == null) return;
    _pending.state = null;
    await _startAccess(drop.bookmarks);
    if (!mounted || !await queuePathsForCompanion(ref, drop.paths)) return;
    if (ref.read(companionPairDialogOpenProvider)) {
      _openImportWhenFree = true;
    } else {
      _openImport();
    }
  }

  void _openImport() {
    _openImportWhenFree = false;
    final context = widget.dialogContext();
    if (context != null && context.mounted) {
      unawaited(widget.ui.showImport(context));
    }
  }

  void _pairingEnded(CompanionState? before, CompanionState after) {
    if (after.isPaired) {
      unawaited(_resume());
      return;
    }
    final backedOut =
        before?.status == CompanionStatus.pairing &&
        after.status == CompanionStatus.unpaired &&
        !ref.read(companionPairDialogOpenProvider);
    if (backedOut) _pending.state = null;
  }

  void _pairDialogChanged(bool? before, bool open) {
    if (open) return;
    if (_openImportWhenFree) {
      _openImport();
      return;
    }
    final status = ref.read(companionProvider).status;
    if (status != CompanionStatus.paired && status != CompanionStatus.pairing) {
      _pending.state = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(companionProvider, _pairingEnded)
      ..listen(companionPairDialogOpenProvider, _pairDialogChanged);
    final overlay =
        ref.watch(companionDraggingProvider) &&
        !ref.watch(companionPanelOpenProvider);
    return DropTarget(
      onDragEntered: (_) => _dragging.state = true,
      onDragExited: (_) => _dragging.state = false,
      onDragDone: (details) => unawaited(_dropped(details)),
      child: Stack(
        children: [
          widget.child,
          if (overlay)
            Positioned.fill(
              child: IgnorePointer(child: widget.ui.dropOverlay),
            ),
        ],
      ),
    );
  }
}

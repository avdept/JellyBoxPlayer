import 'dart:async';
import 'dart:typed_data';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/companion_import_provider.dart';
import 'package:jplayer/src/domain/providers/companion_provider.dart';
import 'package:jplayer/src/presentation/widgets/companion_import_panel.dart';
import 'package:jplayer/src/presentation/widgets/companion_settings.dart';

class CompanionDropTarget extends ConsumerStatefulWidget {
  const CompanionDropTarget({
    required this.child,
    required this.dialogContext,
    super.key,
  });

  final Widget child;
  final BuildContext? Function() dialogContext;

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
        if (!await showCompanionNotSetUp(context)) _pending.state = null;
      } finally {
        _askingToSetUp = false;
      }
      return;
    }
    await _startAccess(bookmarks);
    final context = widget.dialogContext();
    if (context == null || !context.mounted) return;
    await sendPathsToCompanion(context, ref, paths);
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
      unawaited(showCompanionImport(context));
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
            const Positioned.fill(
              child: IgnorePointer(child: _DropOverlay()),
            ),
        ],
      ),
    );
  }
}

class _DropOverlay extends StatelessWidget {
  const _DropOverlay();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.primary, width: 2),
            color: theme.colorScheme.surface.withValues(alpha: 0.9),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Icon(
                Icons.library_add_outlined,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              Text(
                S.of(context).dropToAddToLibrary,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

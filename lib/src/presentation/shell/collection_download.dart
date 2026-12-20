import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/download_badge_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

typedef CollectionDownloadLook = ({
  String label,
  VoidCallback? onPressed,
  double? progress,
  bool downloaded,
  bool busy,
});

class CollectionDownload extends ConsumerStatefulWidget {
  const CollectionDownload({
    required this.item,
    required this.songs,
    required this.confirmRemove,
    required this.notifier,
    required this.builder,
    this.canDownload = true,
    super.key,
  });

  final LibraryItem item;
  final Future<List<LibraryItem>> Function() songs;
  final Future<bool?> Function(BuildContext context, LibraryItem item)
  confirmRemove;
  final void Function(String message) Function(BuildContext context) notifier;
  final Widget Function(BuildContext context, CollectionDownloadLook look)
  builder;
  final bool canDownload;

  @override
  ConsumerState<CollectionDownload> createState() => _CollectionDownloadState();
}

class _CollectionDownloadState extends ConsumerState<CollectionDownload> {
  var _preparing = false;

  LibraryItem get item => widget.item;

  bool get _isAlbum => item.kind == ItemKind.album;

  @override
  Widget build(BuildContext context) {
    final badge = ref.watch(downloadBadgeProvider((item.kind, item.id)));
    if (badge == null &&
        (!widget.canDownload || ref.watch(isOfflineProvider))) {
      return const SizedBox.shrink();
    }
    final busy = _preparing || badge == DownloadBadge.downloading;
    return widget.builder(context, (
      label: busy
          ? S.of(context).stopDownload
          : badge == null
          ? S.of(context).download
          : S.of(context).removeDownload,
      onPressed: busy
          ? (_preparing ? null : _delete)
          : (badge == null ? _download : _remove),
      progress: busy && !_preparing
          ? ref.watch(downloadProgressProvider(item.id))
          : null,
      downloaded: badge != null && !busy,
      busy: busy,
    ));
  }

  Future<void> _download() async {
    final say = widget.notifier(context);
    setState(() => _preparing = true);
    final List<LibraryItem> list;
    try {
      list = await widget.songs();
    } on Object {
      if (mounted) {
        setState(() => _preparing = false);
        say(S.current.notAvailableOffline);
      }
      return;
    }
    if (list.isEmpty) {
      if (mounted) {
        setState(() => _preparing = false);
        say(S.current.nothingToDownload);
      }
      return;
    }
    final manager = ref.read(downloadManagerProvider);
    final download = _isAlbum
        ? manager.downloadAlbum(item, list)
        : manager.downloadPlaylist(item, list);
    if (mounted) setState(() => _preparing = false);
    await download;
  }

  Future<void> _remove() async {
    final say = widget.notifier(context);
    final confirmed = await widget.confirmRemove(context, item);
    if (confirmed != true || !mounted) return;
    await _delete();
    if (mounted) {
      say(
        _isAlbum
            ? S.current.successfullyDeletedAlbum
            : S.current.successfullyDeletedPlaylist,
      );
    }
  }

  Future<void> _delete() {
    final manager = ref.read(downloadManagerProvider);
    return _isAlbum
        ? manager.deleteAlbum(item.id)
        : manager.deletePlaylist(item.id);
  }
}

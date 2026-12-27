import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/core/companion/companion_client.dart';
import 'package:jplayer/src/core/companion/companion_files.dart';
import 'package:jplayer/src/core/companion/companion_models.dart';
import 'package:jplayer/src/domain/providers/companion_import_provider.dart';
import 'package:path/path.dart' as p;

bool get companionUsesDrop =>
    Platform.isLinux || Platform.isMacOS || Platform.isWindows;

bool get companionCanPickOnDesktop =>
    Platform.isLinux ||
    Platform.isWindows ||
    (Platform.isMacOS && kDirectDownloadBuild);

final companionPanelOpenProvider = StateProvider<bool>((ref) => false);

final companionDraggingProvider = StateProvider<bool>((ref) => false);

class CompanionUi {
  const CompanionUi({
    required this.showImport,
    required this.askToSetUp,
    required this.dropOverlay,
  });

  final Future<void> Function(BuildContext context) showImport;
  final Future<bool> Function(BuildContext context) askToSetUp;
  final Widget dropOverlay;
}

Future<void> openCompanionImport(
  BuildContext context,
  Future<void> Function() show,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final open = container.read(companionPanelOpenProvider.notifier);
  if (open.state) return;
  container.read(companionImportProvider.notifier).clearFinished();
  open.state = true;
  try {
    await show();
  } finally {
    open.state = false;
  }
}

Future<void> openCompanionPairing(
  BuildContext context,
  Future<void> Function() show,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final open = container.read(companionPairDialogOpenProvider.notifier)
    ..state = true;
  try {
    await show();
  } finally {
    open.state = false;
  }
}

Future<bool> queuePathsForCompanion(WidgetRef ref, List<String> paths) =>
    _queuePaths(ref.read(companionImportProvider.notifier), paths);

Future<bool> _queuePaths(
  CompanionImportNotifier importer,
  List<String> paths,
) async {
  final items = await collectPaths(paths);
  if (items.isEmpty) return false;
  final title = paths.length == 1
      ? p.basename(paths.single)
      : S.current.itemsCount(paths.length);
  unawaited(importer.send(items, title: title));
  return true;
}

Future<bool> queuePickedFilesForCompanion(WidgetRef ref) async {
  final importer = ref.read(companionImportProvider.notifier);
  final picked = await FilePicker.pickFiles();
  if (picked.isEmpty) return false;
  final items = <UploadItem>[];
  for (final f in picked) {
    final length = f.lengthSync() ?? await f.length();
    if (length == null || isJunkPath(f.name)) continue;
    final file = f.xFile;
    items.add(
      UploadItem(
        relativePath: f.name,
        length: length,
        read: file.openRead,
      ),
    );
  }
  if (items.isEmpty) return false;
  final title = items.length == 1
      ? items.single.relativePath
      : S.current.filesCount(items.length);
  unawaited(importer.send(items, title: title));
  return true;
}

Future<bool> queuePickedFolderForCompanion(WidgetRef ref) async {
  final importer = ref.read(companionImportProvider.notifier);
  final dir = await FilePicker.pickDirectory();
  if (dir == null || dir.scheme != 'file') return false;
  return _queuePaths(importer, [dir.toFilePath()]);
}

bool companionBatchCanDismiss(UploadBatch batch, CompanionJob? job) =>
    batch.status != UploadBatchStatus.uploading &&
    batch.status != UploadBatchStatus.starting &&
    (job == null || job.finished || job.albums.every((a) => !a.busy));

String companionAlbumDetails(CompanionAlbum album) => [
  if (album.artist.isNotEmpty) album.artist,
  if (album.year.isNotEmpty) album.year,
  if (album.trackCount == 1) S.current.tracksCount(1),
  if (album.trackCount > 1) S.current.tracksCount(album.trackCount),
].join(' · ');

String companionIgnoredLabel(int count) =>
    count == 1 ? S.current.filesNotUsed(1) : S.current.filesNotUsed(count);

String companionMatchLabel(CompanionMatch match) => switch (match) {
  CompanionMatch.exact => S.current.foundOnMusicBrainz,
  CompanionMatch.check => S.current.possibleMusicBrainzMatch,
  CompanionMatch.pending => S.current.lookingItUpOnMusicBrainz,
  CompanionMatch.none ||
  CompanionMatch.error => S.current.notFoundOnMusicBrainz,
};

String companionAlbumStateLabel(String state) => switch (state) {
  CompanionAlbumState.queued => S.current.waiting,
  CompanionAlbumState.processing => S.current.converting,
  CompanionAlbumState.placing => S.current.copyingIntoLibrary,
  _ => '',
};

String companionSizeLabel(int bytes) => switch (bytes) {
  < 1024 * 1024 => '${(bytes / 1024).toStringAsFixed(0)} KB',
  < 1024 * 1024 * 1024 => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB',
  _ => '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB',
};

import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

Future<bool> queuePathsForCompanion(WidgetRef ref, List<String> paths) async {
  final items = await collectPaths(paths);
  if (items.isEmpty) return false;
  final title = paths.length == 1
      ? p.basename(paths.single)
      : '${paths.length} items';
  unawaited(
    ref.read(companionImportProvider.notifier).send(items, title: title),
  );
  return true;
}

Future<bool> queuePickedFilesForCompanion(WidgetRef ref) async {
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
      : '${items.length} files';
  unawaited(
    ref.read(companionImportProvider.notifier).send(items, title: title),
  );
  return true;
}

Future<bool> queuePickedFolderForCompanion(WidgetRef ref) async {
  final dir = await FilePicker.pickDirectory();
  if (dir == null || dir.scheme != 'file') return false;
  return queuePathsForCompanion(ref, [dir.toFilePath()]);
}

bool companionBatchCanDismiss(UploadBatch batch, CompanionJob? job) =>
    batch.status != UploadBatchStatus.uploading &&
    batch.status != UploadBatchStatus.starting &&
    (job == null || job.finished || job.albums.every((a) => !a.busy));

String companionAlbumDetails(CompanionAlbum album) => [
  if (album.artist.isNotEmpty) album.artist,
  if (album.year.isNotEmpty) album.year,
  if (album.trackCount == 1) '1 track',
  if (album.trackCount > 1) '${album.trackCount} tracks',
].join(' · ');

String companionIgnoredLabel(int count) =>
    count == 1 ? '1 file was not used.' : '$count files were not used.';

String companionMatchLabel(CompanionMatch match) => switch (match) {
  CompanionMatch.exact => 'Found on MusicBrainz',
  CompanionMatch.check =>
    'Possible MusicBrainz match, check it on the companion page',
  CompanionMatch.pending => 'Looking it up on MusicBrainz…',
  CompanionMatch.none ||
  CompanionMatch.error => 'Not found on MusicBrainz, tags from the files',
};

String companionAlbumStateLabel(String state) => switch (state) {
  CompanionAlbumState.queued => 'Waiting…',
  CompanionAlbumState.processing => 'Converting…',
  CompanionAlbumState.placing => 'Copying into your library…',
  _ => '',
};

String companionSizeLabel(int bytes) => switch (bytes) {
  < 1024 * 1024 => '${(bytes / 1024).toStringAsFixed(0)} KB',
  < 1024 * 1024 * 1024 => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB',
  _ => '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB',
};

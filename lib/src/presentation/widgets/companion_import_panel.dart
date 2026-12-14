import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/core/companion/companion_client.dart';
import 'package:jplayer/src/core/companion/companion_files.dart';
import 'package:jplayer/src/core/companion/companion_models.dart';
import 'package:jplayer/src/domain/providers/companion_import_provider.dart';
import 'package:jplayer/src/domain/providers/companion_provider.dart';
import 'package:jplayer/src/presentation/widgets/companion_settings.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:path/path.dart' as p;

bool get companionUsesDrop =>
    Platform.isLinux || Platform.isMacOS || Platform.isWindows;

bool get companionCanPickOnDesktop =>
    Platform.isLinux ||
    Platform.isWindows ||
    (Platform.isMacOS && kDirectDownloadBuild);

final companionPanelOpenProvider = StateProvider<bool>((ref) => false);

final companionDraggingProvider = StateProvider<bool>((ref) => false);

Future<void> showCompanionImport(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final open = container.read(companionPanelOpenProvider.notifier);
  if (open.state) return;
  container.read(companionImportProvider.notifier).clearFinished();
  open.state = true;
  try {
    await showFormModal<void>(
      context,
      width: 520,
      builder: (context) => const CompanionImportPanel(),
    );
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

Future<void> sendPathsToCompanion(
  BuildContext context,
  WidgetRef ref,
  List<String> paths,
) async {
  if (!await queuePathsForCompanion(ref, paths)) return;
  if (context.mounted) await showCompanionImport(context);
}

Future<void> pickAndSendToCompanion(BuildContext context, WidgetRef ref) async {
  final picked = await FilePicker.pickFiles();
  if (picked.isEmpty) return;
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
  if (items.isEmpty) return;
  final title = items.length == 1
      ? items.single.relativePath
      : '${items.length} files';
  unawaited(
    ref.read(companionImportProvider.notifier).send(items, title: title),
  );
  if (context.mounted) await showCompanionImport(context);
}

Future<void> pickFolderAndSendToCompanion(
  BuildContext context,
  WidgetRef ref,
) async {
  final dir = await FilePicker.pickDirectory();
  if (dir == null || dir.scheme != 'file' || !context.mounted) return;
  await sendPathsToCompanion(context, ref, [dir.toFilePath()]);
}

class CompanionImportPanel extends ConsumerWidget {
  const CompanionImportPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(companionImportProvider);
    final companion = ref.watch(companionProvider);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ModalFormHeader('Import'),
          const SizedBox(height: 8),
          if (!companion.isPaired)
            Text(
              'Pair with the companion in Settings > Integrations first.',
              style: TextStyle(color: muted),
            )
          else if (companionUsesDrop && !state.active) ...[
            const _DropZone(),
            if (companionCanPickOnDesktop)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        unawaited(pickAndSendToCompanion(context, ref)),
                    style: CompanionSettings.buttonStyle,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Add files'),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        unawaited(pickFolderAndSendToCompanion(context, ref)),
                    style: CompanionSettings.buttonStyle,
                    icon: const Icon(Icons.drive_folder_upload_outlined),
                    label: const Text('Add folder'),
                  ),
                ],
              ),
          ] else if (state.batches.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Nothing sent yet.', style: TextStyle(color: muted)),
            ),
          for (final batch in state.batches) _BatchView(batch: batch),
          if (companion.isPaired && !companionUsesDrop) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () =>
                    unawaited(pickAndSendToCompanion(context, ref)),
                style: CompanionSettings.buttonStyle,
                icon: const Icon(Icons.upload_file),
                label: const Text('Send files…'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DropZone extends ConsumerWidget {
  const _DropZone();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final active = ref.watch(companionDraggingProvider);
    final color = active
        ? theme.colorScheme.primary
        : theme.colorScheme.onPrimary.withValues(alpha: 0.35);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: active
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : theme.colorScheme.onPrimary.withValues(alpha: 0.03),
        ),
        child: CustomPaint(
          painter: _DashedBorder(color: color),
          child: SizedBox(
            height: 140,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  Icon(Icons.file_upload_outlined, size: 36, color: color),
                  Text(
                    'Drag & drop your files and folders',
                    style: TextStyle(
                      color: active
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(10),
        ).deflate(0.75),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

class _BatchView extends ConsumerWidget {
  const _BatchView({required this.batch});

  final UploadBatch batch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(companionImportProvider);
    final notifier = ref.read(companionImportProvider.notifier);
    final job = state.jobFor(batch);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    final error = TextStyle(fontSize: 13, color: theme.colorScheme.error);

    final uploading = batch.status == UploadBatchStatus.uploading;
    final canDismiss =
        !uploading &&
        batch.status != UploadBatchStatus.starting &&
        (job == null || job.finished || job.albums.every((a) => !a.busy));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  batch.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (uploading)
                TextButton(
                  onPressed: () => notifier.cancel(batch.id),
                  style: CompanionSettings.buttonStyle,
                  child: const Text('Cancel'),
                )
              else if (canDismiss)
                IconButton(
                  onPressed: () => unawaited(notifier.dismiss(batch)),
                  tooltip: 'Remove',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline, size: 18),
                ),
            ],
          ),
          switch (batch.status) {
            UploadBatchStatus.uploading => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                LinearProgressIndicator(value: batch.progress),
                Text(
                  'Uploading ${_size(batch.sentBytes)} of ${_size(batch.totalBytes)}',
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ],
            ),
            UploadBatchStatus.starting => const LinearProgressIndicator(),
            UploadBatchStatus.failed => Text(
              batch.error ?? 'Upload failed.',
              style: error,
            ),
            UploadBatchStatus.cancelled => Text(
              'Cancelled',
              style: TextStyle(color: muted),
            ),
            UploadBatchStatus.started => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                if (batch.error case final message?)
                  Text(message, style: error),
                _JobView(job: job),
              ],
            ),
          },
        ],
      ),
    );
  }
}

class _JobView extends StatelessWidget {
  const _JobView({required this.job});

  final CompanionJob? job;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(
      fontSize: 13,
      color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
    );
    final job = this.job;
    if (job == null || job.analysing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          const LinearProgressIndicator(),
          Text('Reading the files…', style: muted),
        ],
      );
    }
    if (job.state == CompanionJobState.failed) {
      return Text(
        job.error,
        style: TextStyle(fontSize: 13, color: theme.colorScheme.error),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (job.albums.isEmpty)
          Text('No albums found in these files.', style: muted),
        for (final album in job.albums) _AlbumCard(jobId: job.id, album: album),
        if (job.ignored.isNotEmpty)
          Text(
            job.ignored.length == 1
                ? '1 file was not used.'
                : '${job.ignored.length} files were not used.',
            style: muted,
          ),
      ],
    );
  }
}

class _AlbumCard extends ConsumerWidget {
  const _AlbumCard({required this.jobId, required this.album});

  final String jobId;
  final CompanionAlbum album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = TextStyle(
      fontSize: 13,
      color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
    );
    final errorStyle = TextStyle(fontSize: 13, color: theme.colorScheme.error);
    final state = ref.watch(companionImportProvider);
    final key = albumKey(jobId, album.index);
    final busy = state.busyAlbums.contains(key);
    final actionError = state.albumErrors[key];
    final notifier = ref.read(companionImportProvider.notifier);
    final client = ref.read(companionProvider.notifier).client();

    final details = [
      if (album.artist.isNotEmpty) album.artist,
      if (album.year.isNotEmpty) album.year,
      if (album.trackCount == 1) '1 track',
      if (album.trackCount > 1) '${album.trackCount} tracks',
    ].join(' · ');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.onPrimary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              spacing: 12,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox.square(
                    dimension: 56,
                    child: album.hasCover
                        ? Image.network(
                            client.coverUrl(jobId, album),
                            headers: client.headers,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const _CoverPlaceholder(),
                          )
                        : const _CoverPlaceholder(),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        album.title.isEmpty ? 'Unknown album' : album.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (details.isNotEmpty)
                        Text(
                          details,
                          style: muted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      Text(_matchLabel(album.match), style: muted),
                    ],
                  ),
                ),
              ],
            ),
            if (album.busy) ...[
              LinearProgressIndicator(
                value: album.progress > 0 ? album.progress : null,
              ),
              Text(_stateLabel(album.state), style: muted),
            ] else if (album.state == CompanionAlbumState.done)
              Row(
                spacing: 6,
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const Text('Added to your library'),
                ],
              )
            else if (album.state == CompanionAlbumState.skipped)
              Text('Skipped', style: muted),
            if (album.error.isNotEmpty) Text(album.error, style: errorStyle),
            if (album.fix.isNotEmpty) Text(album.fix, style: muted),
            if (actionError != null) Text(actionError, style: errorStyle),
            if (album.isDuplicate)
              Text('This album is already in your library.', style: muted),
            if (album.canAdd || album.canSkip)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (album.isDuplicate) ...[
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => unawaited(
                              notifier.add(jobId, album, duplicate: 'replace'),
                            ),
                      style: ModalFormActions.buttonStyle(
                        context,
                        primary: true,
                      ),
                      child: const Text('Replace'),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => unawaited(
                              notifier.add(jobId, album, duplicate: 'another'),
                            ),
                      style: ModalFormActions.buttonStyle(context),
                      child: const Text('Add another copy'),
                    ),
                  ] else if (album.canAdd)
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => unawaited(notifier.add(jobId, album)),
                      style: ModalFormActions.buttonStyle(
                        context,
                        primary: true,
                      ),
                      child: Text(
                        album.state == CompanionAlbumState.failed
                            ? 'Try again'
                            : 'Add',
                      ),
                    ),
                  if (album.canSkip)
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => unawaited(notifier.skip(jobId, album)),
                      style: ModalFormActions.buttonStyle(context),
                      child: const Text('Skip'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.08),
    child: const Icon(Icons.album_outlined),
  );
}

String _matchLabel(CompanionMatch match) => switch (match) {
  CompanionMatch.exact => 'Found on MusicBrainz',
  CompanionMatch.check =>
    'Possible MusicBrainz match, check it on the companion page',
  CompanionMatch.pending => 'Looking it up on MusicBrainz…',
  CompanionMatch.none ||
  CompanionMatch.error => 'Not found on MusicBrainz, tags from the files',
};

String _stateLabel(String state) => switch (state) {
  CompanionAlbumState.queued => 'Waiting…',
  CompanionAlbumState.processing => 'Converting…',
  CompanionAlbumState.placing => 'Copying into your library…',
  _ => '',
};

String _size(int bytes) => switch (bytes) {
  < 1024 * 1024 => '${(bytes / 1024).toStringAsFixed(0)} KB',
  < 1024 * 1024 * 1024 => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB',
  _ => '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB',
};

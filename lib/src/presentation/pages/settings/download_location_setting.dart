import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

class DownloadLocationSetting extends ConsumerWidget {
  const DownloadLocationSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(downloadLocationProvider);
    final loaded = ref.watch(removableVolumesProvider).valueOrNull;
    final volumes = loaded ?? const [];
    if (volumes.isEmpty && location.isEmpty) return const SizedBox.shrink();

    final note = S.of(context).downloadLocationNote;
    final options = <String, String>{
      '': S.of(context).internalStorage,
      for (final volume in volumes)
        volume.path: volume.label ?? S.of(context).sdCard,
      if (location.isNotEmpty && !volumes.any((v) => v.path == location))
        location: loaded == null
            ? S.of(context).sdCard
            : S.of(context).sdCardMissing,
    };
    final current = volumes.where((v) => v.path == location).firstOrNull;
    final space = current == null
        ? null
        : S
              .of(context)
              .storageFreeOfTotal(
                QueueCachePage.formatBytes(current.freeBytes),
                QueueCachePage.formatBytes(current.totalBytes),
              );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        SettingDropdown<String>(
          label: S.of(context).downloadTo,
          value: location,
          options: options,
          width: 180,
          onChanged: (next) {
            if (next == location) return;
            unawaited(_change(context, ref, next, options[next]!));
          },
        ),
        SettingNote(space == null ? note : '$space $note'),
      ],
    );
  }

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    String location,
    String name,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(downloadLocationSwitcherProvider)
        .switchTo(location);
    if (!context.mounted) return;
    switch (result) {
      case LocationChange.switched:
        messenger.showSnackBar(
          SnackBar(content: Text(S.of(context).newDownloadsSavedTo(name))),
        );
      case LocationChange.downloading:
        messenger.showSnackBar(
          SnackBar(content: Text(S.of(context).waitForDownloadsToFinish)),
        );
      case LocationChange.hasDownloads:
        await showAppDialog<void>(
          context,
          builder: (context) => AlertDialog.adaptive(
            title: Text(
              S.of(context).removeDownloadsFirst,
              textAlign: TextAlign.center,
            ),
            content: Text(
              S.of(context).removeDownloadsFirstBody(name),
              textAlign: TextAlign.center,
            ),
            actions: [
              AdaptiveDialogAction(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(S.of(context).ok),
              ),
            ],
          ),
        );
    }
  }
}

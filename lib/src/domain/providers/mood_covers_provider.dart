import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/audiomuse/mood_playlists.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';
import 'package:jplayer/src/data/storages/playlist_cover_files.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';

const moodCoverVersion = 1;

PlaylistCoverDesign moodCoverDesign(String moodName) =>
    PlaylistCoverDesign.initial(moodName, seed: moodCoverSeed(moodName));

class MoodCoversNotifier extends StateNotifier<Map<String, File>> {
  MoodCoversNotifier(this._files, {PlaylistCoverRenderer? render})
    : _render = render ?? renderPlaylistCover,
      super(const {});

  final PlaylistCoverFiles _files;
  final PlaylistCoverRenderer _render;
  final _requested = <String>{};

  File? coverFor(LibraryItem item) {
    if (!item.isMood) return null;
    final key = item.coverKey;
    final ready = state[key];
    if (ready != null) return ready;
    if (_requested.add(key)) unawaited(_prepare(key, item.name));
    return null;
  }

  Future<void> _prepare(String key, String moodName) async {
    try {
      final file = await _files.generatedFileFor(
        key,
        version: moodCoverVersion,
      );
      if (!file.existsSync()) {
        await _files.write(file, await _render(moodCoverDesign(moodName)));
      }
      if (mounted) state = {...state, key: file};
    } on Object {
      return;
    }
  }
}

final moodCoversProvider =
    StateNotifierProvider<MoodCoversNotifier, Map<String, File>>(
      (ref) => MoodCoversNotifier(ref.watch(playlistCoverFilesProvider)),
    );

final moodCoversEnabledProvider = Provider<bool>(
  (ref) => ref.watch(settingProvider(AppSetting.moodCoversAuto)),
);

final ProviderFamily<File?, LibraryItem> playlistCoverFileProvider =
    Provider.family<File?, LibraryItem>((ref, item) {
      final custom = ref.watch(customPlaylistCoverProvider(item.coverKey));
      if (custom != null || !item.isMood) return custom;
      if (!ref.watch(moodCoversEnabledProvider)) return null;
      ref.watch(moodCoversProvider.select((covers) => covers[item.coverKey]));
      return ref.read(moodCoversProvider.notifier).coverFor(item);
    });

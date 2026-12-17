import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';

final downloadedQualityProvider =
    FutureProvider.family<AudioSourceInfo?, String>((ref, id) {
      ref.watch(downloadsRevisionProvider);
      return ref.watch(downloadDatabaseProvider).qualityOf(id);
    });

final songQualityProvider = Provider.autoDispose
    .family<AudioSourceInfo?, LibraryItem>(
      (ref, song) =>
          ref.watch(
            playbackProvider.select(
              (state) => state.deliveredQualities[song.id],
            ),
          ) ??
          ref.watch(downloadedQualityProvider(song.id)).valueOrNull ??
          song.audioSources.firstOrNull,
    );

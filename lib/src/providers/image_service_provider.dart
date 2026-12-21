import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/providers/mood_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';

final imageServiceProvider = Provider<ImageService>((ref) {
  ref
    ..watch(playlistCoversProvider)
    ..watch(moodCoversProvider);
  final moodCovers = ref.watch(moodCoversEnabledProvider);
  return ImageService(
    client: () => ref.read(mediaServerClientProvider),
    cacheManager: () => ArtworkCache.instance,
    customCover: (item) =>
        ref.read(playlistCoversProvider)[item.coverKey]?.file ??
        (moodCovers
            ? ref.read(moodCoversProvider.notifier).coverFor(item)
            : null),
  );
});

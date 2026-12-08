import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';

final imageServiceProvider = Provider<ImageService>((ref) {
  ref.watch(playlistCoversProvider);
  return ImageService(
    client: () => ref.read(mediaServerClientProvider),
    cacheManager: () => ArtworkCache.instance,
    customCover: (itemId) => ref.read(playlistCoversProvider)[itemId]?.file,
  );
});

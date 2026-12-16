import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/presentation/shell/song_set.dart';
import 'package:jplayer/src/presentation/widgets/song_set_page.dart';
import 'package:jplayer/src/presentation/widgets/sort_menu_button.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

class FavouriteSongsPage extends ConsumerStatefulWidget {
  const FavouriteSongsPage({super.key});

  @override
  ConsumerState<FavouriteSongsPage> createState() => _FavouriteSongsPageState();
}

class _FavouriteSongsPageState extends ConsumerState<FavouriteSongsPage> {
  Filter? _chosen;

  @override
  Widget build(BuildContext context) {
    final capabilities = ref.watch(serverCapabilitiesProvider);
    final filter = likedSongsFilter(_chosen, capabilities);

    return SongSetPage(
      set: favouriteSongsSet(ref, filter),
      sort: ref.watch(isOfflineProvider)
          ? null
          : SortMenuButton<EntityFilter>(
              options: likedSongsSortOptions(capabilities),
              selected: filter.orderBy,
              descending: filter.desc,
              onSelected: (field) => setState(
                () => _chosen = nextLikedSongsFilter(field, filter),
              ),
            ),
    );
  }
}

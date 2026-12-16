import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/user_playlists_provider.dart';

class SmartRuleSearch {
  const SmartRuleSearch(this._ref);

  final Ref _ref;

  Future<List<RuleRef>> search(
    SmartField field,
    String query, {
    String? excludePlaylistId,
  }) async {
    final client = _ref.read(mediaServerClientProvider);
    final libraryId = _ref.read(currentLibraryProvider).valueOrNull.queryId;
    bool matches(String name) =>
        query.isEmpty || name.toLowerCase().contains(query.toLowerCase());
    List<RuleRef> refs(Iterable<LibraryItem> items) => [
      for (final item in items) RuleRef(id: item.id, name: item.name),
    ];

    switch (field) {
      case SmartField.genre:
        final page = await client.getGenres(
          LibraryQuery(libraryId: libraryId, limit: 1000),
        );
        return refs(page.items.where((g) => matches(g.name)));
      case SmartField.artist || SmartField.albumArtist:
        final page = query.isEmpty
            ? await client.getArtists(
                LibraryQuery(libraryId: libraryId, limit: 50),
              )
            : await client.searchArtists(
                SearchQuery(term: query, libraryId: libraryId, limit: 50),
              );
        return refs(page.items);
      case SmartField.album:
        final page = query.isEmpty
            ? await client.getAlbums(
                LibraryQuery(
                  libraryId: libraryId,
                  limit: 50,
                  sort: ItemSort.dateCreated,
                  direction: SortDirection.descending,
                ),
              )
            : await client.searchAlbums(
                SearchQuery(term: query, libraryId: libraryId, limit: 50),
              );
        return refs(page.items);
      case SmartField.playlist:
        final server = await client.getPlaylists(
          const LibraryQuery(limit: 500),
        );
        return refs(
          [
            ..._ref.read(userPlaylistsProvider),
            ..._ref.read(smartPlaylistItemsProvider),
            ...server.items,
          ].where((p) => p.id != excludePlaylistId && matches(p.name)),
        );
      case _:
        return const [];
    }
  }
}

final smartRuleSearchProvider = Provider<SmartRuleSearch>(SmartRuleSearch.new);

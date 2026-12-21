import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/domain/models/models.dart';

const shuffleAllLimit = 300;

LibraryItem shuffleAllSet(String? libraryId) => LibraryItem(
  id: EphemeralPlaylistId.shuffleAll(libraryId),
  name: S.current.allSongs,
  kind: ItemKind.playlist,
);

Future<List<LibraryItem>> randomLibrarySongs(
  MediaServerClient client, {
  required String? libraryId,
  required int limit,
}) async {
  final page = await client.getAllSongs(
    LibraryQuery(
      libraryId: libraryId,
      sort: ItemSort.random,
      limit: limit,
    ),
  );
  return [
    for (final song in page.items)
      if (song.kind == ItemKind.song && !song.isRadioStream) song,
  ];
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/downloads_overview.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';

void main() {
  test('the counter leaves out playlists and songs when there are none', () {
    expect(downloadsCounterLabel(1, 0, 0), '1 album');
    expect(downloadsCounterLabel(3, 1, 2), '3 albums • 1 playlist • 2 songs');
  });

  test('a downloaded playlist opens the page that matches its kind', () {
    Destination open(String id) => downloadedPlaylistDestination(
      LibraryItem(id: id, name: 'x', kind: ItemKind.playlist),
    );

    expect(
      open(UserPlaylist.likedSongs.idFor('u1')),
      isA<FavouriteSongsDestination>(),
    );
    expect(
      open(UserPlaylist.onRepeat.idFor('u1')),
      isA<OnRepeatDestination>(),
    );
    expect(open('plain-server-id'), isA<PlaylistDestination>());
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/home_provider.dart';

void main() {
  LibraryItem song(String id, {String? albumId}) =>
      LibraryItem(id: id, name: id, kind: ItemKind.song, albumId: albumId);

  test('keeps one song per album so no cover repeats, in order', () {
    final covers = distinctCovers([
      song('1', albumId: 'a'),
      song('2', albumId: 'b'),
      song('3', albumId: 'a'),
      song('4'),
      song('4'),
      song('5', albumId: 'c'),
    ]);
    expect([for (final s in covers) s.id], ['1', '2', '4', '5']);
  });
}

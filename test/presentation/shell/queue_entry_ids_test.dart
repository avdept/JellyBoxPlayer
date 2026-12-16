import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/queue_data.dart';

void main() {
  LibraryItem song(String id) =>
      LibraryItem(id: id, name: id, kind: ItemKind.song);

  test('a song queued twice gets two different entry ids', () {
    final ids = queueEntryIds([song('a'), song('b'), song('a')]);

    expect(ids.toSet(), hasLength(3));
    expect(ids, ['a#0', 'b#0', 'a#1']);
  });
}

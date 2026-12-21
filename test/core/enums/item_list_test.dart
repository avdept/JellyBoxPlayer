import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  group('Recently Played sort', () {
    test('- is offered for albums only when the server supports it', () {
      expect(
        ItemList.albums.sortOptions(albumPlayedSort: true),
        contains(EntityFilter.datePlayed),
      );
      expect(
        ItemList.albums.sortOptions(),
        isNot(contains(EntityFilter.datePlayed)),
      );
    });

    test('- is not offered on the other tabs', () {
      for (final view in ItemList.values.where((v) => v != ItemList.albums)) {
        expect(
          view.sortOptions(albumPlayedSort: true),
          isNot(contains(EntityFilter.datePlayed)),
          reason: view.name,
        );
      }
    });

    test('- starts newest first and stays that way when picked again', () {
      const byName = Filter(orderBy: EntityFilter.sortName);

      final picked = byName.select(EntityFilter.datePlayed);
      expect(
        picked,
        const Filter(orderBy: EntityFilter.datePlayed, desc: true),
      );
      expect(picked.select(EntityFilter.datePlayed), picked);
    });
  });
}

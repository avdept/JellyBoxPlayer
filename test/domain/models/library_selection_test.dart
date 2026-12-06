import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  const rock = LibraryItem(id: '1', name: 'Rock', kind: ItemKind.library);
  const jazz = LibraryItem(id: '2', name: 'Jazz', kind: ItemKind.library);
  const folk = LibraryItem(id: '3', name: 'Folk', kind: ItemKind.library);

  group('choices', () {
    test('- offer All libraries only when there is more than one', () {
      expect(LibrarySelection.choices([rock], includeAll: true), [rock]);
      expect(LibrarySelection.choices([rock, jazz], includeAll: true), [
        LibrarySelection.allLibraries,
        rock,
        jazz,
      ]);
    });

    test('- leave All libraries out when it is turned off', () {
      expect(
        LibrarySelection.choices([rock, jazz], includeAll: false),
        [rock, jazz],
      );
    });
  });

  group('of', () {
    test('- one pick is that library', () {
      expect(LibrarySelection.of([jazz], total: 3), jazz);
    });

    test('- picking every library is All libraries', () {
      expect(
        LibrarySelection.of([rock, jazz, folk], total: 3),
        LibrarySelection.allLibraries,
      );
    });

    test('- a partial pick has the same id in any order', () {
      final first = LibrarySelection.of([folk, rock], total: 3)!;
      final second = LibrarySelection.of([rock, folk], total: 3)!;

      expect(first.id, second.id);
      expect(first.name, 'Folk, Rock');
      expect(LibrarySelection.idsOf(first), {'1', '3'});
    });

    test('- nothing picked is no library', () {
      expect(LibrarySelection.of(const [], total: 3), isNull);
    });
  });

  group('toggled', () {
    final all = [rock, jazz, folk];

    test('- ticking a second library combines them', () {
      final next = LibrarySelection.toggled(rock, jazz.id, all)!;

      expect(LibrarySelection.idsOf(next), {'1', '2'});
    });

    test('- unticking one of two leaves the other', () {
      final both = LibrarySelection.of([rock, jazz], total: 3);

      expect(LibrarySelection.toggled(both, rock.id, all), jazz);
    });

    test('- unticking one from All libraries keeps the rest', () {
      final next = LibrarySelection.toggled(
        LibrarySelection.allLibraries,
        folk.id,
        all,
      )!;

      expect(LibrarySelection.idsOf(next), {'1', '2'});
    });

    test('- ticking the last missing library becomes All libraries', () {
      final both = LibrarySelection.of([rock, jazz], total: 3);

      expect(
        LibrarySelection.toggled(both, folk.id, all),
        LibrarySelection.allLibraries,
      );
    });

    test('- unticking the only library selects nothing', () {
      expect(LibrarySelection.toggled(rock, rock.id, all), isNull);
    });
  });

  group('queryId', () {
    test('- All libraries and no library query without a filter', () {
      expect(LibrarySelection.allLibraries.queryId, isNull);
      expect((null as LibraryItem?).queryId, isNull);
      expect(rock.queryId, '1');
    });
  });
}

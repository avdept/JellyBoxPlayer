import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/domain/models/library_item/item_kind.dart';
import 'package:jplayer/src/domain/models/library_item/library_item.dart';

abstract final class LibrarySelection {
  static const allLibrariesId = 'all-libraries';

  static LibraryItem get allLibraries => LibraryItem(
    id: allLibrariesId,
    name: S.current.allLibraries,
    kind: ItemKind.library,
    collectionType: 'music',
  );

  static List<LibraryItem> choices(
    List<LibraryItem> libraries, {
    required bool includeAll,
  }) => [
    if (includeAll && libraries.length > 1) allLibraries,
    ...libraries,
  ];

  static LibraryItem? of(Iterable<LibraryItem> chosen, {required int total}) {
    final unique = {for (final library in chosen) library.id: library};
    if (unique.isEmpty) return null;
    if (unique.length == 1) return unique.values.single;
    if (unique.length >= total) return allLibraries;
    final ordered = unique.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return LibraryItem(
      id: LibraryScope.combine(unique.keys),
      name: ordered.map((library) => library.name).join(', '),
      kind: ItemKind.library,
      collectionType: 'music',
    );
  }

  static Set<String> idsOf(LibraryItem? library) => switch (library) {
    null => const {},
    LibraryItem(id: allLibrariesId) => const {},
    final library => LibraryScope.split(library.id).toSet(),
  };

  static Set<String> chosenIds(
    LibraryItem? current,
    List<LibraryItem> libraries,
  ) {
    final known = {for (final library in libraries) library.id};
    if (current?.id == allLibrariesId) return known;
    return idsOf(current).intersection(known);
  }

  static LibraryItem? toggled(
    LibraryItem? current,
    String id,
    List<LibraryItem> libraries,
  ) {
    final ids = chosenIds(current, libraries);
    if (!ids.remove(id)) ids.add(id);
    return of(
      libraries.where((library) => ids.contains(library.id)),
      total: libraries.length,
    );
  }

  static bool isCombined(LibraryItem? library) =>
      library != null &&
      (library.id == allLibrariesId ||
          LibraryScope.split(library.id).length > 1);
}

extension LibraryQueryScope on LibraryItem? {
  String? get queryId {
    final library = this;
    if (library == null || library.id == LibrarySelection.allLibrariesId) {
      return null;
    }
    return library.id;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/library_actions_provider.dart';

Future<LibraryItem> toggleFavourite(WidgetRef ref, LibraryItem item) =>
    ref.read(libraryActionsProvider).toggleFavourite(item);

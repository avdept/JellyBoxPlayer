import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/library_actions_provider.dart';

Future<LibraryItem> rateItem(WidgetRef ref, LibraryItem item, int rating) =>
    ref.read(libraryActionsProvider).rate(item, rating);

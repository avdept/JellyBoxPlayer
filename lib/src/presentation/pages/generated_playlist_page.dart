import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/song_set.dart';
import 'package:jplayer/src/presentation/widgets/song_set_page.dart';

class GeneratedPlaylistPage extends ConsumerWidget {
  const GeneratedPlaylistPage({required this.playlist, super.key});

  final LibraryItem playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      SongSetPage(set: generatedPlaylistSet(ref, playlist));
}

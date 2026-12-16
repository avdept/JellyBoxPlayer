import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/presentation/shell/song_set.dart';
import 'package:jplayer/src/presentation/widgets/song_set_page.dart';

class OnRepeatPage extends ConsumerWidget {
  const OnRepeatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      SongSetPage(set: onRepeatSet(ref));
}

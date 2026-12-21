import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/song_set.dart';
import 'package:jplayer/src/presentation/widgets/song_set_page.dart';

class InstantMixPage extends ConsumerStatefulWidget {
  const InstantMixPage({required this.mix, super.key});

  final LibraryItem mix;

  @override
  ConsumerState<InstantMixPage> createState() => _InstantMixPageState();
}

class _InstantMixPageState extends ConsumerState<InstantMixPage> {
  @override
  void initState() {
    super.initState();
    refreshInstantMix(ref, widget.mix.id);
  }

  @override
  Widget build(BuildContext context) => SongSetPage(
    set: instantMixSet(ref, widget.mix),
    defaultOrderLabel: S.of(context).mixOrder,
  );
}

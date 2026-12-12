import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';

class SkipAwareArtwork extends ConsumerWidget {
  const SkipAwareArtwork({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(skippingProvider)
      ? Image.asset(Images.album, fit: BoxFit.cover)
      : child;
}

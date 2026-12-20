import 'package:jplayer/src/core/audio/stream_target_profile.dart';

enum TranscodeCodec {
  automatic(null),
  opus(TranscodeTarget.opus);

  const TranscodeCodec(this.target);

  final TranscodeTarget? target;
}

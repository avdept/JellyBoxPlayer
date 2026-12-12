import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

@immutable
class FallbackImage extends ImageProvider<FallbackImage> {
  const FallbackImage(this.primary, this.fallback);

  final ImageProvider primary;
  final ImageProvider fallback;

  @override
  Future<FallbackImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    FallbackImage key,
    ImageDecoderCallback decode,
  ) => _FallbackCompleter(key.primary, key.fallback);

  @override
  bool operator ==(Object other) =>
      other is FallbackImage &&
      other.primary == primary &&
      other.fallback == fallback;

  @override
  int get hashCode => Object.hash(primary, fallback);

  @override
  String toString() => 'FallbackImage($primary, $fallback)';
}

class _FallbackCompleter extends ImageStreamCompleter {
  _FallbackCompleter(ImageProvider primary, ImageProvider fallback) {
    _follow(primary, () => _follow(fallback, null));
  }

  ImageStream? _stream;
  ImageStreamListener? _listener;

  void _follow(ImageProvider provider, VoidCallback? onFailed) {
    final stream = provider.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (image, synchronousCall) => setImage(image),
      onChunk: reportImageChunkEvent,
      onError: (error, stack) {
        _detach();
        if (onFailed != null) {
          onFailed();
        } else {
          reportError(exception: error, stack: stack, silent: true);
        }
      },
    );
    _stream = stream;
    _listener = listener;
    stream.addListener(listener);
  }

  void _detach() {
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    _stream = null;
    _listener = null;
  }

  @override
  void onDisposed() {
    _detach();
    super.onDisposed();
  }
}

import 'package:flutter/material.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/data/services/image_service.dart';

class CoverMosaic extends StatelessWidget {
  const CoverMosaic({
    required List<ImageProvider> images,
    this.borderRadius = 12,
    super.key,
  }) : _images = images,
       _sized = null;

  const CoverMosaic.sized({
    required List<ImageProvider Function(int? size)> images,
    this.borderRadius = 12,
    super.key,
  }) : _images = const [],
       _sized = images;

  final List<ImageProvider> _images;
  final List<ImageProvider Function(int? size)>? _sized;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final sized = _sized;
    if (sized == null) return _mosaic(_images);
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        final size = ImageService.displaySize(
          context,
          sized.length < 4 ? side : side / 2,
        );
        return _mosaic([for (final image in sized) image(size)]);
      },
    );
  }

  Widget _mosaic(List<ImageProvider> images) {
    final radius = BorderRadius.circular(borderRadius);

    if (images.length < 4) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          image: DecorationImage(
            image: images.isEmpty
                ? const AssetImage(Images.album)
                : images.first,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: Column(
        children: [
          Expanded(child: _row(images[0], images[1])),
          Expanded(child: _row(images[2], images[3])),
        ],
      ),
    );
  }

  Widget _row(ImageProvider left, ImageProvider right) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: _tile(left)),
      Expanded(child: _tile(right)),
    ],
  );

  Widget _tile(ImageProvider image) => DecoratedBox(
    decoration: BoxDecoration(
      image: DecorationImage(image: image, fit: BoxFit.cover),
    ),
  );
}

import 'dart:math';

import 'package:flutter/widgets.dart';

class TvDesignScale extends StatelessWidget {
  const TvDesignScale({required this.child, super.key});

  static const designSize = Size(960, 540);

  final Widget child;

  static double scaleFor(Size available) => max(
    1,
    min(
      available.width / designSize.width,
      available.height / designSize.height,
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.biggest;
      final scale = scaleFor(available);
      final scaled = available / scale;
      final media = MediaQuery.of(context);
      return SizedBox.fromSize(
        size: available,
        child: scale == 1
            ? child
            : FittedBox(
                child: SizedBox.fromSize(
                  size: scaled,
                  child: MediaQuery(
                    data: media.copyWith(
                      size: scaled,
                      devicePixelRatio: media.devicePixelRatio * scale,
                    ),
                    child: child,
                  ),
                ),
              ),
      );
    },
  );
}

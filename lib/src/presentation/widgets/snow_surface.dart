import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:jplayer/src/presentation/widgets/snowfall.dart';

class SnowSurface extends StatefulWidget {
  const SnowSurface({
    required this.child,
    this.area,
    this.catchScale = 1,
    this.touchable = true,
    super.key,
  });

  final Widget child;
  final Rect Function(Size size)? area;
  final double catchScale;
  final bool touchable;

  @override
  State<SnowSurface> createState() => _SnowSurfaceState();
}

class _SnowSurfaceState extends State<SnowSurface> {
  static const _alphaThreshold = 120;

  final _pile = SnowPile();
  final GlobalKey _boundary = GlobalKey();
  SnowController? _scene;
  Size? _sampledSize;
  bool _sampling = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scene = SnowScene.of(context);
    if (scene == _scene) return;
    _scene?.detach(_pile);
    _scene = scene;
    _sampledSize = null;
    if (scene != null) scene.attach(_pile);
  }

  @override
  void dispose() {
    _scene?.detach(_pile);
    _pile.dispose();
    super.dispose();
  }

  void _afterFrame(Duration _) {
    if (!mounted || _scene == null) return;
    final boundary = _boundary.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return;
    _pile.box = boundary;
    if (boundary.size != _sampledSize) _sample(boundary).ignore();
  }

  Future<void> _sample(RenderRepaintBoundary boundary) async {
    final size = boundary.size;
    final area = widget.area;
    if (area != null) {
      final rect = area(size);
      final bins = max(1, (rect.width / SnowPile.binWidth).floor());
      _pile.setProfile(rect.left, List.filled(bins, rect.top));
      _sampledSize = size;
      return;
    }
    if (_sampling) return;
    if (kDebugMode && boundary.debugNeedsPaint) {
      WidgetsBinding.instance.addPostFrameCallback(_afterFrame);
      return;
    }
    _sampling = true;
    try {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      final width = image.width;
      final height = image.height;
      image.dispose();
      if (data == null || !mounted) return;
      final columns = List<double>.filled(width, double.nan);
      for (var x = 0; x < width; x++) {
        for (var y = 0; y < height; y++) {
          if (data.getUint8((y * width + x) * 4 + 3) > _alphaThreshold) {
            columns[x] = y.toDouble();
            break;
          }
        }
      }
      final bins = (width / SnowPile.binWidth).floor();
      final tops = List<double>.generate(bins, (bin) {
        final a = columns[bin * 2];
        final b = columns[bin * 2 + 1];
        if (a.isNaN) return b;
        if (b.isNaN) return a;
        return min(a, b);
      });
      _pile.setProfile(0, tops);
      _sampledSize = size;
    } finally {
      _sampling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    if (scene == null) return widget.child;
    _pile.catchScale = widget.catchScale;
    WidgetsBinding.instance.addPostFrameCallback(_afterFrame);
    final surface = RepaintBoundary(
      child: CustomPaint(
        foregroundPainter: _PilePainter(_pile, scene.color),
        child: RepaintBoundary(key: _boundary, child: widget.child),
      ),
    );
    if (!widget.touchable) return surface;
    return MouseRegion(
      onHover: (event) =>
          _pile.knock(event.localPosition.dx, 12, direction: event.delta.dx),
      child: Listener(
        onPointerDown: (event) => _pile.knock(event.localPosition.dx, 24),
        onPointerMove: (event) =>
            _pile.knock(event.localPosition.dx, 14, direction: event.delta.dx),
        child: surface,
      ),
    );
  }
}

class _PilePainter extends CustomPainter {
  _PilePainter(this.pile, this.color) : super(repaint: pile);

  static const _minDepth = 0.15;

  final SnowPile pile;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final depths = pile.depths;
    final tops = pile.tops;
    if (depths.isEmpty) return;
    final path = Path();
    var bin = 0;
    while (bin < depths.length) {
      if (depths[bin] < _minDepth || tops[bin].isNaN) {
        bin++;
        continue;
      }
      final start = bin;
      while (bin < depths.length &&
          depths[bin] >= _minDepth &&
          !tops[bin].isNaN) {
        bin++;
      }
      _addRun(path, start, bin - 1);
    }
    canvas
      ..drawPath(
        path.shift(const Offset(0, 1)),
        Paint()..color = Colors.black.withValues(alpha: 0.15),
      )
      ..drawPath(path, Paint()..color = color);
  }

  void _addRun(Path path, int from, int to) {
    const w = SnowPile.binWidth;
    final left = pile.left;
    final tops = pile.tops;
    final depths = pile.depths;
    path.moveTo(left + from * w, tops[from] + 0.5);
    for (var bin = from; bin <= to; bin++) {
      path.lineTo(left + (bin + 0.5) * w, tops[bin] - depths[bin]);
    }
    path.lineTo(left + (to + 1) * w, tops[to] + 0.5);
    for (var bin = to; bin >= from; bin--) {
      path.lineTo(left + (bin + 0.5) * w, tops[bin] + 0.5);
    }
    path.close();
  }

  @override
  bool shouldRepaint(_PilePainter oldDelegate) =>
      oldDelegate.pile != pile || oldDelegate.color != color;
}

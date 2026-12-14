import 'dart:math';

import 'package:flutter/material.dart';

class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({this.onDone, super.key});

  final VoidCallback? onDone;

  static void show(BuildContext context) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => ConfettiBurst(onDone: entry.remove),
    );
    overlay.insert(entry);
  }

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 4500);

  late final AnimationController _controller;
  final List<_Piece> _pieces = _Piece.generate(160, Random());

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onDone?.call();
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: SizedBox.expand(
        child: CustomPaint(painter: _ConfettiPainter(_pieces, _controller)),
      ),
    ),
  );
}

class _Piece {
  const _Piece({
    required this.fromLeft,
    required this.angle,
    required this.speed,
    required this.spin,
    required this.phase,
    required this.color,
    required this.width,
    required this.height,
    required this.delay,
  });

  static const _colors = [
    Color(0xFFFD2F2F),
    Color(0xFFFFC93C),
    Color(0xFF2EC4B6),
    Color(0xFF3D8BFF),
    Color(0xFFFFFFFF),
    Color(0xFFB15CFF),
  ];

  static List<_Piece> generate(int count, Random random) => [
    for (var i = 0; i < count; i++)
      _Piece(
        fromLeft: i.isEven,
        angle: (50 + random.nextDouble() * 30) * pi / 180,
        speed: 2.2 + random.nextDouble() * 1.2,
        spin: (random.nextDouble() - 0.5) * 14,
        phase: random.nextDouble() * pi * 2,
        color: _colors[random.nextInt(_colors.length)],
        width: 5 + random.nextDouble() * 4,
        height: 8 + random.nextDouble() * 6,
        delay: random.nextDouble() * 0.35,
      ),
  ];

  final bool fromLeft;
  final double angle;
  final double speed;
  final double spin;
  final double phase;
  final Color color;
  final double width;
  final double height;
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.progress) : super(repaint: progress);

  static const _drag = 3.0;
  static const _gravity = 0.75;
  static const _seconds = 4.5;

  final List<_Piece> pieces;
  final Animation<double> progress;
  final _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final h = size.height;
    final elapsed = progress.value * _seconds;
    final fade = ((1 - progress.value) / 0.2).clamp(0.0, 1.0);
    for (final piece in pieces) {
      final t = elapsed - piece.delay;
      if (t <= 0) continue;
      final decay = (1 - exp(-_drag * t)) / _drag;
      final vx = cos(piece.angle) * piece.speed * h * (piece.fromLeft ? 1 : -1);
      final vy = -sin(piece.angle) * piece.speed * h;
      final g = _gravity * h;
      final x =
          (piece.fromLeft ? 0.0 : size.width) +
          vx * decay +
          sin(t * 4 + piece.phase) * 10;
      final y = h + (vy - g / _drag) * decay + g * t / _drag;
      if (y > h + 20) continue;
      _paint.color = piece.color.withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.phase + t * piece.spin)
        ..scale(1, cos(t * piece.spin + piece.phase).abs() * 0.8 + 0.2)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.width,
            height: piece.height,
          ),
          _paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.pieces != pieces;
}

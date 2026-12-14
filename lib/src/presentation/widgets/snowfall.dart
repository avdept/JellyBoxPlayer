import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/seasonal_effects_provider.dart';

class SnowScene extends ConsumerStatefulWidget {
  const SnowScene({required this.child, super.key});

  final Widget child;

  static SnowController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SnowScope>()?.controller;

  @override
  ConsumerState<SnowScene> createState() => _SnowSceneState();
}

class _SnowSceneState extends ConsumerState<SnowScene> {
  static const _interval = Duration(microseconds: 1000000 ~/ 30);

  final _controller = SnowController();
  final _watch = Stopwatch();
  Timer? _timer;

  void _tick(Timer _) {
    final dt = (_watch.elapsedMicroseconds / 1e6).clamp(0.0, 0.05);
    _watch.reset();
    _controller.step(dt);
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _watch.stop();
  }

  @override
  void dispose() {
    _stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speed = ref.watch(animationSpeedProvider);
    final active =
        !TvMode.isTv &&
        speed.isAnimated &&
        ref.watch(seasonalEffectProvider(SeasonalEffect.snowfall));
    final light = Theme.of(context).colorScheme.brightness == Brightness.light;
    _controller
      ..speed = speed.multiplier / 2
      ..color = light ? const Color(0xFFB4C0CF) : Colors.white;
    if (active && _timer == null) {
      _watch
        ..reset()
        ..start();
      _timer = Timer.periodic(_interval, _tick);
    } else if (!active && _timer != null) {
      _stop();
      _controller.clear();
    }
    return _SnowScope(
      controller: active ? _controller : null,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerMove: (event) => _controller.push(event.position, event.delta),
        onPointerHover: (event) =>
            _controller.push(event.position, event.delta),
        child: widget.child,
      ),
    );
  }
}

class _SnowScope extends InheritedWidget {
  const _SnowScope({required this.controller, required super.child});

  final SnowController? controller;

  @override
  bool updateShouldNotify(_SnowScope oldWidget) =>
      oldWidget.controller != controller;
}

class SnowfallLayer extends StatefulWidget {
  const SnowfallLayer({super.key});

  @override
  State<SnowfallLayer> createState() => _SnowfallLayerState();
}

class _SnowfallLayerState extends State<SnowfallLayer> {
  final GlobalKey _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final controller = SnowScene.of(context);
    if (controller == null) return const SizedBox.shrink();
    controller.frameKey = _key;
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox.expand(
          key: _key,
          child: CustomPaint(painter: _FlakePainter(controller)),
        ),
      ),
    );
  }
}

class SnowController extends ChangeNotifier {
  static const _cell = 48.0;
  static const _dot = 0;
  static const _stars = 3;

  final _random = Random();
  final List<SnowFlake> flakes = [];
  final Set<SnowPile> _piles = {};
  late final ui.Image sprites = _createSprites();
  bool _spritesCreated = false;
  GlobalKey? frameKey;
  double speed = 1;
  Color color = Colors.white;
  double _time = 0;
  double _spawnBudget = 0;

  RenderBox? get frame {
    final box = frameKey?.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  double get time => _time;

  void attach(SnowPile pile) => _piles.add(pile..controller = this);

  void detach(SnowPile pile) => _piles.remove(pile);

  void clear() {
    flakes.clear();
    for (final pile in _piles) {
      pile.reset();
    }
    _spawnBudget = 0;
  }

  void push(Offset global, Offset delta) {
    final box = frame;
    if (box == null || flakes.isEmpty || delta == Offset.zero) return;
    final point = box.globalToLocal(global);
    const reach = 90.0;
    for (final flake in flakes) {
      final distance = (Offset(flake.x, flake.y) - point).distance;
      if (distance > reach) continue;
      final strength = (1 - distance / reach) * 9;
      flake
        ..vx = (flake.vx + delta.dx * strength).clamp(-500.0, 500.0)
        ..vy = (flake.vy + delta.dy * strength).clamp(-400.0, 500.0);
    }
  }

  void spawnClump(Offset framePoint, {double direction = 0}) {
    if (flakes.length > 260) return;
    flakes.add(
      SnowFlake(
        x: framePoint.dx,
        y: framePoint.dy,
        size: 3 + _random.nextDouble() * 3,
        depth: 0.8,
        fall: 40 + _random.nextDouble() * 30,
        sway: 4,
        phase: _random.nextDouble() * pi * 2,
        spin: 0,
        sprite: _dot,
        vx: direction.clamp(-4.0, 4.0) * 30 + (_random.nextDouble() - 0.5) * 60,
        vy: -20 - _random.nextDouble() * 40,
        landsAfter: _time + 0.5,
      ),
    );
  }

  void step(double dt) {
    final box = frame;
    if (box == null) return;
    final size = box.size;
    final t = dt * speed;
    _time += t;

    final target = (size.width * size.height / 9000).clamp(30.0, 140.0);
    _spawnBudget += t * target / 16;
    while (_spawnBudget >= 1) {
      _spawnBudget -= 1;
      if (flakes.length < target) flakes.add(_spawn(size.width));
    }

    final piles = [
      for (final pile in _piles)
        if (pile.sync(box)) pile,
    ];

    flakes.removeWhere((flake) {
      final prevX = flake.x;
      final prevY = flake.y;
      flake
        ..vy += (flake.fall - flake.vy) * min(1, t * 1.5)
        ..vx *= exp(-t * 1.5)
        ..x +=
            (flake.vx +
                cos(_time * (0.6 + flake.depth * 0.6) + flake.phase) *
                    flake.sway) *
            t
        ..y += flake.vy * t
        ..rotation += flake.spin * t;
      if (flake.landsAfter <= _time) {
        for (final pile in piles) {
          if (pile.catches(prevX, prevY, flake)) return true;
        }
      }
      return flake.y > size.height + 30 ||
          flake.x < -60 ||
          flake.x > size.width + 60;
    });

    for (final pile in piles) {
      pile.settle(t);
    }
    notifyListeners();
  }

  SnowFlake _spawn(double width) {
    final depth = _random.nextDouble();
    return SnowFlake(
      x: -0.05 * width + _random.nextDouble() * width * 1.1,
      y: -20,
      size: 5 + depth * 12,
      depth: depth,
      fall: 22 + depth * 40,
      sway: 8 + _random.nextDouble() * 18,
      phase: _random.nextDouble() * pi * 2,
      spin: (_random.nextDouble() - 0.5) * 1.6,
      sprite: depth < 0.25 ? _dot : 1 + _random.nextInt(_stars),
      landsAfter: 0,
    );
  }

  ui.Image _createSprites() {
    _spritesCreated = true;
    return _drawSprites();
  }

  @override
  void dispose() {
    if (_spritesCreated) sprites.dispose();
    super.dispose();
  }

  static ui.Image _drawSprites() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const c = _cell / 2;
    canvas.drawCircle(
      const Offset(c, c),
      9,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    final stroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var variant = 1; variant <= _stars; variant++) {
      final center = Offset(_cell * variant + c, c);
      for (var arm = 0; arm < 6; arm++) {
        final angle = arm * pi / 3 - pi / 2;
        final dir = Offset(cos(angle), sin(angle));
        canvas.drawLine(center, center + dir * 20, stroke);
        if (variant >= 2) {
          for (final along in variant == 2 ? [0.55] : [0.4, 0.72]) {
            final base = center + dir * 20 * along;
            final length = variant == 2 ? 8.0 : 6.0 - along * 2;
            for (final side in [-1, 1]) {
              final branch = angle + side * pi / 4;
              canvas.drawLine(
                base,
                base + Offset(cos(branch), sin(branch)) * length,
                stroke,
              );
            }
          }
        }
      }
      if (variant == 3) {
        canvas.drawCircle(center, 4, Paint()..color = Colors.white);
      }
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (_cell * (_stars + 1)).toInt(),
      _cell.toInt(),
    );
    picture.dispose();
    return image;
  }
}

class SnowFlake {
  SnowFlake({
    required this.x,
    required this.y,
    required this.size,
    required this.depth,
    required this.fall,
    required this.sway,
    required this.phase,
    required this.spin,
    required this.sprite,
    required this.landsAfter,
    this.vx = 0,
    this.vy = 0,
  });

  double x;
  double y;
  double vx;
  double vy;
  double rotation = 0;
  final double size;
  final double depth;
  final double fall;
  final double sway;
  final double phase;
  final double spin;
  final int sprite;
  final double landsAfter;

  double get opacity => 0.35 + depth * 0.55;
}

class SnowPile extends ChangeNotifier {
  static const binWidth = 2.0;
  static const maxDepth = 7.0;
  static const _repose = 1.4;
  static const _minMove = 0.1;
  static const double _settleInterval = 1 / 15;

  SnowController? controller;
  List<double> _tops = const [];
  List<double> _depths = const [];
  double _left = 0;
  Matrix4? _toFrame;
  Matrix4? _fromFrame;
  Rect _frameBounds = Rect.zero;
  RenderBox? box;
  double catchScale = 1;
  bool _dirty = false;
  double _sinceSettle = 0;
  final Map<int, double> _overflow = {};

  double get left => _left;

  List<double> get tops => _tops;

  List<double> get depths => _depths;

  void setProfile(double left, List<double> tops) {
    _left = left;
    _tops = tops;
    _depths = List.filled(tops.length, 0);
    notifyListeners();
  }

  void reset() {
    if (_depths.isEmpty) return;
    _depths = List.filled(_tops.length, 0);
    notifyListeners();
  }

  bool sync(RenderBox frame) {
    final own = box;
    if (own == null || !own.attached || !own.hasSize || _tops.isEmpty) {
      return false;
    }
    final toFrame = own.getTransformTo(frame);
    final fromFrame = Matrix4.tryInvert(toFrame);
    if (fromFrame == null) return false;
    _toFrame = toFrame;
    _fromFrame = fromFrame;
    _frameBounds = MatrixUtils.transformRect(
      toFrame,
      Offset.zero & own.size,
    ).inflate(maxDepth + 4);
    return true;
  }

  bool catches(double prevX, double prevY, SnowFlake flake) {
    if (!_frameBounds.contains(Offset(flake.x, flake.y))) return false;
    final fromFrame = _fromFrame!;
    final now = MatrixUtils.transformPoint(
      fromFrame,
      Offset(flake.x, flake.y),
    );
    final before = MatrixUtils.transformPoint(fromFrame, Offset(prevX, prevY));
    final bin = ((now.dx - _left) / binWidth).floor();
    if (bin < 0 || bin >= _tops.length) return false;
    final top = _tops[bin];
    if (top.isNaN) return false;
    final surface = top - _depths[bin];
    if (before.dy > surface || now.dy < surface) return false;
    final amount = flake.size * 0.07 * catchScale;
    _add(bin, amount);
    _add(bin - 1, amount * 0.5);
    _add(bin + 1, amount * 0.5);
    return true;
  }

  void knock(double localX, double radius, {double direction = 0}) {
    if (_depths.isEmpty) return;
    final from = max(0, ((localX - radius - _left) / binWidth).floor());
    final to = min(
      _depths.length - 1,
      ((localX + radius - _left) / binWidth).ceil(),
    );
    var removed = 0.0;
    for (var bin = from; bin <= to; bin++) {
      final depth = _depths[bin];
      if (depth <= 0) continue;
      removed += depth;
      _depths[bin] = 0;
      if (removed > 2.5) {
        removed = 0;
        _spill(bin, direction: direction);
      }
    }
    if (removed > 0.8) _spill(from, direction: direction);
    notifyListeners();
  }

  void settle(double dt) {
    _sinceSettle += dt;
    if (_sinceSettle < _settleInterval) return;
    final elapsed = _sinceSettle;
    _sinceSettle = 0;
    final rate = min<double>(1, elapsed * 6);
    for (var bin = 0; bin < _depths.length; bin++) {
      if (_depths[bin] <= 0.05) continue;
      for (final next in [bin - 1, bin + 1]) {
        final outside = next < 0 || next >= _depths.length || _tops[next].isNaN;
        final here = _tops[bin] - _depths[bin];
        if (outside) {
          if (_depths[bin] > _repose + _minMove) {
            final moved = (_depths[bin] - _repose) * rate;
            _depths[bin] -= moved;
            _overflow[bin] = (_overflow[bin] ?? 0) + moved;
            _dirty = true;
          }
          continue;
        }
        final there = _tops[next] - _depths[next];
        final drop = there - here - _repose;
        if (drop <= _minMove) continue;
        final moved = min(_depths[bin], drop / 2 * rate);
        _depths[bin] -= moved;
        _depths[next] += moved;
        _dirty = true;
      }
    }
    for (final entry in _overflow.entries.toList()) {
      if (entry.value >= 2.5) {
        _overflow.remove(entry.key);
        _spill(entry.key);
      }
    }
    if (_dirty) {
      _dirty = false;
      notifyListeners();
    }
  }

  void _add(int bin, double amount) {
    if (bin < 0 || bin >= _depths.length || _tops[bin].isNaN) return;
    final room = maxDepth - _depths[bin];
    final kept = min(room, amount);
    _depths[bin] += kept;
    if (amount > kept) {
      _overflow[bin] = (_overflow[bin] ?? 0) + amount - kept;
    }
    _dirty = true;
  }

  void _spill(int bin, {double direction = 0}) {
    final toFrame = _toFrame;
    final scene = controller;
    if (toFrame == null || scene == null || bin < 0 || bin >= _tops.length) {
      return;
    }
    final top = _tops[bin].isNaN ? 0.0 : _tops[bin];
    scene.spawnClump(
      MatrixUtils.transformPoint(
        toFrame,
        Offset(_left + (bin + 0.5) * binWidth, top - 2),
      ),
      direction: direction,
    );
  }
}

class _FlakePainter extends CustomPainter {
  _FlakePainter(this.controller) : super(repaint: controller);

  final SnowController controller;
  final _paint = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    final flakes = controller.flakes;
    if (flakes.isEmpty) return;
    const cell = SnowController._cell;
    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final colors = <Color>[];
    for (final flake in flakes) {
      transforms.add(
        RSTransform.fromComponents(
          rotation: flake.rotation,
          scale: flake.size / cell,
          anchorX: cell / 2,
          anchorY: cell / 2,
          translateX: flake.x,
          translateY: flake.y,
        ),
      );
      rects.add(Rect.fromLTWH(flake.sprite * cell, 0, cell, cell));
      colors.add(controller.color.withValues(alpha: flake.opacity));
    }
    canvas.drawAtlas(
      controller.sprites,
      transforms,
      rects,
      colors,
      BlendMode.modulate,
      null,
      _paint,
    );
  }

  @override
  bool shouldRepaint(_FlakePainter oldDelegate) =>
      oldDelegate.controller != controller;
}

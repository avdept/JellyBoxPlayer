import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/app_font.dart';
import 'package:jplayer/src/core/playlist_cover/cover_icons.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';

const playlistCoverRenderSize = 1024;

Future<Uint8List> renderPlaylistCover(
  PlaylistCoverDesign design, {
  int size = playlistCoverRenderSize,
}) async {
  final recorder = ui.PictureRecorder();
  PlaylistCoverPainter(
    design,
  ).paint(Canvas(recorder), Size.square(size.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

class PlaylistCoverPainter extends CustomPainter {
  const PlaylistCoverPainter(this.design, {this.decorations = true});

  final PlaylistCoverDesign design;
  final bool decorations;

  CoverPalette get _palette => design.palette;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (!side.isFinite || side <= 0) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & Size.square(side))
      ..drawRect(
        Offset.zero & Size.square(side),
        Paint()..color = _palette.background,
      )
      ..save()
      ..scale(side);
    _paintShapes(canvas, _Dice(design.seed));
    canvas.restore();
    if (decorations) {
      final title = _layoutTitle(side);
      if (title != null) _paintScrim(canvas, side, title);
      _paintIcon(canvas, side);
      if (title != null) {
        title.$1.paint(canvas, title.$2);
        title.$1.dispose();
      }
    }
    canvas.restore();
  }

  Paint _fill(int index, {double alpha = 1}) => Paint()
    ..isAntiAlias = true
    ..color = _palette.shape(index).withValues(alpha: alpha);

  void _paintShapes(Canvas canvas, _Dice dice) {
    switch (design.shape) {
      case CoverShape.orbs:
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(
            Offset(dice.between(0.1, 0.9), dice.between(0.1, 0.9)),
            dice.between(0.25, 0.45),
            _fill(i, alpha: 0.92),
          );
        }
      case CoverShape.arcs:
        final corner = _corner(dice.next(4));
        final offset = dice.next(3);
        for (var i = 0; i < 6; i++) {
          canvas.drawCircle(corner, 1.45 - i * 0.24, _fill(i + offset));
        }
      case CoverShape.stripes:
        canvas
          ..save()
          ..translate(0.5, 0.5)
          ..rotate(dice.between(-1, -0.45))
          ..translate(-0.5, -0.5);
        var x = -0.6;
        var index = dice.next(3);
        while (x < 1.6) {
          final width = dice.between(0.07, 0.22);
          canvas.drawRect(
            Rect.fromLTWH(x, -0.6, width, 2.2),
            _fill(index++),
          );
          x += width + dice.between(0.03, 0.16);
        }
        canvas.restore();
      case CoverShape.blocks:
        for (var row = 0; row < 2; row++) {
          for (var column = 0; column < 2; column++) {
            _paintBlock(
              canvas,
              Rect.fromLTWH(column * 0.5, row * 0.5, 0.5, 0.5),
              dice,
            );
          }
        }
      case CoverShape.rings:
        final center = Offset(dice.between(0.2, 0.8), dice.between(0.2, 0.8));
        final width = dice.between(0.045, 0.075);
        final offset = dice.next(3);
        canvas.drawCircle(center, 0.08, _fill(offset));
        for (var i = 1; i < 12; i++) {
          canvas.drawCircle(
            center,
            0.08 + i * width * 1.6,
            _fill(i + offset)
              ..style = PaintingStyle.stroke
              ..strokeWidth = width,
          );
        }
      case CoverShape.waves:
        for (var i = 0; i < 4; i++) {
          final base = 0.3 + i * 0.18;
          final amplitude = dice.between(0.03, 0.08);
          final frequency = dice.between(1, 2.5) * pi * 2;
          final phase = dice.between(0, pi * 2);
          final path = Path()..moveTo(0, 1);
          for (var step = 0; step <= 48; step++) {
            final x = step / 48;
            path.lineTo(x, base + sin(x * frequency + phase) * amplitude);
          }
          path
            ..lineTo(1, 1)
            ..close();
          canvas.drawPath(path, _fill(i));
        }
      case CoverShape.peaks:
        for (var i = 0; i < 4; i++) {
          final left = dice.between(-0.4, 0.5);
          final width = dice.between(0.7, 1.2);
          final top = 0.2 + i * 0.12 + dice.between(0, 0.12);
          canvas.drawPath(
            Path()
              ..moveTo(left, 1)
              ..lineTo(left + width * dice.between(0.35, 0.65), top)
              ..lineTo(left + width, 1)
              ..close(),
            _fill(i),
          );
        }
      case CoverShape.dots:
        for (var row = 0; row < 5; row++) {
          for (var column = 0; column < 5; column++) {
            canvas.drawCircle(
              Offset(0.1 + column * 0.2, 0.1 + row * 0.2),
              dice.between(0.025, 0.09),
              _fill(dice.next(3)),
            );
          }
        }
      case CoverShape.sunburst:
        _paintSunburst(canvas, dice);
      case CoverShape.zigzag:
        _paintZigzag(canvas, dice);
    }
  }

  void _paintSunburst(Canvas canvas, _Dice dice) {
    final center = Offset(dice.between(0.15, 0.85), dice.between(0.55, 1.1));
    final rays = 14 + dice.next(4) * 2;
    final sweep = pi * 2 / rays;
    final turn = dice.between(0, sweep);
    final reach = Rect.fromCircle(center: center, radius: 2);
    final offset = dice.next(3);
    for (var i = 0; i < rays; i++) {
      if (i.isOdd) continue;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..arcTo(reach, turn + i * sweep, sweep, false)
          ..close(),
        _fill(offset + i ~/ 2),
      );
    }
    canvas
      ..drawCircle(center, dice.between(0.2, 0.28), _fill(offset + 1))
      ..drawCircle(center, dice.between(0.08, 0.14), _fill(offset + 2));
  }

  void _paintZigzag(Canvas canvas, _Dice dice) {
    final height = dice.between(0.12, 0.18);
    final amplitude = dice.between(0.05, 0.09);
    final period = dice.between(0.2, 0.34);
    final offset = dice.next(4);
    var index = 0;
    for (var top = -amplitude - height; top < 1; top += height) {
      final slot = (offset + index++) % 4;
      if (slot == 3) continue;
      final points = [
        for (var step = 0; step * period / 2 <= 1 + period * 2; step++)
          Offset(
            step * period / 2 - period,
            top + (step.isEven ? 0 : amplitude),
          ),
      ];
      final path = Path()
        ..addPolygon([
          ...points,
          for (final point in points.reversed) point.translate(0, height),
        ], true);
      canvas.drawPath(path, _fill(slot));
    }
  }

  void _paintBlock(Canvas canvas, Rect cell, _Dice dice) {
    final base = dice.next(3);
    if (dice.chance(0.5)) canvas.drawRect(cell, _fill(base));
    final paint = _fill(base + 1 + dice.next(2));
    canvas
      ..save()
      ..clipRect(cell);
    switch (dice.next(4)) {
      case 0:
        final corner = _corner(dice.next(4));
        canvas.drawCircle(
          Offset(
            cell.left + corner.dx * cell.width,
            cell.top + corner.dy * cell.height,
          ),
          cell.width,
          paint,
        );
      case 1:
        final side = dice.next(4);
        final center = switch (side) {
          0 => cell.topCenter,
          1 => cell.centerRight,
          2 => cell.bottomCenter,
          _ => cell.centerLeft,
        };
        canvas.drawCircle(center, cell.width / 2, paint);
      case 2:
        canvas.drawCircle(cell.center, cell.width * 0.38, paint);
      default:
        final corners = [
          cell.topLeft,
          cell.topRight,
          cell.bottomRight,
          cell.bottomLeft,
        ];
        final skip = dice.next(4);
        final path = Path();
        var first = true;
        for (var i = 0; i < 4; i++) {
          if (i == skip) continue;
          first
              ? path.moveTo(corners[i].dx, corners[i].dy)
              : path.lineTo(corners[i].dx, corners[i].dy);
          first = false;
        }
        canvas.drawPath(path..close(), paint);
    }
    canvas.restore();
  }

  static Offset _corner(int index) => switch (index) {
    0 => Offset.zero,
    1 => const Offset(1, 0),
    2 => const Offset(1, 1),
    _ => const Offset(0, 1),
  };

  void _paintIcon(Canvas canvas, double side) {
    final icon = coverIcons[design.icon];
    if (icon == null) return;
    final titled = design.showsTitle;
    final size = titled ? side * 0.2 : side * 0.42;
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size,
          height: 1,
          color: _palette.text,
          shadows: _shadows(side),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final padding = side * 0.07;
    final offset = !titled
        ? Offset(side - painter.width, side - painter.height) / 2
        : design.placement == CoverTitlePlacement.top
        ? Offset(
            side - padding - painter.width,
            side - padding - painter.height,
          )
        : Offset(side - padding - painter.width, padding);
    painter
      ..paint(canvas, offset)
      ..dispose();
  }

  (TextPainter, Offset)? _layoutTitle(double side) {
    if (!design.showsTitle) return null;
    final padding = side * 0.08;
    final maxWidth = side - padding * 2;
    final centered = design.placement == CoverTitlePlacement.center;
    TextPainter? painter;
    final scale = design.titleScale;
    final maxHeight = side * min(0.42 * scale, 0.84);
    for (var size = side * 0.2 * scale; size >= side * 0.03; size *= 0.92) {
      painter?.dispose();
      painter = TextPainter(
        text: TextSpan(
          text: design.title.trim(),
          style: TextStyle(
            fontFamily: _fontFamily(design.font),
            fontWeight: FontWeight.w700,
            fontSize: size,
            height: 1.05,
            letterSpacing: -size * 0.02,
            color: _palette.text,
            shadows: _shadows(side),
          ),
        ),
        textAlign: centered ? TextAlign.center : TextAlign.start,
        textDirection: TextDirection.ltr,
        maxLines: 4,
        ellipsis: '…',
      )..layout(maxWidth: maxWidth);
      if (!painter.didExceedMaxLines &&
          painter.height <= maxHeight &&
          painter.width <= maxWidth &&
          !_breaksWords(painter)) {
        break;
      }
    }
    final title = painter!;
    final offset = switch (design.placement) {
      CoverTitlePlacement.top => Offset(padding, padding),
      CoverTitlePlacement.center => Offset(
        (side - title.width) / 2,
        (side - title.height) / 2,
      ),
      _ => Offset(padding, side - padding - title.height),
    };
    return (title, offset);
  }

  bool _breaksWords(TextPainter painter) {
    final words = design.title.trim().split(RegExp(r'\s+')).length;
    return painter.computeLineMetrics().length > words;
  }

  void _paintScrim(Canvas canvas, double side, (TextPainter, Offset) title) {
    final (painter, offset) = title;
    final background = _palette.background;
    final reach = side * 0.12;
    switch (design.placement) {
      case CoverTitlePlacement.top:
        final bottom = offset.dy + painter.height + reach;
        canvas.drawRect(
          Rect.fromLTWH(0, 0, side, bottom),
          Paint()
            ..shader = ui.Gradient.linear(
              Offset.zero,
              Offset(0, bottom),
              [
                background.withValues(alpha: 0.8),
                background.withValues(alpha: 0.55),
                background.withValues(alpha: 0),
              ],
              const [0, 0.6, 1],
            ),
        );
      case CoverTitlePlacement.center:
        final center = offset + Offset(painter.width, painter.height) / 2;
        final radius = max(painter.width, painter.height) / 2 + reach;
        canvas.drawRect(
          Offset.zero & Size.square(side),
          Paint()
            ..shader = ui.Gradient.radial(
              center,
              radius,
              [
                background.withValues(alpha: 0.7),
                background.withValues(alpha: 0),
              ],
              const [0.45, 1],
            ),
        );
      case CoverTitlePlacement.bottom:
      case CoverTitlePlacement.none:
        final top = offset.dy - reach;
        canvas.drawRect(
          Rect.fromLTWH(0, top, side, side - top),
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(0, top),
              Offset(0, side),
              [
                background.withValues(alpha: 0),
                background.withValues(alpha: 0.55),
                background.withValues(alpha: 0.8),
              ],
              const [0, 0.4, 1],
            ),
        );
    }
  }

  List<Shadow> _shadows(double side) => [
    Shadow(
      color: _palette.background.withValues(alpha: 0.45),
      blurRadius: side * 0.025,
    ),
  ];

  static String _fontFamily(AppFont font) => switch (font) {
    AppFont.gilroy => FontFamily.gilroy,
    AppFont.inter => FontFamily.inter,
    AppFont.onest => FontFamily.onest,
    AppFont.montserrat => FontFamily.montserrat,
    AppFont.archivo => FontFamily.archivo,
  };

  @override
  bool shouldRepaint(PlaylistCoverPainter oldDelegate) =>
      oldDelegate.design != design || oldDelegate.decorations != decorations;
}

class _Dice {
  _Dice(int seed) : _random = Random(seed);

  final Random _random;

  double between(double min, double max) =>
      min + _random.nextDouble() * (max - min);

  int next(int max) => _random.nextInt(max);

  bool chance(double probability) => _random.nextDouble() < probability;
}

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/enums/app_font.dart';

enum CoverShape {
  orbs,
  arcs,
  stripes,
  blocks,
  rings,
  waves,
  peaks,
  dots,
  sunburst,
  zigzag,
}

enum CoverTitlePlacement { none, top, center, bottom }

const coverTitleScaleMin = 0.6;
const coverTitleScaleMax = 1.8;

@immutable
class CoverPalette {
  const CoverPalette({
    required this.background,
    required this.shapes,
    required this.text,
  });

  factory CoverPalette.fromJson(Map<String, dynamic> json) => CoverPalette(
    background: Color(json['background'] as int),
    shapes: [for (final value in json['shapes'] as List) Color(value as int)],
    text: Color(json['text'] as int),
  );

  final Color background;
  final List<Color> shapes;
  final Color text;

  Color shape(int index) =>
      shapes.isEmpty ? text : shapes[index % shapes.length];

  Map<String, dynamic> toJson() => {
    'background': background.toARGB32(),
    'shapes': [for (final color in shapes) color.toARGB32()],
    'text': text.toARGB32(),
  };

  @override
  bool operator ==(Object other) =>
      other is CoverPalette &&
      other.background == background &&
      other.text == text &&
      listEquals(other.shapes, shapes);

  @override
  int get hashCode => Object.hash(background, text, Object.hashAll(shapes));
}

const coverPalettes = [
  CoverPalette(
    background: Color(0xFF1B1B3A),
    shapes: [Color(0xFFF2545B), Color(0xFFF3B61F), Color(0xFF6C63FF)],
    text: Color(0xFFFFFFFF),
  ),
  CoverPalette(
    background: Color(0xFFF4EDE1),
    shapes: [Color(0xFFE4572E), Color(0xFF29335C), Color(0xFFF3A712)],
    text: Color(0xFF1D1D1D),
  ),
  CoverPalette(
    background: Color(0xFF0E3B43),
    shapes: [Color(0xFF3DA5D9), Color(0xFF73BFB8), Color(0xFFFEC601)],
    text: Color(0xFFFFFFFF),
  ),
  CoverPalette(
    background: Color(0xFFFF6B6B),
    shapes: [Color(0xFFFFD93D), Color(0xFF6BCB77), Color(0xFF4D96FF)],
    text: Color(0xFFFFFFFF),
  ),
  CoverPalette(
    background: Color(0xFF111111),
    shapes: [Color(0xFF2B2B2B), Color(0xFF4A4A4A), Color(0xFFE8E8E8)],
    text: Color(0xFFFFFFFF),
  ),
  CoverPalette(
    background: Color(0xFFEDE6F7),
    shapes: [Color(0xFFF4A6B8), Color(0xFFFFD27F), Color(0xFF8ED1BF)],
    text: Color(0xFF3B3355),
  ),
  CoverPalette(
    background: Color(0xFF2D1E2F),
    shapes: [Color(0xFFB33951), Color(0xFFE3D081), Color(0xFF54778F)],
    text: Color(0xFFF7F3E3),
  ),
  CoverPalette(
    background: Color(0xFF1F4E3D),
    shapes: [Color(0xFF8DB580), Color(0xFFF2CC8F), Color(0xFFE07A5F)],
    text: Color(0xFFF4F1DE),
  ),
  CoverPalette(
    background: Color(0xFF0B132B),
    shapes: [Color(0xFF1C2541), Color(0xFF3A506B), Color(0xFF5BC0BE)],
    text: Color(0xFFFFFFFF),
  ),
  CoverPalette(
    background: Color(0xFFFFB400),
    shapes: [Color(0xFFFF5A5F), Color(0xFF2E294E), Color(0xFFFFFFFF)],
    text: Color(0xFF2E294E),
  ),
  CoverPalette(
    background: Color(0xFF2A1418),
    shapes: [Color(0xFFC9505C), Color(0xFF8C2D39), Color(0xFFE8B4A8)],
    text: Color(0xFFF7EDEA),
  ),
  CoverPalette(
    background: Color(0xFF141A28),
    shapes: [Color(0xFFC9A86A), Color(0xFF2C4876), Color(0xFFE9DCC0)],
    text: Color(0xFFF4EEDF),
  ),
  CoverPalette(
    background: Color(0xFF11201A),
    shapes: [Color(0xFF86BC9E), Color(0xFF1F5C45), Color(0xFFE4D8B4)],
    text: Color(0xFFF1EEE2),
  ),
  CoverPalette(
    background: Color(0xFF1F1629),
    shapes: [Color(0xFFB896D8), Color(0xFF5B3B84), Color(0xFFE7D9F2)],
    text: Color(0xFFF5EFFA),
  ),
  CoverPalette(
    background: Color(0xFF101821),
    shapes: [Color(0xFF9CC1E0), Color(0xFF2F5D8A), Color(0xFFE6F0F8)],
    text: Color(0xFFFFFFFF),
  ),
  CoverPalette(
    background: Color(0xFFF4F4F5),
    shapes: [Color(0xFFE2001A), Color(0xFF141414), Color(0xFFBDBDC2)],
    text: Color(0xFF141414),
  ),
  CoverPalette(
    background: Color(0xFFF6F0E6),
    shapes: [Color(0xFFE8601C), Color(0xFFB84A16), Color(0xFF3B2A20)],
    text: Color(0xFF2B1D14),
  ),
];

@immutable
class PlaylistCoverDesign {
  const PlaylistCoverDesign({
    required this.palette,
    this.shape = CoverShape.orbs,
    this.seed = 0,
    this.title = '',
    this.placement = CoverTitlePlacement.bottom,
    this.font = AppFont.gilroy,
    this.icon,
    this.titleScale = 1,
  });

  factory PlaylistCoverDesign.initial(String title, {int seed = 0}) =>
      PlaylistCoverDesign(
        palette: coverPalettes[seed.abs() % coverPalettes.length],
        shape: CoverShape.values[seed.abs() % CoverShape.values.length],
        seed: seed,
        title: title,
      );

  factory PlaylistCoverDesign.fromJson(Map<String, dynamic> json) =>
      PlaylistCoverDesign(
        palette: CoverPalette.fromJson(
          json['palette'] as Map<String, dynamic>,
        ),
        shape: _byName(CoverShape.values, json['shape']) ?? CoverShape.orbs,
        seed: json['seed'] as int? ?? 0,
        title: json['title'] as String? ?? '',
        placement:
            _byName(CoverTitlePlacement.values, json['placement']) ??
            CoverTitlePlacement.bottom,
        font: _byName(AppFont.values, json['font']) ?? AppFont.gilroy,
        icon: json['icon'] as String?,
        titleScale: ((json['titleScale'] as num?)?.toDouble() ?? 1).clamp(
          coverTitleScaleMin,
          coverTitleScaleMax,
        ),
      );

  final CoverPalette palette;
  final CoverShape shape;
  final int seed;
  final String title;
  final CoverTitlePlacement placement;
  final AppFont font;
  final String? icon;
  final double titleScale;

  bool get showsTitle =>
      placement != CoverTitlePlacement.none && title.trim().isNotEmpty;

  PlaylistCoverDesign copyWith({
    CoverPalette? palette,
    CoverShape? shape,
    int? seed,
    String? title,
    CoverTitlePlacement? placement,
    AppFont? font,
    String? Function()? icon,
    double? titleScale,
  }) => PlaylistCoverDesign(
    palette: palette ?? this.palette,
    shape: shape ?? this.shape,
    seed: seed ?? this.seed,
    title: title ?? this.title,
    placement: placement ?? this.placement,
    font: font ?? this.font,
    icon: icon != null ? icon() : this.icon,
    titleScale: titleScale ?? this.titleScale,
  );

  Map<String, dynamic> toJson() => {
    'version': 1,
    'palette': palette.toJson(),
    'shape': shape.name,
    'seed': seed,
    'title': title,
    'placement': placement.name,
    'font': font.name,
    'icon': icon,
    'titleScale': titleScale,
  };

  @override
  bool operator ==(Object other) =>
      other is PlaylistCoverDesign &&
      other.palette == palette &&
      other.shape == shape &&
      other.seed == seed &&
      other.title == title &&
      other.placement == placement &&
      other.font == font &&
      other.icon == icon &&
      other.titleScale == titleScale;

  @override
  int get hashCode => Object.hash(
    palette,
    shape,
    seed,
    title,
    placement,
    font,
    icon,
    titleScale,
  );

  static T? _byName<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

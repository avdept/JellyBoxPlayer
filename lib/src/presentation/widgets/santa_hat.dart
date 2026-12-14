import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jplayer/src/domain/providers/seasonal_effects_provider.dart';

const _santaHatSvg = '''
<svg viewBox="0 0 120 100" xmlns="http://www.w3.org/2000/svg">
<path d="M16 80 C18 48 36 18 64 12 C84 8 100 18 106 46 C98 38 88 36 80 42 C88 54 94 68 96 80 Z" fill="#C8102E" stroke="#4A0611" stroke-width="3" stroke-linejoin="round"/>
<path d="M80 42 C88 54 94 68 96 80 L84 80 C82 66 78 54 72 46 C74 44 77 42 80 42 Z" fill="#8E0B21"/>
<path d="M30 62 C34 44 46 28 62 22" fill="none" stroke="#E8475F" stroke-width="4" stroke-linecap="round"/>
<rect x="8" y="70" width="96" height="24" rx="12" fill="#F6F6F6" stroke="#4A0611" stroke-width="3"/>
<path d="M14 86 C40 92 72 92 98 86" fill="none" stroke="#D5DAE1" stroke-width="4" stroke-linecap="round"/>
<circle cx="106" cy="46" r="11" fill="#F6F6F6" stroke="#4A0611" stroke-width="3"/>
<circle cx="109" cy="49" r="5" fill="#D5DAE1"/>
</svg>
''';

class SantaHat extends StatelessWidget {
  const SantaHat({required this.width, super.key});

  final double width;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.string(_santaHatSvg, width: width, height: width * 100 / 120);
}

class SeasonalHat extends ConsumerWidget {
  const SeasonalHat({
    required this.child,
    required this.hatWidth,
    this.top = 0,
    this.right = 0,
    this.angle = pi / 6,
    super.key,
  });

  final Widget child;
  final double hatWidth;
  final double top;
  final double right;
  final double angle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(seasonalEffectProvider(SeasonalEffect.santaHat))) {
      return child;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: top,
          right: right,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: angle,
              child: SantaHat(width: hatWidth),
            ),
          ),
        ),
      ],
    );
  }
}

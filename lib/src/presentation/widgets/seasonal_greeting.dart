import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/seasonal_effects_provider.dart';
import 'package:jplayer/src/presentation/widgets/confetti_burst.dart';

class SeasonalGreeting extends ConsumerStatefulWidget {
  const SeasonalGreeting({this.horizontalPadding = 0, super.key});

  final double horizontalPadding;

  @override
  ConsumerState<SeasonalGreeting> createState() => _SeasonalGreetingState();
}

class _SeasonalGreetingState extends ConsumerState<SeasonalGreeting> {
  @override
  Widget build(BuildContext context) {
    if (ref.watch(seasonalEffectProvider(SeasonalEffect.confetti))) {
      _celebrate();
    }
    final occasion = ref.watch(seasonalGreetingProvider);
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: occasion == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: EdgeInsets.fromLTRB(
                widget.horizontalPadding,
                8,
                widget.horizontalPadding,
                16,
              ),
              child: _card(context, occasion),
            ),
    );
  }

  void _celebrate() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && claimSeasonalConfetti(ref.read)) ConfettiBurst.show(context);
  });

  Widget _card(BuildContext context, SeasonalOccasion occasion) {
    final theme = Theme.of(context);
    final (title, message) = _copy(
      occasion,
      ref.watch(seasonalEffectsProvider).date.year,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
        child: Row(
          children: [
            Icon(
              _icon(occasion),
              size: 32,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(message, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Dismiss',
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => dismissSeasonalGreeting(ref.read),
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(SeasonalOccasion occasion) => switch (occasion) {
    SeasonalOccasion.christmasEve => Icons.park,
    SeasonalOccasion.newYearsEve => Icons.nightlife,
  };

  static const _hello = "Hi, it's Alex, the developer of JellyBox.";

  (String, String) _copy(
    SeasonalOccasion occasion,
    int year,
  ) => switch (occasion) {
    SeasonalOccasion.christmasEve => (
      'Merry Christmas Eve',
      '$_hello I hope tonight is calm, warm and full of good music. '
          'Thank you for having JellyBox with you.',
    ),
    SeasonalOccasion.newYearsEve => (
      'Last day of $year',
      '$_hello Pick a good song for midnight, '
          'and thank you for being part of this year with me.',
    ),
  };
}

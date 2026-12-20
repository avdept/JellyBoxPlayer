import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/entypo_icons.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/lyrics_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/themes/color_scheme_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/audio_quality_badge.dart';
import 'package:jplayer/src/presentation/widgets/aurora_background.dart';
import 'package:jplayer/src/presentation/widgets/flip_panel.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/keep_screen_awake.dart';
import 'package:jplayer/src/presentation/widgets/lyrics_overlay.dart';
import 'package:jplayer/src/presentation/widgets/now_playing_queue_view.dart';
import 'package:jplayer/src/presentation/widgets/play_pause_button.dart';
import 'package:jplayer/src/presentation/widgets/player_animated_cover.dart';
import 'package:jplayer/src/presentation/widgets/position_labels.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';
import 'package:jplayer/src/presentation/widgets/skip_aware_artwork.dart';
import 'package:jplayer/src/presentation/widgets/snowfall.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';

const List<DeviceOrientation> _portraitOrientations = [
  DeviceOrientation.portraitUp,
];
const List<DeviceOrientation> _phoneOrientations = [
  DeviceOrientation.portraitUp,
  DeviceOrientation.landscapeLeft,
  DeviceOrientation.landscapeRight,
];
const List<DeviceOrientation> _systemOrientations = [];

bool get supportsLandscapePlayer =>
    !kIsWeb && !TvMode.isTv && (Platform.isAndroid || Platform.isIOS);

bool get locksIdlePhonesToPortrait =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

bool isPhoneSize(Size size) => DeviceType.fromScreenSize(size).isMobile;

final landscapePlayerCollapsedProvider = StateProvider<bool>((ref) => false);

enum _Panel { player, lyrics, queue }

const double _artworkInset = 14;
const double _pausedArtworkScale = 0.92;
const double _tapTargetOverhang = 12;
const double _dimmedPanelButtons = 0.45;

class LandscapePlayerScope extends ConsumerStatefulWidget {
  const LandscapePlayerScope({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LandscapePlayerScope> createState() =>
      _LandscapePlayerScopeState();
}

class _LandscapePlayerScopeState extends ConsumerState<LandscapePlayerScope>
    with WidgetsBindingObserver {
  List<DeviceOrientation>? _appliedOrientations;
  bool _showsPlayer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    if (!_showsPlayer) return false;
    ref.read(landscapePlayerCollapsedProvider.notifier).state = true;
    return true;
  }

  void _applyOrientations(List<DeviceOrientation> orientations) {
    if (identical(_appliedOrientations, orientations)) return;
    _appliedOrientations = orientations;
    unawaited(SystemChrome.setPreferredOrientations(orientations));
  }

  void _expandAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) {
      ref.read(landscapePlayerCollapsedProvider.notifier).state = false;
    }
  });

  @override
  Widget build(BuildContext context) {
    if (!isPhoneSize(MediaQuery.sizeOf(context))) {
      _applyOrientations(_systemOrientations);
      _showsPlayer = false;
      return widget.child;
    }

    final hasSong = ref.watch(
      barMediaItemProvider.select((song) => song != null),
    );
    _applyOrientations(
      !locksIdlePhonesToPortrait
          ? _systemOrientations
          : hasSong
          ? _phoneOrientations
          : _portraitOrientations,
    );

    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final collapsed = ref.watch(landscapePlayerCollapsedProvider);
    if (collapsed && !(hasSong && isLandscape)) _expandAfterFrame();
    _showsPlayer = hasSong && isLandscape && !collapsed;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_showsPlayer) const Positioned.fill(child: LandscapePlayer()),
      ],
    );
  }
}

class LandscapePlayer extends StatelessWidget {
  const LandscapePlayer({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
    builder: (context, opacity, child) =>
        Opacity(opacity: opacity, child: child),
    child: HeroControllerScope.none(
      child: Navigator(
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, animation, secondaryAnimation) =>
              const _LandscapePlayerView(),
        ),
      ),
    ),
  );
}

class _LandscapePlayerView extends ConsumerStatefulWidget {
  const _LandscapePlayerView();

  @override
  ConsumerState<_LandscapePlayerView> createState() =>
      _LandscapePlayerViewState();
}

class _LandscapePlayerViewState extends ConsumerState<_LandscapePlayerView> {
  final _isPlaying = ValueNotifier<bool>(false);
  late ThemeData _theme;
  _Panel _panel = _Panel.player;

  @override
  void initState() {
    super.initState();
    _isPlaying.value = ref.read(barPlayingProvider);
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = Theme.of(context);
  }

  @override
  void dispose() {
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      ),
    );
    _isPlaying.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      barPlayingProvider,
      (_, isPlaying) => _isPlaying.value = isPlaying,
    );

    final colorScheme =
        ref.watch(artworkSchemeProvider).valueOrNull ?? _theme.colorScheme;
    final song = ref.watch(barMediaItemProvider);

    return Theme(
      data: _theme.copyWith(colorScheme: colorScheme),
      child: SnowScene(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: _theme.scaffoldBackgroundColor),
            AuroraBackground(
              animate: ref.watch(animationSpeedProvider).isAnimated,
            ),
            const SnowfallLayer(),
            KeepScreenAwake(
              force:
                  _panel == _Panel.lyrics &&
                  ref.watch(currentSongHasLyricsProvider),
            ),
            Material(
              type: MaterialType.transparency,
              child: SafeArea(
                minimum: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _artwork(song),
                    const SizedBox(width: 28),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: _artworkInset,
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) => Center(
                            child: SizedBox(
                              height:
                                  constraints.maxHeight * _pausedArtworkScale +
                                  _tapTargetOverhang * 2,
                              child: _details(song, colorScheme),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _artwork(MediaItem? song) => ValueListenableBuilder<bool>(
    valueListenable: _isPlaying,
    builder: (context, isPlaying, child) => AnimatedScale(
      scale: isPlaying ? 1 : _pausedArtworkScale,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      child: child,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: _artworkInset),
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: PlayerAnimatedCover(
              key: ValueKey(song?.id),
              song: song,
              setting: AppSetting.animatedCoversLandscape,
              enabled:
                  song != null &&
                  ref.watch(
                        settledMediaItemProvider.select((item) => item?.id),
                      ) ==
                      song.id,
              child: SkipAwareArtwork(
                child: Image(
                  image: ref
                      .watch(imageServiceProvider)
                      .artworkImage(song?.artUri),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Image.asset(Images.album, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Color get _foreground => _theme.colorScheme.onPrimary;

  void _showPanel(_Panel panel) =>
      setState(() => _panel = _panel == panel ? _Panel.player : panel);

  Widget _details(MediaItem? song, ColorScheme colorScheme) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: FlipPanel(
          side: switch (_panel) {
            _Panel.player => FlipSide.front,
            _Panel.lyrics => FlipSide.left,
            _Panel.queue => FlipSide.right,
          },
          front: _nowPlayingFace(song, colorScheme),
          left: LyricsView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: _foreground,
          ),
          right: const NowPlayingQueueView(
            padding: EdgeInsets.symmetric(vertical: 8),
          ),
        ),
      ),
      _panelButtons(),
    ],
  );

  Widget _nowPlayingFace(MediaItem? song, ColorScheme colorScheme) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              song?.title ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: _foreground,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _likeButton(),
        ],
      ),
      Text(
        song?.artist ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 15,
          height: 1.2,
          color: _foreground.withValues(alpha: 0.75),
        ),
      ),
      Expanded(child: Center(child: _transport(song, colorScheme))),
    ],
  );

  Widget _transport(MediaItem? song, ColorScheme colorScheme) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const PositionSlider.bar(),
      PositionLabels.bar(
        fontSize: 12,
        middle: NowPlayingQualityBadge(textColor: _foreground),
      ),
      const SizedBox(height: 12),
      IconTheme.merge(
        data: const IconThemeData(size: 34),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _prevTrackButton(),
            const SizedBox(width: 20),
            SizedBox.square(
              dimension: 68,
              child: _playPauseButton(colorScheme),
            ),
            const SizedBox(width: 20),
            _nextTrackButton(),
          ],
        ),
      ),
    ],
  );

  Widget _panelButtons() => AnimatedOpacity(
    opacity: _panel == _Panel.lyrics ? _dimmedPanelButtons : 1,
    duration: const Duration(milliseconds: 200),
    child: IconTheme.merge(
      data: const IconThemeData(size: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_lyricsButton(), _collapseButton(), _queueButton()],
      ),
    ),
  );

  Widget _collapseButton() => HoverIconButton(
    onPressed: () =>
        ref.read(landscapePlayerCollapsedProvider.notifier).state = true,
    color: _foreground,
    iconSize: 28,
    tooltip: S.of(context).closePlayer,
    icon: const Icon(Icons.keyboard_arrow_down),
  );

  Widget _lyricsButton() => Consumer(
    builder: (context, ref, _) {
      final hasLyrics = ref.watch(currentSongHasLyricsProvider);
      final isLookingUp = ref.watch(lyricsLookupPendingProvider);
      return HoverIconButton(
        onPressed: hasLyrics || _panel == _Panel.lyrics
            ? () => _showPanel(_Panel.lyrics)
            : null,
        color: _foreground,
        disabledColor: _foreground.withValues(alpha: 0.3),
        iconSize: 24,
        tooltip: switch ((hasLyrics, isLookingUp)) {
          (true, _) => S.of(context).lyrics,
          (false, true) => S.of(context).lookingForLyrics,
          (false, false) => S.of(context).noLyricsForThisTrack,
        },
        icon: isLookingUp
            ? const LyricsLookupIndicator(icon: Icon(Icons.lyrics_outlined))
            : const Icon(Icons.lyrics_outlined),
        selectedIcon: isLookingUp
            ? const LyricsLookupIndicator(icon: Icon(Icons.lyrics))
            : const Icon(Icons.lyrics),
        isSelected: _panel == _Panel.lyrics,
      );
    },
  );

  Widget _queueButton() => HoverIconButton(
    onPressed: () => _showPanel(_Panel.queue),
    color: _foreground,
    iconSize: 24,
    tooltip: _panel == _Panel.queue
        ? S.of(context).hideQueue
        : S.of(context).queue,
    icon: const Icon(Icons.queue_music),
    selectedIcon: const Icon(Icons.queue_music),
    isSelected: _panel == _Panel.queue,
  );

  Widget _likeButton() => Consumer(
    builder: (context, ref, _) {
      final song = ref.watch(barSongProvider);
      if (song == null) return const SizedBox.shrink();
      final isOffline = ref.watch(isOfflineProvider);

      return HoverIconButton(
        onPressed: isOffline
            ? null
            : () => ref.read(barControlsProvider).toggleFavourite(song),
        iconSize: 26,
        color: _foreground,
        mutedHover: true,
        disabledColor: _foreground.withValues(alpha: 0.3),
        icon: const Icon(CupertinoIcons.heart),
        selectedIcon: const Icon(CupertinoIcons.heart_fill),
        isSelected: song.userData.isFavorite,
      );
    },
  );

  Widget _playPauseButton(ColorScheme colorScheme) => PlayPauseButton(
    onPressed: ref.read(barControlsProvider).togglePlay,
    background: _foreground,
    foreground: colorScheme.primaryContainer,
    stateNotifier: _isPlaying,
  );

  Widget _prevTrackButton() => HoverIconButton(
    onPressed: ref.read(barControlsProvider).previous,
    color: _foreground,
    iconSize: 34,
    icon: const Icon(Entypo.fast_backward),
  );

  Widget _nextTrackButton() => HoverIconButton(
    onPressed: ref.read(barControlsProvider).next,
    color: _foreground,
    iconSize: 34,
    icon: const Icon(Entypo.fast_forward),
  );
}

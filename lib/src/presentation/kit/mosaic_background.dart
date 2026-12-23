import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/studio_mode_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

typedef _Cover = ({String id, ImageProvider image});
typedef _Block = ({int column, int row, int span});

class MosaicBackground extends ConsumerStatefulWidget {
  const MosaicBackground({
    this.animate = true,
    this.dim = 0.55,
    this.varied = false,
    this.tint,
    super.key,
  });

  final bool animate;
  final double dim;
  final bool varied;
  final Color? tint;

  @override
  ConsumerState<MosaicBackground> createState() => _MosaicBackgroundState();
}

class _MosaicBackgroundState extends ConsumerState<MosaicBackground> {
  static const _tileSide = 180.0;
  static const _variedSide = 76.0;
  static const _spans = [(4, 0.03), (3, 0.1), (2, 0.3)];
  static const _minColumns = 3;
  static const _gap = 2.0;
  static const _coverSize = 256;
  static const _flipEvery = Duration(seconds: 5);
  static const _pausedSlowdown = 4;

  final _random = Random();
  List<LibraryItem>? _albums;
  Uri? _songArt;
  List<_Cover> _pool = const [];
  List<_Cover> _cells = [];
  Timer? _timer;
  List<_Block> _blocks = const [];
  (int, int, bool)? _blocksFor;

  @override
  void initState() {
    super.initState();
    _schedule();
    ref
      ..listenManual(animationSpeedProvider, (_, _) => _schedule())
      ..listenManual(
        playbackProvider.select((state) => state.status.isPlaying),
        (_, _) => _schedule(),
      );
  }

  @override
  void didUpdateWidget(MosaicBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    final speed = ref.read(animationSpeedProvider).multiplier;
    if (!widget.animate || speed <= 0) return;
    final playing = ref.read(playbackProvider).status.isPlaying;
    final wait = _flipEvery * ((playing ? 1 : _pausedSlowdown) / speed);
    _timer = Timer(wait, () => unawaited(_flip()));
  }

  Future<void> _flip() async {
    final cells = _cells;
    if (cells.isNotEmpty && _pool.length > 1) {
      final index = _random.nextInt(cells.length);
      final shown = {for (final cover in cells) cover.id};
      final unseen = [
        for (final cover in _pool)
          if (!shown.contains(cover.id)) cover,
      ];
      final options = unseen.isNotEmpty
          ? unseen
          : [
              for (final cover in _pool)
                if (cover.id != cells[index].id) cover,
            ];
      final next = options[_random.nextInt(options.length)];
      await precacheImage(next.image, context, onError: (_, _) {});
      if (!mounted) return;
      if (identical(cells, _cells)) setState(() => cells[index] = next);
    }
    if (mounted) _schedule();
  }

  void _refreshPool(List<LibraryItem> albums, Uri? songArt) {
    final sameAlbums = identical(albums, _albums);
    if (sameAlbums && (albums.isNotEmpty || songArt == _songArt)) return;
    _albums = albums;
    _songArt = songArt;
    final images = ref.read(imageServiceProvider);
    _pool = albums.isEmpty
        ? [
            (
              id: 'playing:$songArt',
              image: images.artworkImage(songArt, size: _coverSize),
            ),
          ]
        : [
            for (final album in albums)
              (
                id: album.id,
                image: images.itemImage(album, size: _coverSize),
              ),
          ];
    _cells = [];
  }

  void _fill(int count) {
    if (_cells.length == count || _pool.isEmpty) return;
    final order = [..._pool]..shuffle(_random);
    _cells = [
      ..._cells.take(count),
      for (var index = _cells.length; index < count; index++)
        order[index % order.length],
    ];
  }

  List<_Block> _layout(int columns, int rows) {
    final key = (columns, rows, widget.varied);
    if (_blocksFor == key) return _blocks;
    _blocksFor = key;
    if (!widget.varied) {
      return _blocks = [
        for (var row = 0; row < rows; row++)
          for (var column = 0; column < columns; column++)
            (column: column, row: row, span: 1),
      ];
    }
    final random = Random(columns * 1000 + rows);
    final taken = List.filled(columns * rows, false);
    bool free(int column, int row, int span) {
      if (column + span > columns || row + span > rows) return false;
      for (var y = row; y < row + span; y++) {
        for (var x = column; x < column + span; x++) {
          if (taken[y * columns + x]) return false;
        }
      }
      return true;
    }

    final blocks = <_Block>[];
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        if (taken[row * columns + column]) continue;
        final roll = random.nextDouble();
        var span = 1;
        var chance = 0.0;
        for (final (size, share) in _spans) {
          chance += share;
          if (roll < chance && free(column, row, size)) {
            span = size;
            break;
          }
        }
        for (var y = row; y < row + span; y++) {
          for (var x = column; x < column + span; x++) {
            taken[y * columns + x] = true;
          }
        }
        blocks.add((column: column, row: row, span: span));
      }
    }
    return _blocks = blocks;
  }

  @override
  Widget build(BuildContext context) {
    _refreshPool(
      ref.watch(studioMosaicAlbumsProvider).valueOrNull ?? const [],
      ref.watch(settledMediaItemProvider.select((song) => song?.artUri)),
    );
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          if (size.isEmpty || !size.isFinite) return const SizedBox.expand();
          final target = widget.varied ? _variedSide : _tileSide;
          final columns = max(_minColumns, (size.width / target).round());
          final side = size.width / columns;
          final rows = (size.height / side).ceil();
          final blocks = _layout(columns, rows);
          _fill(blocks.length);
          final top = (size.height - rows * side) / 2;
          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                for (final (index, block) in blocks.indexed)
                  if (index < _cells.length)
                    Positioned(
                      left: block.column * side,
                      top: top + block.row * side,
                      width: block.span * side,
                      height: block.span * side,
                      child: Padding(
                        padding: const EdgeInsets.all(_gap / 2),
                        child: _MosaicTile(
                          cover: _cells[index],
                          tint: widget.tint,
                        ),
                      ),
                    ),
                ColoredBox(color: Colors.black.withValues(alpha: widget.dim)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MosaicTile extends StatefulWidget {
  const _MosaicTile({required this.cover, this.tint});

  final _Cover cover;
  final Color? tint;

  @override
  State<_MosaicTile> createState() => _MosaicTileState();
}

class _MosaicTileState extends State<_MosaicTile>
    with SingleTickerProviderStateMixin {
  static const _perspective = 0.0012;

  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  _Cover? _previous;

  @override
  void didUpdateWidget(_MosaicTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cover.id == widget.cover.id) return;
    _previous = oldWidget.cover;
    _turn.forward(from: 0);
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  Widget _face(_Cover cover) => Image(
    key: ValueKey(cover.id),
    image: cover.image,
    fit: BoxFit.cover,
    color: widget.tint,
    colorBlendMode: BlendMode.color,
    width: double.infinity,
    height: double.infinity,
    gaplessPlayback: true,
    errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF1A1A1A)),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _turn,
    builder: (context, _) {
      final previous = _previous;
      if (previous == null || !_turn.isAnimating) return _face(widget.cover);
      final turned = Curves.easeInOut.transform(_turn.value);
      final leaving = turned < 0.5;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, _perspective)
          ..rotateX((leaving ? turned : turned - 1) * pi),
        child: _face(leaving ? previous : widget.cover),
      );
    },
  );
}

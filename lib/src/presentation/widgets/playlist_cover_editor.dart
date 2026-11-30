import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/app_font.dart';
import 'package:jplayer/src/core/playlist_cover/cover_icons.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';
import 'package:jplayer/src/providers/diagnostics_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:palette_generator/palette_generator.dart';

Future<void> showPlaylistCoverEditor(
  BuildContext context,
  LibraryItem playlist,
) {
  if (DeviceType.fromScreenSize(MediaQuery.sizeOf(context)).isDesktop) {
    return showFormModal<void>(
      context,
      width: 820,
      builder: (_) => PlaylistCoverEditor(playlist: playlist),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.from(context).sheet,
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: 640),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
    ),
    builder: (context) => dismissOnEscape(
      context,
      SizedBox(
        height: MediaQuery.sizeOf(context).height * _sheetHeight,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: PlaylistCoverEditor._inSheet(playlist: playlist),
        ),
      ),
    ),
  );
}

const _sheetHeight = 0.95;

class PlaylistCoverEditor extends ConsumerStatefulWidget {
  const PlaylistCoverEditor({required this.playlist, super.key})
    : inSheet = false;

  const PlaylistCoverEditor._inSheet({required this.playlist}) : inSheet = true;

  final LibraryItem playlist;
  final bool inSheet;

  @override
  ConsumerState<PlaylistCoverEditor> createState() =>
      _PlaylistCoverEditorState();
}

const _wideLayoutWidth = 640.0;
const _widePreviewSize = 300.0;

class _PlaylistCoverEditorState extends ConsumerState<PlaylistCoverEditor> {
  late PlaylistCoverDesign _design;
  late final TextEditingController _title;
  late final bool _hasCustom;
  CoverPalette? _artworkPalette;
  bool _touched = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = ref
        .read(playlistCoversProvider.notifier)
        .designOf(widget.playlist.id);
    _hasCustom = existing != null;
    _design =
        existing ??
        PlaylistCoverDesign.initial(
          widget.playlist.name,
          seed: widget.playlist.id.hashCode,
        );
    _title = TextEditingController(text: _design.title);
    unawaited(_loadArtworkPalette());
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _loadArtworkPalette() async {
    if (!widget.playlist.images.hasCover) return;
    try {
      final uri = ref
          .read(mediaServerClientProvider)
          .imageUri(widget.playlist, size: 256);
      final generator = await PaletteGenerator.fromImageProvider(
        ref.read(imageServiceProvider).artworkImage(uri, size: 256),
        size: const Size(128, 128),
        maximumColorCount: 12,
      );
      final palette = _paletteFrom(generator);
      if (!mounted || palette == null) return;
      setState(() {
        _artworkPalette = palette;
        if (!_hasCustom && !_touched) {
          _design = _design.copyWith(palette: palette);
        }
      });
    } on Object {
      return;
    }
  }

  static CoverPalette? _paletteFrom(PaletteGenerator generator) {
    final background =
        generator.darkMutedColor?.color ??
        generator.darkVibrantColor?.color ??
        generator.dominantColor?.color;
    if (background == null) return null;
    final shapes = <Color>[];
    for (final color in [
      generator.vibrantColor?.color,
      generator.lightVibrantColor?.color,
      generator.mutedColor?.color,
      generator.lightMutedColor?.color,
      generator.dominantColor?.color,
      ...generator.colors,
    ].nonNulls) {
      if (color == background || shapes.contains(color)) continue;
      shapes.add(color);
      if (shapes.length == 3) break;
    }
    if (shapes.isEmpty) return null;
    return CoverPalette(
      background: background,
      shapes: shapes,
      text: background.computeLuminance() > 0.45
          ? const Color(0xFF151515)
          : Colors.white,
    );
  }

  void _update(PlaylistCoverDesign design) => setState(() {
    _touched = true;
    _design = design;
  });

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(playlistCoversProvider.notifier)
          .save(widget.playlist.id, _design);
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error, stackTrace) {
      unawaited(
        ref
            .read(diagnosticsProvider)
            .capture(
              error,
              operation: 'playlist-cover.save',
              stackTrace: stackTrace,
            ),
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not save the cover: $error';
      });
    }
  }

  Future<void> _reset() async {
    setState(() => _busy = true);
    await ref
        .read(playlistCoversProvider.notifier)
        .remove(widget.playlist.id)
        .catchError((Object _) {});
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) =>
      widget.inSheet ? _sheetLayout(context) : _modal(context);

  Widget _sheetLayout(BuildContext context) => Column(
    children: [
      const _GrabHandle(),
      LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Center(
            child: _preview(
              min(
                constraints.maxWidth - 32,
                MediaQuery.sizeOf(context).height * _sheetHeight * 0.38,
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            ..._shapeSections(),
            ..._textSections(),
            ..._iconSection(),
          ],
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: _actions(),
        ),
      ),
    ],
  );

  Widget _modal(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideLayoutWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const ModalFormHeader('Playlist cover'),
            const SizedBox(height: 12),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _widePreviewSize,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _preview(_widePreviewSize),
                        ..._shapeSections(grid: true),
                      ],
                    ),
                  ),
                  const SizedBox(width: 28),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ..._textSections(first: true),
                        ..._iconSection(),
                      ],
                    ),
                  ),
                ],
              )
            else ...[
              Center(child: _preview(260)),
              ..._shapeSections(),
              ..._textSections(),
              ..._iconSection(),
            ],
            const SizedBox(height: 20),
            _actions(),
          ],
        );
      },
    ),
  );

  List<Widget> _shapeSections({bool grid = false}) {
    final palettes = [?_artworkPalette, ...coverPalettes];
    Widget group(List<Widget> children, {int? perRow}) => grid
        ? _SwatchGrid(perRow: perRow, children: children)
        : _Strip(children: children);
    return [
      const _Label('Shape'),
      group(
        [
          for (final shape in CoverShape.values)
            _Swatch(
              selected: _design.shape == shape,
              onTap: () => _update(_design.copyWith(shape: shape)),
              design: _design.copyWith(shape: shape),
            ),
        ],
      ),
      const _Label('Colours'),
      group(
        [
          for (final palette in palettes)
            _Swatch(
              selected: _design.palette == palette,
              onTap: () => _update(_design.copyWith(palette: palette)),
              design: _design.copyWith(palette: palette),
            ),
        ],
        perRow: 6,
      ),
    ];
  }

  List<Widget> _textSections({bool first = false}) => [
    _Label('Title', first: first),
    LabeledTextField(
      controller: _title,
      maxLength: 60,
      onChanged: (value) => _update(_design.copyWith(title: value)),
    ),
    const _Label('Position'),
    _Choices<CoverTitlePlacement>(
      inline: widget.inSheet,
      values: CoverTitlePlacement.values,
      selected: _design.placement,
      label: (placement) => Text(switch (placement) {
        CoverTitlePlacement.none => 'Hidden',
        CoverTitlePlacement.top => 'Top',
        CoverTitlePlacement.center => 'Centre',
        CoverTitlePlacement.bottom => 'Bottom',
      }),
      onSelected: (placement) =>
          _update(_design.copyWith(placement: placement)),
    ),
    const _Label('Font size'),
    _sizeSlider(),
    const _Label('Font'),
    _Choices<AppFont>(
      inline: widget.inSheet,
      values: AppFont.values,
      selected: _design.font,
      label: (font) => Text(
        _fontName(font),
        style: TextStyle(fontFamily: _fontFamily(font)),
      ),
      onSelected: (font) => _update(_design.copyWith(font: font)),
    ),
  ];

  Widget _sizeSlider() {
    final theme = Theme.of(context);
    final scale = _design.titleScale.clamp(
      coverTitleScaleMin,
      coverTitleScaleMax,
    );
    return Row(
      children: [
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: scale,
              min: coverTitleScaleMin,
              max: coverTitleScaleMax,
              divisions: ((coverTitleScaleMax - coverTitleScaleMin) * 10)
                  .round(),
              onChanged: _design.showsTitle
                  ? (value) => _update(
                      _design.copyWith(
                        titleScale: ((value * 10).round() / 10).clamp(
                          coverTitleScaleMin,
                          coverTitleScaleMax,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 44,
          child: Text(
            '${(scale * 100).round()}%',
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _iconSection() => [const _Label('Icon'), _icons()];

  Widget _preview(double size) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: size),
    child: AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: RepaintBoundary(
              child: CustomPaint(painter: PlaylistCoverPainter(_design)),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: IconButton(
              tooltip: 'Shuffle',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.from(context).scrim,
                foregroundColor: AppColors.from(context).onScrim,
              ),
              icon: const Icon(Icons.shuffle),
              onPressed: () => _update(
                _design.copyWith(seed: Random().nextInt(1 << 31)),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _icons() {
    final colors = AppColors.from(context);
    final primary = Theme.of(context).colorScheme.primary;
    Widget option(String? key, IconData icon) {
      final selected = _design.icon == key;
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _update(_design.copyWith(icon: () => key)),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: selected ? primary.withValues(alpha: 0.18) : null,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Icon(icon, size: 22, color: selected ? primary : colors.text),
        ),
      );
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        option(null, Icons.block),
        for (final entry in coverIcons.entries) option(entry.key, entry.value),
      ],
    );
  }

  Widget _actions() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_error case final error?)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            error,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      _actionButtons(),
    ],
  );

  Widget _actionButtons() => Row(
    children: [
      if (_hasCustom)
        TextButton(
          onPressed: _busy ? null : _reset,
          style: ModalFormActions.buttonStyle(context),
          child: const Text('Use original'),
        ),
      const Spacer(),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        style: ModalFormActions.buttonStyle(context),
        child: const Text('Cancel'),
      ),
      const SizedBox(width: 8),
      TextButton(
        onPressed: _busy ? null : _save,
        style: ModalFormActions.buttonStyle(context, primary: true),
        child: _busy
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Save'),
      ),
    ],
  );

  static String _fontName(AppFont font) => switch (font) {
    AppFont.gilroy => 'Gilroy',
    AppFont.inter => 'Inter',
    AppFont.onest => 'Onest',
    AppFont.montserrat => 'Montserrat',
    AppFont.archivo => 'Archivo',
  };

  static String _fontFamily(AppFont font) => switch (font) {
    AppFont.gilroy => FontFamily.gilroy,
    AppFont.inter => FontFamily.inter,
    AppFont.onest => FontFamily.onest,
    AppFont.montserrat => FontFamily.montserrat,
    AppFont.archivo => FontFamily.archivo,
  };
}

class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.from(context).muted.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.first = false});

  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 16, bottom: 8),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.from(context).muted,
      ),
    ),
  );
}

class _Strip extends StatefulWidget {
  const _Strip({required this.children, this.height = 56, this.gap = 8});

  final List<Widget> children;
  final double height;
  final double gap;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;
    final position = _controller.position;
    if (position.maxScrollExtent <= 0) return;
    final delta = event.scrollDelta.dx.abs() > event.scrollDelta.dy.abs()
        ? event.scrollDelta.dx
        : event.scrollDelta.dy;
    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target == position.pixels) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => position.jumpTo(target),
    );
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerSignal: _onPointerSignal,
    child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: SizedBox(
        height: widget.height,
        child: ListView.separated(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          itemCount: widget.children.length,
          separatorBuilder: (_, _) => SizedBox(width: widget.gap),
          itemBuilder: (_, index) => Center(child: widget.children[index]),
        ),
      ),
    ),
  );
}

class _SwatchGrid extends StatelessWidget {
  const _SwatchGrid({required this.children, this.perRow});

  static const _rows = 2;
  static const _gap = 6.0;
  static const _maxSize = 64.0;

  final List<Widget> children;
  final int? perRow;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final perRow = this.perRow ?? (children.length / _rows).ceil();
      final size = min(
        _maxSize,
        (constraints.maxWidth - (perRow - 1) * _gap) / perRow,
      );
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final swatch in children)
            SizedBox.square(dimension: size, child: swatch),
        ],
      );
    },
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.design,
    required this.selected,
    required this.onTap,
  });

  static const size = 56.0;

  final PlaylistCoverDesign design;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        constraints: BoxConstraints.tight(const Size.square(size)),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: CustomPaint(
            painter: PlaylistCoverPainter(design, decorations: false),
          ),
        ),
      ),
    ),
  );
}

class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.inline = false,
  });

  final bool inline;

  final List<T> values;
  final T selected;
  final Widget Function(T value) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onAccent = AppColors.from(context).onAccent;
    final chips = [
      for (final value in values)
        ChoiceChip(
          label: label(value),
          labelStyle: TextStyle(
            color: value == selected ? onAccent : theme.colorScheme.onPrimary,
          ),
          selected: value == selected,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          onSelected: (_) => onSelected(value),
        ),
    ];
    if (inline) return _Strip(height: 40, gap: 6, children: chips);
    return Wrap(spacing: 6, runSpacing: 6, children: chips);
  }
}

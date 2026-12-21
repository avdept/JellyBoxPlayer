import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/app_font.dart';
import 'package:jplayer/src/core/playlist_cover/cover_icons.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/playlist_cover_editing.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/choice_chips.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';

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

class _PlaylistCoverEditorState extends ConsumerState<PlaylistCoverEditor>
    with PlaylistCoverEditing<PlaylistCoverEditor> {
  @override
  LibraryItem get coverPlaylist => widget.playlist;

  @override
  void onCoverDone() => Navigator.of(context).pop();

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
            ModalFormHeader(S.of(context).playlistCover),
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
    Widget group(List<Widget> children, {int? perRow}) => grid
        ? _SwatchGrid(perRow: perRow, children: children)
        : _Strip(children: children);
    return [
      _Label(S.of(context).coverShape),
      group(
        [
          for (final shape in CoverShape.values)
            _Swatch(
              selected: design.shape == shape,
              onTap: () => updateDesign(design.copyWith(shape: shape)),
              design: design.copyWith(shape: shape),
            ),
        ],
      ),
      _Label(S.of(context).coverColours),
      group(
        [
          for (final palette in palettes)
            _Swatch(
              selected: design.palette == palette,
              onTap: () => updateDesign(design.copyWith(palette: palette)),
              design: design.copyWith(palette: palette),
            ),
        ],
        perRow: 6,
      ),
    ];
  }

  Widget Function(List<Widget> chips)? get _chipLayout => widget.inSheet
      ? (chips) => _Strip(height: 40, gap: 6, children: chips)
      : null;

  List<Widget> _textSections({bool first = false}) => [
    _Label(S.of(context).title, first: first),
    LabeledTextField(
      controller: titleController,
      maxLength: 60,
      onChanged: (value) => updateDesign(design.copyWith(title: value)),
    ),
    _Label(S.of(context).coverTitlePosition),
    ChoiceChips<CoverTitlePlacement>(
      layout: _chipLayout,
      values: CoverTitlePlacement.values,
      selected: design.placement,
      label: (placement) => Text(coverPlacementLabel(placement)),
      onSelected: (placement) =>
          updateDesign(design.copyWith(placement: placement)),
    ),
    _Label(S.of(context).coverFontSize),
    _sizeSlider(),
    _Label(S.of(context).coverFont),
    ChoiceChips<AppFont>(
      layout: _chipLayout,
      values: AppFont.values,
      selected: design.font,
      label: (font) => Text(
        coverFontName(font),
        style: TextStyle(fontFamily: coverFontFamily(font)),
      ),
      onSelected: (font) => updateDesign(design.copyWith(font: font)),
    ),
  ];

  Widget _sizeSlider() {
    final theme = Theme.of(context);
    final scale = titleScale;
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
              onChanged: design.showsTitle ? setTitleScale : null,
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

  List<Widget> _iconSection() => [_Label(S.of(context).coverIcon), _icons()];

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
              child: CustomPaint(painter: PlaylistCoverPainter(design)),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: IconButton(
              tooltip: S.of(context).shuffle,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.from(context).scrim,
                foregroundColor: AppColors.from(context).onScrim,
              ),
              icon: const Icon(Icons.shuffle),
              onPressed: shuffleCover,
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
      final selected = design.icon == key;
      return InkWell(
        mouseCursor: WidgetStateMouseCursor.clickable,
        borderRadius: BorderRadius.circular(8),
        onTap: () => updateDesign(design.copyWith(icon: () => key)),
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
      if (error case final message?)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            message,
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
      if (hasCustom)
        TextButton(
          onPressed: busy ? null : resetCover,
          style: ModalFormActions.buttonStyle(context),
          child: Text(S.of(context).useOriginalCover),
        ),
      const Spacer(),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        style: ModalFormActions.buttonStyle(context),
        child: Text(S.of(context).cancel),
      ),
      const SizedBox(width: 8),
      TextButton(
        onPressed: busy ? null : saveCover,
        style: ModalFormActions.buttonStyle(context, primary: true),
        child: busy
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(S.of(context).save),
      ),
    ],
  );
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

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/app_font.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/mood_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/providers/diagnostics_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:palette_generator/palette_generator.dart';

String coverFontName(AppFont font) => switch (font) {
  AppFont.gilroy => 'Gilroy',
  AppFont.inter => 'Inter',
  AppFont.onest => 'Onest',
  AppFont.montserrat => 'Montserrat',
  AppFont.archivo => 'Archivo',
};

String coverFontFamily(AppFont font) => switch (font) {
  AppFont.gilroy => FontFamily.gilroy,
  AppFont.inter => FontFamily.inter,
  AppFont.onest => FontFamily.onest,
  AppFont.montserrat => FontFamily.montserrat,
  AppFont.archivo => FontFamily.archivo,
};

String coverPlacementLabel(CoverTitlePlacement placement) =>
    switch (placement) {
      CoverTitlePlacement.none => S.current.coverTitleHidden,
      CoverTitlePlacement.top => S.current.coverTitleTop,
      CoverTitlePlacement.center => S.current.coverTitleCentre,
      CoverTitlePlacement.bottom => S.current.coverTitleBottom,
    };

double snapCoverTitleScale(double value) =>
    ((value * 10).round() / 10).clamp(coverTitleScaleMin, coverTitleScaleMax);

CoverPalette? coverPaletteFrom({
  required Color? background,
  required Iterable<Color?> candidates,
}) {
  if (background == null) return null;
  final shapes = <Color>[];
  for (final color in candidates.nonNulls) {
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

mixin PlaylistCoverEditing<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  LibraryItem get coverPlaylist;

  void onCoverDone();

  late PlaylistCoverDesign design;
  late final TextEditingController titleController;
  late final bool hasCustom;
  CoverPalette? artworkPalette;
  bool busy = false;
  String? error;

  bool _touched = false;

  List<CoverPalette> get palettes => [?artworkPalette, ...coverPalettes];

  double get titleScale =>
      design.titleScale.clamp(coverTitleScaleMin, coverTitleScaleMax);

  @override
  void initState() {
    super.initState();
    final stored = ref
        .read(playlistCoversProvider.notifier)
        .designOf(coverPlaylist.coverKey);
    hasCustom = stored != null;
    design =
        stored ??
        (coverPlaylist.isMood
            ? moodCoverDesign(coverPlaylist.name)
            : PlaylistCoverDesign.initial(
                coverPlaylist.name,
                seed: coverPlaylist.id.hashCode,
              ));
    titleController = TextEditingController(text: design.title);
    unawaited(_loadArtworkPalette());
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Future<void> _loadArtworkPalette() async {
    if (!coverPlaylist.images.hasCover) return;
    try {
      final images = ref.read(imageServiceProvider);
      final uri = images.serverImageUri(coverPlaylist, size: 256);
      final generator = await PaletteGenerator.fromImageProvider(
        images.artworkImage(uri, size: 256),
        size: const Size(128, 128),
        maximumColorCount: 12,
      );
      final palette = coverPaletteFrom(
        background:
            generator.darkMutedColor?.color ??
            generator.darkVibrantColor?.color ??
            generator.dominantColor?.color,
        candidates: [
          generator.vibrantColor?.color,
          generator.lightVibrantColor?.color,
          generator.mutedColor?.color,
          generator.lightMutedColor?.color,
          generator.dominantColor?.color,
          ...generator.colors,
        ],
      );
      if (!mounted || palette == null) return;
      setState(() {
        artworkPalette = palette;
        if (!hasCustom && !_touched && !coverPlaylist.isMood) {
          design = design.copyWith(palette: palette);
        }
      });
    } on Object {
      return;
    }
  }

  void updateDesign(PlaylistCoverDesign next) => setState(() {
    _touched = true;
    design = next;
  });

  void shuffleCover() =>
      updateDesign(design.copyWith(seed: Random().nextInt(1 << 31)));

  void setTitleScale(double value) =>
      updateDesign(design.copyWith(titleScale: snapCoverTitleScale(value)));

  Future<void> saveCover() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref
          .read(playlistCoversProvider.notifier)
          .save(coverPlaylist.coverKey, design);
      if (mounted) onCoverDone();
    } on Object catch (failure, stackTrace) {
      unawaited(
        ref
            .read(diagnosticsProvider)
            .capture(
              failure,
              operation: 'playlist-cover.save',
              stackTrace: stackTrace,
            ),
      );
      if (!mounted) return;
      setState(() {
        busy = false;
        error = S.current.couldNotSaveCover('$failure');
      });
    }
  }

  Future<void> resetCover() async {
    setState(() => busy = true);
    await ref
        .read(playlistCoversProvider.notifier)
        .remove(coverPlaylist.coverKey)
        .catchError((Object _) {});
    if (mounted) onCoverDone();
  }
}

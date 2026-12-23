import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/classic_skin.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/tv/tv_skin.dart';
import 'package:private_skins/private_skins.dart';

final List<Skin> selectableSkins = List.unmodifiable([
  const ClassicSkin(),
  ...privateSkins(),
]);

Skin chosenSkin(Ref ref) {
  if (TvMode.isTv) return const TvSkin();
  final id = ref.watch(uiSkinIdProvider);
  return selectableSkins.firstWhere(
    (skin) => skin.id == id,
    orElse: () => selectableSkins.first,
  );
}

Map<String, String> skinChoices() => TvMode.isTv
    ? const {}
    : {for (final skin in selectableSkins) skin.id: skin.label};

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';

final effectiveArtistScopeProvider = Provider<ArtistScope>((ref) {
  final supported = ref.watch(serverCapabilitiesProvider).artistScopes;
  final chosen = ref.watch(
    appSettingsProvider.select(
      (settings) => settings.containsKey(AppSetting.artistBrowseScope),
    ),
  );
  if (TvMode.isTv && !chosen && supported.contains(ArtistScope.albumArtists)) {
    return ArtistScope.albumArtists;
  }
  final selected = ref.watch(artistBrowseScopeProvider);
  if (supported.contains(selected)) return selected;
  return supported.isEmpty ? ArtistScope.albumArtists : supported.first;
});

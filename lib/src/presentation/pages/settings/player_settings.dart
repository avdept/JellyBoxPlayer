import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';

class PlayerSettings extends ConsumerWidget {
  const PlayerSettings({super.key});

  static Map<KeepScreenOn, String> _keepScreenOnLabels(BuildContext context) =>
      {
        KeepScreenOn.never: S.of(context).never,
        KeepScreenOn.charging: S.of(context).whileCharging,
        KeepScreenOn.always: S.of(context).always,
      };

  static Map<VolumeNormalization, String> _normalizationLabels(
    BuildContext context,
  ) => {
    VolumeNormalization.off: S.of(context).off,
    VolumeNormalization.track: S.of(context).perSong,
    VolumeNormalization.album: S.of(context).perAlbum,
  };

  static Map<AnimationSpeed, String> _animationSpeedLabels(
    BuildContext context,
  ) => {
    AnimationSpeed.none: S.of(context).none,
    AnimationSpeed.slow: S.of(context).slow,
    AnimationSpeed.medium: S.of(context).medium,
    AnimationSpeed.fast: S.of(context).fast,
  };

  static Map<StudioBackground, String> _studioBackgroundLabels(
    BuildContext context,
  ) => {
    StudioBackground.aurora: S.of(context).aurora,
    StudioBackground.fluid: S.of(context).fluid,
  };

  static Map<ArtistDisplay, String> _artistDisplayLabels(
    BuildContext context,
  ) => {
    ArtistDisplay.artist: S.of(context).trackArtists,
    ArtistDisplay.albumArtist: S.of(context).albumArtistField,
  };

  static Map<StudioLyricsPlacement, String> _studioLyricsLabels(
    BuildContext context,
  ) => {
    StudioLyricsPlacement.right: S.of(context).rightSide,
    StudioLyricsPlacement.left: S.of(context).leftSide,
    StudioLyricsPlacement.separate: S.of(context).separatePage,
  };

  static Map<LyricsAlignment, String> _lyricsAlignmentLabels(
    BuildContext context,
  ) => {
    LyricsAlignment.left: S.of(context).left,
    LyricsAlignment.center: S.of(context).middle,
    LyricsAlignment.right: S.of(context).right,
  };

  static Map<LyricsBlur, String> _lyricsBlurLabels(BuildContext context) => {
    LyricsBlur.off: S.of(context).disabled,
    LyricsBlur.medium: S.of(context).medium,
    LyricsBlur.hard: S.of(context).hard,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        SettingsGroupHeader(S.of(context).playback),
        SettingCheckbox(
          setting: AppSetting.infinitePlayback,
          label: S.of(context).infinitePlayback,
        ),
        SettingNote(S.of(context).infinitePlaybackNote),
        if (Platform.isAndroid)
          SettingCheckbox(
            setting: AppSetting.duckForOtherSounds,
            label: S.of(context).duckForOtherSounds,
          ),
        SettingsEnumDropdown<VolumeNormalization>(
          label: S.of(context).volumeNormalization,
          setting: AppSetting.volumeNormalization,
          value: volumeNormalizationProvider,
          options: _normalizationLabels(context),
        ),
        SettingNote(S.of(context).volumeNormalizationNote),
        SettingsEnumDropdown<ArtistDisplay>(
          label: S.of(context).artistOnAlbums,
          setting: AppSetting.artistDisplay,
          value: artistDisplayProvider,
          options: _artistDisplayLabels(context),
        ),
        if (device.isMobile) ...[
          SettingsGroupHeader(S.of(context).playerBar),
          SettingCheckbox(
            setting: AppSetting.miniPlayerSeekLocked,
            label: S.of(context).lockTheProgressBar,
          ),
          SettingNote(S.of(context).lockTheProgressBarNote),
          SettingsGroupHeader(S.of(context).landscapePlayer),
          SettingsEnumDropdown<KeepScreenOn>(
            label: S.of(context).keepTheScreenOn,
            setting: AppSetting.keepScreenOn,
            value: keepScreenOnProvider,
            options: _keepScreenOnLabels(context),
          ),
          SettingsEnumDropdown<AnimationSpeed>(
            label: S.of(context).animationSpeed,
            setting: AppSetting.animationSpeed,
            value: animationSpeedProvider,
            options: _animationSpeedLabels(context),
          ),
        ] else ...[
          SettingsGroupHeader(S.of(context).studioMode),
          if (supportsWindowFullscreen)
            SettingCheckbox(
              setting: AppSetting.studioModeFullscreen,
              label: S.of(context).studioModeFullscreenSetting,
            ),
          SettingCheckbox(
            setting: AppSetting.studioModeVideoCovers,
            label: S.of(context).useVideoCoversSetting,
          ),
          SettingCheckbox(
            setting: AppSetting.studioModePinnedControls,
            label: S.of(context).alwaysShowControls,
          ),
          SettingCheckbox(
            setting: AppSetting.studioModeCoverOverVideo,
            label: S.of(context).coverOverVideoSetting,
          ),
          SettingCheckbox(
            setting: AppSetting.studioModeRememberLyrics,
            label: S.of(context).rememberLyricsMode,
          ),
          SettingsEnumDropdown<StudioBackground>(
            label: S.of(context).background,
            setting: AppSetting.studioModeBackground,
            value: studioBackgroundProvider,
            options: _studioBackgroundLabels(context),
          ),
          SettingsEnumDropdown<StudioLyricsPlacement>(
            label: S.of(context).showLyrics,
            setting: AppSetting.studioModeLyricsPlacement,
            value: studioLyricsPlacementProvider,
            options: _studioLyricsLabels(context),
          ),
          SettingsEnumDropdown<AnimationSpeed>(
            label: S.of(context).animationSpeed,
            setting: AppSetting.animationSpeed,
            value: animationSpeedProvider,
            options: _animationSpeedLabels(context),
          ),
          if (supportsKeepScreenOn) ...[
            SettingsEnumDropdown<KeepScreenOn>(
              label: S.of(context).keepTheScreenOn,
              setting: AppSetting.keepScreenOn,
              value: keepScreenOnProvider,
              options: _keepScreenOnLabels(context),
            ),
            SettingNote(S.of(context).studioModeKeepScreenOnNote),
          ],
        ],
        SettingsGroupHeader(S.of(context).lyrics),
        SettingsEnumDropdown<LyricsAlignment>(
          label: S.of(context).lyricsTextAlignment,
          setting: AppSetting.lyricsAlignment,
          value: lyricsAlignmentProvider,
          options: _lyricsAlignmentLabels(context),
        ),
        SettingSlider(
          label: S.of(context).lyricsTextSize,
          setting: AppSetting.lyricsTextSize,
          value: lyricsTextSizeProvider,
          min: lyricsTextSizeMin,
          max: lyricsTextSizeMax,
          step: 10,
          suffix: '%',
        ),
        SettingsEnumDropdown<LyricsBlur>(
          label: S.of(context).lyricsBlur,
          setting: AppSetting.lyricsBlur,
          value: lyricsBlurProvider,
          options: _lyricsBlurLabels(context),
        ),
        SettingCheckbox(
          setting: AppSetting.lrclibLyrics,
          label: S.of(context).lrclibLyricsSetting,
        ),
        SettingNote(S.of(context).lrclibLyricsNote),
      ],
    );
  }
}

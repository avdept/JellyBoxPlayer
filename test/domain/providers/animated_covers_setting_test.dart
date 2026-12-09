import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/animated_cover_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

void main() {
  const liveCoverSettings = [
    AppSetting.animatedCoversAlbum,
    AppSetting.animatedCoversNowPlaying,
    AppSetting.animatedCoversLandscape,
  ];

  Future<Map<AppSetting, bool>> settingsFrom(Map<String, Object> blob) async {
    SharedPreferences.setMockInitialValues({
      if (blob.isNotEmpty) 'app_settings': jsonEncode(blob),
    });
    final notifier = AppSettingsNotifier(await SharedPreferences.getInstance());
    return {
      for (final setting in liveCoverSettings)
        setting: notifier.isEnabled(setting),
    };
  }

  group('live cover art settings', () {
    test('- all on by default', () async {
      expect((await settingsFrom({})).values, everyElement(isTrue));
    });

    test('- Always and On Wi-Fi keep everything on', () async {
      for (final old in ['always', 'wifi', true]) {
        expect(
          (await settingsFrom({'animated_covers': old})).values,
          everyElement(isTrue),
        );
      }
    });

    test('- Never turns everything off', () async {
      for (final old in ['never', false]) {
        expect(
          (await settingsFrom({'animated_covers': old})).values,
          everyElement(isFalse),
        );
      }
    });

    test('- the old desktop checkbox only turns off the album page', () async {
      expect(await settingsFrom({'desktop_animated_covers': false}), {
        AppSetting.animatedCoversAlbum: false,
        AppSetting.animatedCoversNowPlaying: true,
        AppSetting.animatedCoversLandscape: true,
      });
    });

    test('- stored new values win over the old option', () async {
      expect(
        await settingsFrom({
          'animated_covers': 'never',
          'animated_covers_album': true,
        }),
        containsPair(AppSetting.animatedCoversAlbum, true),
      );
    });

    test('- the migrated values replace the old keys once saved', () async {
      SharedPreferences.setMockInitialValues({
        'app_settings': jsonEncode({'animated_covers': 'never'}),
      });
      final prefs = await SharedPreferences.getInstance();
      AppSettingsNotifier(
        prefs,
      ).setEnabled(AppSetting.animatedCoversLandscape, value: true);
      await Future<void>.delayed(Duration.zero);

      final saved =
          jsonDecode(prefs.getString('app_settings')!) as Map<String, dynamic>;
      expect(saved, {
        'animated_covers_album': false,
        'animated_covers_now_playing': false,
        'animated_covers_landscape': true,
      });
    });
  });

  group('animatedCoverProvider', () {
    final cover = Uri.parse('https://example.com/cover.m3u8');
    const album = LibraryItem(
      id: 'a1',
      name: 'Album',
      kind: ItemKind.album,
      albumArtist: 'Artist',
    );

    Future<Uri?> lookup({required bool enabled}) => createProviderContainer(
      overrides: [
        settingProvider(
          AppSetting.animatedCoversAlbum,
        ).overrideWithValue(enabled),
        animatedCoverSearchProvider.overrideWith((_, _) async => cover),
      ],
    ).read(animatedCoverProvider(album).future);

    test('- finds the cover when enabled', () async {
      expect(await lookup(enabled: true), cover);
    });

    test('- returns nothing when disabled', () async {
      expect(await lookup(enabled: false), isNull);
    });
  });

  group('playerAnimatedCoverProvider', () {
    final cover = Uri.parse('https://example.com/cover.m3u8');

    Future<Uri?> lookup({
      required bool nowPlaying,
      String? artist = 'Artist',
      String? album = 'Album',
    }) =>
        createProviderContainer(
          overrides: [
            settingProvider(
              AppSetting.animatedCoversNowPlaying,
            ).overrideWithValue(nowPlaying),
            settingProvider(
              AppSetting.animatedCoversLandscape,
            ).overrideWithValue(!nowPlaying),
            animatedCoverSearchProvider.overrideWith((_, _) async => cover),
          ],
        ).read(
          playerAnimatedCoverProvider((
            setting: AppSetting.animatedCoversNowPlaying,
            artist: artist,
            album: album,
          )).future,
        );

    test('- follows its own setting', () async {
      expect(await lookup(nowPlaying: true), cover);
      expect(await lookup(nowPlaying: false), isNull);
    });

    test('- needs artist and album', () async {
      expect(await lookup(nowPlaying: true, artist: null), isNull);
      expect(await lookup(nowPlaying: true, album: ''), isNull);
    });
  });
}

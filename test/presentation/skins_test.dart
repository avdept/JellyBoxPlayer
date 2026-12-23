import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/skins.dart';

void main() {
  Skin chosen(String id) {
    final container = ProviderContainer(
      overrides: [
        uiSkinIdProvider.overrideWithValue(id),
        activeSkinProvider.overrideWith(chosenSkin),
      ],
    );
    addTearDown(container.dispose);
    return container.read(activeSkinProvider);
  }

  test('classic is always offered and is the default', () {
    expect(selectableSkins.first.id, defaultSkinId);
    expect(chosen(defaultSkinId).id, defaultSkinId);
  });

  test('a saved skin that this build does not have falls back to classic', () {
    expect(chosen('no-such-skin').id, defaultSkinId);
  });
}

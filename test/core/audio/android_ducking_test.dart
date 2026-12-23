import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/android_ducking.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sent = <AndroidAudioContentType?>[];

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.ryanheise.audio_session'),
          (call) async {
            if (call.method == 'setConfiguration') {
              final data = (call.arguments as List).first as Map;
              sent.add(
                AudioSessionConfiguration.fromJson(
                  data.cast<String, dynamic>(),
                ).androidAudioAttributes?.contentType,
              );
            }
            return null;
          },
        );
  });

  Future<ProviderContainer> start() async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(sharedPreferencesProvider.future);
    AndroidDucking.initialize(container, prefs);
    await pumpEventQueue();
    return container;
  }

  Future<void> setDucking(
    ProviderContainer container, {
    required bool value,
  }) async {
    container
        .read(appSettingsProvider.notifier)
        .setEnabled(AppSetting.duckForOtherSounds, value: value);
    await pumpEventQueue();
  }

  test('turning ducking off applies at once and after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final container = await start();
    expect(sent, [AndroidAudioContentType.music]);

    await setDucking(container, value: false);
    expect(sent.last, AndroidAudioContentType.speech);
    container.dispose();

    sent.clear();
    final restarted = await start();
    expect(sent, [AndroidAudioContentType.speech]);

    await setDucking(restarted, value: true);
    expect(sent.last, AndroidAudioContentType.music);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';

final profileChosenProvider = StateProvider<bool>((ref) => false);

final profilePickerPendingProvider = Provider<bool>(
  (ref) =>
      ref.watch(settingProvider(AppSetting.multiUser)) &&
      !ref.watch(settingProvider(AppSetting.loginToLastProfile)) &&
      ref.watch(profilesProvider).length > 1 &&
      !ref.watch(profileChosenProvider),
);

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Watch = T Function<T>(ProviderListenable<T> provider);

Watch watchOf(WidgetRef ref) {
  T watch<T>(ProviderListenable<T> provider) => ref.watch(provider);
  return watch;
}

typedef SettingConfirm = ({String title, String message});

enum SettingSlot {
  skinLook,
  skinPlayer,
  colorTheme,
  serverAccounts,
  serverAddresses,
  linkAccount,
  deviceName,
  downloadLocation,
  companion,
  listenBrainz,
  koito,
  rocksky,
  lastFm,
  fanart,
  lidarr,
  support,
  changelog,
  version,
}

enum SettingAction {
  purgeCache,
  clearImageCache,
  refreshContent,
  showHiddenCovers,
  whoIsListening,
  logOut,
  palette,
  queueCache,
}

sealed class SettingEntry {
  const SettingEntry();
}

final class SettingsHeader extends SettingEntry {
  const SettingsHeader(this.title);

  final String title;
}

final class SettingsNote extends SettingEntry {
  const SettingsNote(this.text);

  final String text;
}

final class ToggleEntry extends SettingEntry {
  const ToggleEntry({
    required this.label,
    required this.value,
    required this.onChanged,
    this.disabledReason,
  });

  final String label;
  final bool value;
  final void Function(WidgetRef ref, bool value)? onChanged;
  final String? disabledReason;
}

final class ChoiceEntry<T> extends SettingEntry {
  const ChoiceEntry({
    required this.label,
    required this.value,
    required this.options,
    required void Function(WidgetRef ref, T picked) onPicked,
    this.action,
  }) : _onPicked = onPicked;

  final String label;
  final T value;
  final Map<T, String> options;
  final ActionEntry? action;
  final void Function(WidgetRef ref, T picked) _onPicked;

  String get valueLabel => options[value] ?? '';

  void pick(WidgetRef ref, Object? picked) => _onPicked(ref, picked as T);
}

final class RangeEntry extends SettingEntry {
  const RangeEntry({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.suffix = '',
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final double step;
  final String suffix;
  final void Function(WidgetRef ref, double value) onChanged;
}

final class ActionEntry extends SettingEntry {
  const ActionEntry({
    required this.id,
    required this.label,
    required this.run,
    this.confirm,
  });

  final SettingAction id;
  final String label;
  final SettingConfirm? confirm;
  final Future<String?> Function(BuildContext context, WidgetRef ref) run;
}

final class CustomEntry extends SettingEntry {
  const CustomEntry(this.slot);

  final SettingSlot slot;
}

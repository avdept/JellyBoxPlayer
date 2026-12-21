import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';

class ManualOfflineBanner extends ConsumerWidget {
  const ManualOfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onPrimary;
    final style = TextStyle(fontSize: 13, height: 1.2, color: foreground);

    return Material(
      color: theme.colorScheme.primary.withValues(alpha: 0.32),
      child: SafeArea(
        bottom: false,
        child: InkWell(
          mouseCursor: WidgetStateMouseCursor.clickable,
          onTap: () => ref
              .read(appSettingsProvider.notifier)
              .setEnabled(AppSetting.manualOffline, value: false),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            child: Row(
              children: [
                Icon(Icons.wifi_off, size: 16, color: foreground),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    S.of(context).manualOfflineBanner,
                    style: style,
                  ),
                ),
                Text(
                  S.of(context).turnOff,
                  style: style.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

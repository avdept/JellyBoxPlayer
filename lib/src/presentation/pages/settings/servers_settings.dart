import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

class ServersSettings extends ConsumerWidget {
  const ServersSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        SettingsGroupHeader(S.of(context).accounts),
        const ServerAccountList(),
        SettingCheckbox(
          setting: AppSetting.multiUser,
          label: S.of(context).multiUserSetting,
        ),
        if (ref.watch(settingProvider(AppSetting.multiUser))) ...[
          SettingCheckbox(
            setting: AppSetting.loginToLastProfile,
            label: S.of(context).loginToLastProfile,
          ),
          TextButton.icon(
            onPressed: () => context.go(Routes.profiles.path),
            style: settingsButtonStyle(),
            icon: const Icon(Icons.people_outline),
            label: Text(S.of(context).whosListening),
          ),
        ],
        SettingsGroupHeader(S.of(context).addresses),
        const ServerAddressSettings(),
        SettingsGroupHeader(S.of(context).libraries),
        SettingCheckbox(
          setting: AppSetting.allLibrariesChoice,
          label: S.of(context).allLibrariesChoiceSetting,
        ),
        if (ref.watch(
          serverCapabilitiesProvider.select((c) => c.multiLibrarySelection),
        ))
          SettingCheckbox(
            setting: AppSetting.multiLibrarySelection,
            label: S.of(context).multiLibrarySelectionSetting,
          ),
        if (!device.isDesktop) ...[
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: ref.read(authProvider.notifier).logout,
            style: settingsButtonStyle(),
            icon: const Icon(JPlayer.log_out),
            label: Text(
              ref.watch(accountsProvider).length > 1
                  ? S.of(context).logOutOfAllServers
                  : S.of(context).logOut,
            ),
          ),
        ],
      ],
    );
  }
}

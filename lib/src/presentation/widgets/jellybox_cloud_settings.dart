import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/widgets/continuity_intro.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/jellybox_cloud_connect_form.dart';
import 'package:jplayer/src/presentation/widgets/link_device_form.dart';
import 'package:jplayer/src/presentation/widgets/link_privacy_sheet.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> connectJellyboxCloud(BuildContext context) async {
  final signedIn = await showFormModal<bool>(
    context,
    builder: (context) => const JellyboxCloudConnectForm(),
  );
  if (signedIn == true && context.mounted) {
    await ContinuityIntro.show(context);
  }
}

class JellyboxCloudSettings extends ConsumerWidget {
  const JellyboxCloudSettings({super.key});

  static final ButtonStyle _buttonStyle = TextButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  void _resync(BuildContext context, WidgetRef ref) {
    unawaited(
      ref.read(cloudProvider.notifier).track(const {'k': 'resync'}),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Syncing everything again. This can take a minute.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(cloudProvider).account;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => unawaited(connectJellyboxCloud(context)),
          style: _buttonStyle,
          icon: Icon(account == null ? Icons.cloud_outlined : Icons.cloud_done),
          label: Text(
            account == null ? 'Connect' : 'Connected as ${account.email}',
          ),
        ),
        if (account != null)
          TextButton.icon(
            onPressed: () => unawaited(
              showFormModal<bool>(
                context,
                builder: (context) => const LinkDeviceForm(),
              ),
            ),
            style: _buttonStyle,
            icon: const Icon(Icons.tv_outlined),
            label: const Text('Link a TV'),
          ),
        if (account != null)
          const SettingCheckbox(
            setting: AppSetting.linkSync,
            label:
                'Sync listening history, resume points, pins and '
                'browsing settings with my other devices',
          ),
        if (account != null && ref.watch(settingProvider(AppSetting.linkSync)))
          TextButton.icon(
            onPressed: () => _resync(context, ref),
            style: _buttonStyle,
            icon: const Icon(Icons.sync),
            label: const Text('Sync everything again'),
          ),
        const _ServerConnectionRow(),
        TextButton.icon(
          onPressed: () => unawaited(LinkPrivacySheet.show(context)),
          style: _buttonStyle,
          icon: const Icon(Icons.privacy_tip_outlined),
          label: const Text('What Link sees'),
        ),
      ],
    );
  }
}

class _ServerConnectionRow extends ConsumerWidget {
  const _ServerConnectionRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(serverConnectionProvider);
    final addresses = ref.watch(serverAddressesProvider);
    final hasTunnel = addresses?.relay != null;
    final tunnelUp = ref.watch(relayReachableProvider);
    final notSetUp =
        !hasTunnel &&
        addresses?.relayDenied == null &&
        ref.watch(currentServerTypeProvider) == ServerType.jellyfin;
    final muted = Theme.of(
      context,
    ).colorScheme.onPrimary.withValues(alpha: 0.5);

    final (icon, label) = switch (connection) {
      ServerConnection.direct => (Icons.lan_outlined, 'Direct'),
      ServerConnection.remote => (Icons.public_outlined, 'Remote address'),
      ServerConnection.tunnel => (Icons.vpn_lock_outlined, 'Tunnel'),
      ServerConnection.offline => (Icons.cloud_off_outlined, 'Offline'),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 8,
            children: [Icon(icon, size: 18), Text('Connection: $label')],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 2),
            child: Text(
              switch ((hasTunnel, tunnelUp)) {
                (false, _) => switch (addresses?.relayDenied) {
                  'plan_full' =>
                    "This server's Jellybox Cloud plan has no free seat for "
                        'your user. Ask the owner to make room.',
                  'no_password' =>
                    'Remote access needs a password on your Jellyfin user.',
                  'not_assigned' =>
                    'Your Jellyfin user has no remote access seat. Ask the '
                        "server's owner to give you one.",
                  _ => 'No remote access address for this server yet.',
                },
                (true, false) =>
                  "Remote access isn't working right now. The server "
                      'may be off, or remote access was turned off for '
                      "you. The server's owner can see why in Jellyfin "
                      'under Dashboard → Plugins → JellyBox Remote Access.',
                _ => 'Remote access is set up and the tunnel is ready.',
              },
              style: TextStyle(fontSize: 12, height: 1.3, color: muted),
            ),
          ),
          if (notSetUp)
            Padding(
              padding: const EdgeInsets.only(left: 26, top: 4),
              child: InkWell(
                mouseCursor: WidgetStateMouseCursor.clickable,
                onTap: () => unawaited(
                  launchUrl(
                    Uri.parse(jellyfinRelayPluginUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                child: Text(
                  'Set up the JellyBox Relay plugin',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: Theme.of(context).colorScheme.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

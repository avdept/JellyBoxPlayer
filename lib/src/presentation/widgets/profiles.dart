import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/data/backend/server_session.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/providers/profiles_provider.dart';
import 'package:jplayer/src/presentation/tv/widgets/tv_button.dart';
import 'package:jplayer/src/presentation/widgets/adaptive_dialog_action.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

typedef NewProfile = ({String serverUrl, String? userName});

List<ServerAccount> accountsOf(Profile profile, List<ServerAccount> accounts) =>
    [
      for (final account in accounts)
        if (account.profileId == profile.id) account,
    ];

ServerAccount? accountToOpen(Profile profile, List<ServerAccount> accounts) {
  final own = accountsOf(profile, accounts);
  final last = own
      .where((account) => account.key == profile.lastAccount)
      .firstOrNull;
  if (last != null && !last.needsReauth) return last;
  return own.where((account) => !account.needsReauth).firstOrNull ??
      own.firstOrNull;
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.name,
    required this.seed,
    this.imageUrl,
    this.size = 88,
    super.key,
  });

  final String name;
  final String seed;
  final String? imageUrl;
  final double size;

  static const _colors = [
    Color(0xFF8E4B4B),
    Color(0xFF4B6E8E),
    Color(0xFF5E8E4B),
    Color(0xFF8E7A4B),
    Color(0xFF6E4B8E),
    Color(0xFF4B8E85),
    Color(0xFF8E4B79),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _colors[seed.hashCode.abs() % _colors.length];
    final initial = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: color,
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
    final url = imageUrl;
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? initial
            : Image.network(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: (size * 2).round(),
                errorBuilder: (_, _, _) => initial,
                frameBuilder: (_, child, frame, synchronous) =>
                    frame == null && !synchronous ? initial : child,
              ),
      ),
    );
  }
}

class PersonAvatar extends ConsumerWidget {
  const PersonAvatar(this.profile, {this.size = 88, super.key});

  final Profile profile;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pictured = accountsOf(profile, ref.watch(accountsProvider))
        .map((account) => ref.watch(profileImageUrlProvider(account)))
        .nonNulls
        .firstOrNull;
    return ProfileAvatar(
      name: profile.name,
      seed: profile.id,
      imageUrl: pictured,
      size: size,
    );
  }
}

class ActiveProfileAvatar extends ConsumerWidget {
  const ActiveProfileAvatar({this.size = 28, super.key});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeProfileIdProvider);
    final profile = ref
        .watch(profilesProvider)
        .where((profile) => profile.id == active)
        .firstOrNull;
    if (profile == null) return Icon(Icons.person_outline, size: size);
    return PersonAvatar(profile, size: size);
  }
}

class SwitchUserButton extends StatelessWidget {
  const SwitchUserButton({this.size = 28, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => context.go(Routes.profiles.path),
    tooltip: 'Switch user',
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tightFor(width: size + 8, height: size + 8),
    icon: ActiveProfileAvatar(size: size),
  );
}

Future<void> selectProfile(
  BuildContext context,
  WidgetRef ref,
  Profile profile,
) async {
  final account = accountToOpen(profile, ref.read(accountsProvider));
  if (account == null) return;
  if (account.needsReauth) {
    unawaited(
      context.push(
        Routes.addServer.path,
        extra: <String, Object?>{
          'serverUrl': account.url,
          'userName': account.userName,
        },
      ),
    );
    return;
  }
  final router = GoRouter.of(context);
  await ref.read(authProvider.notifier).switchTo(account.key);
  router.go('/');
}

Future<void> addProfile(BuildContext context) async {
  final profile = await showDialog<NewProfile>(
    context: context,
    builder: (context) => const AddProfileDialog(),
  );
  if (profile == null || !context.mounted) return;
  unawaited(
    context.push(
      Routes.addServer.path,
      extra: <String, Object?>{
        'serverUrl': profile.serverUrl,
        'userName': profile.userName,
        'newProfile': true,
      },
    ),
  );
}

Future<void> confirmRemoveProfile(
  BuildContext context,
  WidgetRef ref,
  Profile profile,
) async {
  final auth = ref.read(authProvider.notifier);
  final confirmed = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) => AlertDialog.adaptive(
      title: Text(
        'Remove ${profile.name}?',
        textAlign: TextAlign.center,
      ),
      content: const Text(
        'Their servers are signed out on this device and their downloads '
        'are deleted.',
        textAlign: TextAlign.center,
      ),
      actions: [
        AdaptiveDialogAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        AdaptiveDialogAction(
          onPressed: () => Navigator.of(context).pop(true),
          isDestructiveAction: true,
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  if (confirmed ?? false) await auth.removeProfile(profile.id);
}

class AddProfileDialog extends ConsumerStatefulWidget {
  const AddProfileDialog({super.key});

  @override
  ConsumerState<AddProfileDialog> createState() => _AddProfileDialogState();
}

class _AddProfileDialogState extends ConsumerState<AddProfileDialog> {
  ServerAccount? _server;

  @override
  Widget build(BuildContext context) {
    final servers = profileServers(ref.watch(accountsProvider));
    final server = _server ?? (servers.length == 1 ? servers.single : null);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                server == null ? 'Add a profile from' : 'Who is it?',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: server == null ? _servers(servers) : _users(server),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TvMode.isTv
                    ? TvButton(
                        label: 'Cancel',
                        onSelect: () => Navigator.of(context).pop(),
                      )
                    : TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _servers(List<ServerAccount> servers) => ListView(
    shrinkWrap: true,
    children: [
      for (final (index, server) in servers.indexed)
        _Choice(
          label: server.displayName,
          icon: Icons.dns_outlined,
          autofocus: index == 0,
          onSelect: () => setState(() => _server = server),
        ),
      _Choice(
        label: 'Another server',
        icon: Icons.add,
        onSelect: () => Navigator.of(context).pop(),
        onSelectRoute: Routes.addServer.path,
      ),
    ],
  );

  Widget _users(ServerAccount server) {
    final users = ref.watch(publicUsersProvider(server.serverId));
    return users.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => _userList(server, const []),
      data: (users) => _userList(server, users),
    );
  }

  Widget _userList(ServerAccount server, List<PublicUser> users) => ListView(
    shrinkWrap: true,
    children: [
      for (final (index, user) in users.indexed)
        _Choice(
          label: user.name,
          leading: ProfileAvatar(
            name: user.name,
            seed: user.id,
            imageUrl: user.imageUrl,
            size: 32,
          ),
          autofocus: index == 0,
          onSelect: () => Navigator.of(
            context,
          ).pop<NewProfile>((serverUrl: server.url, userName: user.name)),
        ),
      _Choice(
        label: users.isEmpty ? 'Sign in' : 'Someone else',
        icon: Icons.person_add_alt,
        autofocus: users.isEmpty,
        onSelect: () => Navigator.of(
          context,
        ).pop<NewProfile>((serverUrl: server.url, userName: null)),
      ),
    ],
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.onSelect,
    this.icon,
    this.leading,
    this.autofocus = false,
    this.onSelectRoute,
  });

  final String label;
  final IconData? icon;
  final Widget? leading;
  final bool autofocus;
  final VoidCallback onSelect;
  final String? onSelectRoute;

  void _select(BuildContext context) {
    final route = onSelectRoute;
    final router = route == null ? null : GoRouter.of(context);
    onSelect();
    if (route != null) unawaited(router!.push(route));
  }

  @override
  Widget build(BuildContext context) {
    if (TvMode.isTv) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TvButton(
          label: label,
          icon: icon ?? Icons.person_outline,
          autofocus: autofocus,
          onSelect: () => _select(context),
        ),
      );
    }
    return ListTile(
      leading: leading ?? (icon == null ? null : Icon(icon)),
      title: Text(label),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: () => _select(context),
    );
  }
}

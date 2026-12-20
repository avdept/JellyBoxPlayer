import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/account/server_account.dart';
import 'package:jplayer/src/presentation/kit/window_chrome.dart';
import 'package:jplayer/src/presentation/widgets/page_back_button.dart';
import 'package:jplayer/src/presentation/widgets/profiles.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/profile_gate_provider.dart';
import 'package:window_manager/window_manager.dart' show kWindowCaptionHeight;

class ProfilesPage extends ConsumerWidget {
  const ProfilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    final accounts = ref.watch(accountsProvider);
    final pending = ref.watch(profilePickerPendingProvider);
    final profiles = ref.watch(profilesProvider);

    final content = SafeArea(
      minimum: const EdgeInsets.all(24),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                S.of(context).whosListening,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 32),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 24,
                children: [
                  for (final profile in profiles)
                    ProfileTile(
                      label: profile.name,
                      detail: _detail(profile, accounts),
                      muted: muted,
                      avatar: PersonAvatar(profile),
                      onTap: () =>
                          unawaited(selectProfile(context, ref, profile)),
                      onLongPress: () => unawaited(
                        confirmRemoveProfile(context, ref, profile),
                      ),
                    ),
                  ProfileTile(
                    label: S.of(context).addProfile,
                    muted: muted,
                    avatar: CircleAvatar(
                      radius: 44,
                      backgroundColor: muted.withValues(alpha: 0.15),
                      child: Icon(Icons.add, size: 36, color: muted),
                    ),
                    onTap: () => unawaited(addProfile(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return WindowResizeFrame(
      child: Scaffold(
        body: Stack(
          children: [
            content,
            if (!pending)
              Positioned(
                top: showsDesktopTitleBar ? kWindowCaptionHeight : 0,
                left: 8,
                child: SafeArea(
                  child: PageBackButton(onPressed: () => context.go('/')),
                ),
              ),
            if (showsDesktopTitleBar)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: DesktopTitleBar(),
              ),
          ],
        ),
      ),
    );
  }
}

String? _detail(Profile profile, List<ServerAccount> accounts) {
  final own = accountsOf(profile, accounts);
  if (own.isNotEmpty && own.every((account) => account.needsReauth)) {
    return S.current.signInAgain;
  }
  return null;
}

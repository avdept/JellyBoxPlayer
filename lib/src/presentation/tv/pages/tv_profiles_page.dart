import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/account/server_account.dart';
import 'package:jplayer/src/presentation/tv/tv_tokens.dart';
import 'package:jplayer/src/presentation/tv/widgets/widgets.dart';
import 'package:jplayer/src/presentation/widgets/profiles.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/profile_gate_provider.dart';

class TvProfilesPage extends ConsumerWidget {
  const TvProfilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final active = ref.watch(activeProfileIdProvider);
    final pending = ref.watch(profilePickerPendingProvider);
    final profiles = ref.watch(profilesProvider);
    final focused = profiles.indexWhere((profile) => profile.id == active);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: TvTokens.pagePaddingH,
          vertical: TvTokens.pagePaddingV,
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: pending
                  ? const SizedBox(height: 40)
                  : TvButton(
                      label: S.of(context).back,
                      icon: Icons.arrow_back,
                      onSelect: () => context.go('/'),
                    ),
            ),
            const Spacer(),
            Text(S.of(context).whosListening, style: TvTokens.title),
            const SizedBox(height: 40),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 28,
                children: [
                  for (final (index, profile) in profiles.indexed)
                    _ProfileTile(
                      label: profile.name,
                      detail: _detail(profile, accounts),
                      autofocus: index == (focused < 0 ? 0 : focused),
                      avatar: PersonAvatar(profile),
                      onSelect: () =>
                          unawaited(selectProfile(context, ref, profile)),
                      onLongSelect: () => unawaited(
                        confirmRemoveProfile(context, ref, profile),
                      ),
                    ),
                  _ProfileTile(
                    label: S.of(context).addProfile,
                    avatar: const _AddAvatar(),
                    autofocus: profiles.isEmpty,
                    onSelect: () => unawaited(addProfile(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              S.of(context).tvHoldToRemoveProfile,
              style: TvTokens.caption,
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.label,
    required this.avatar,
    required this.onSelect,
    this.detail,
    this.onLongSelect,
    this.autofocus = false,
  });

  final String label;
  final String? detail;
  final Widget avatar;
  final VoidCallback onSelect;
  final VoidCallback? onLongSelect;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      autofocus: autofocus,
      debugLabel: 'profile:$label',
      onSelect: onSelect,
      onLongSelect: onLongSelect,
      builder: (context, focused) => SizedBox(
        width: 128,
        child: Column(
          children: [
            AnimatedContainer(
              duration: TvTokens.focusDuration,
              curve: TvTokens.focusCurve,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: focused ? TvTokens.focusRing : Colors.transparent,
                  width: 3,
                ),
              ),
              child: avatar,
            ),
            const SizedBox(height: 12),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: focused ? Colors.white : Colors.white70,
              ),
            ),
            if (detail case final detail?)
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TvTokens.caption,
              ),
          ],
        ),
      ),
    );
  }
}

class _AddAvatar extends StatelessWidget {
  const _AddAvatar();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 88,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white12,
      ),
      child: Icon(Icons.add, size: 40, color: Colors.white70),
    ),
  );
}

String? _detail(Profile profile, List<ServerAccount> accounts) {
  final own = accountsOf(profile, accounts);
  if (own.isNotEmpty && own.every((account) => account.needsReauth)) {
    return S.current.signInAgain;
  }
  return null;
}

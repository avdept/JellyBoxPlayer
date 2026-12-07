import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/presentation/widgets/desktop_window_chrome.dart';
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
                "Who's listening?",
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
                    _ProfileTile(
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
                  _ProfileTile(
                    label: 'Add profile',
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
                  child: BackButton(onPressed: () => context.go('/')),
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

class _ProfileTile extends StatefulWidget {
  const _ProfileTile({
    required this.label,
    required this.avatar,
    required this.muted,
    required this.onTap,
    this.detail,
    this.onLongPress,
  });

  final String label;
  final String? detail;
  final Widget avatar;
  final Color muted;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  State<_ProfileTile> createState() => _ProfileTileState();
}

class _ProfileTileState extends State<_ProfileTile> {
  var _hovered = false;
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final highlighted = _hovered || _focused;
    return InkWell(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onSecondaryTap: widget.onLongPress,
      onHover: (hovered) => setState(() => _hovered = hovered),
      onFocusChange: (focused) => setState(() => _focused = focused),
      mouseCursor: SystemMouseCursors.click,
      borderRadius: BorderRadius.circular(12),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(
          width: 104,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: highlighted ? primary : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: widget.avatar,
              ),
              const SizedBox(height: 10),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                style: DefaultTextStyle.of(context).style.copyWith(
                  fontWeight: FontWeight.w600,
                  color: highlighted ? primary : null,
                ),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              if (widget.detail case final detail?)
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: widget.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _detail(Profile profile, List<ServerAccount> accounts) {
  final own = accountsOf(profile, accounts);
  if (own.isNotEmpty && own.every((account) => account.needsReauth)) {
    return 'Sign in again';
  }
  return null;
}

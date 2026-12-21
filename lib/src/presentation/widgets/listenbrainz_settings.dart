import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_service.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/listenbrainz_connect_form.dart';

class ListenBrainzSettings extends ConsumerWidget {
  const ListenBrainzSettings({
    this.service = ListenBrainzService.listenBrainz,
    super.key,
  });

  final ListenBrainzService service;

  static final ButtonStyle _buttonStyle = TextButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  void _openConnectForm(BuildContext context) => unawaited(
    showFormModal<void>(
      context,
      builder: (context) => ListenBrainzConnectForm(service: service),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = listenBrainzAccountProviderFor(service);
    final account = ref.watch(provider);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);

    return switch (account.status) {
      ListenBrainzStatus.loading => const SizedBox.shrink(),
      ListenBrainzStatus.connected => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              S.of(context).connectedAs(account.userName ?? ''),
              style: TextStyle(color: muted),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => unawaited(
              ref.read(provider.notifier).disconnect(),
            ),
            style: _buttonStyle,
            child: Text(S.of(context).disconnect),
          ),
        ],
      ),
      ListenBrainzStatus.disconnected ||
      ListenBrainzStatus.connecting ||
      ListenBrainzStatus.tokenRejected => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (account.status == ListenBrainzStatus.tokenRejected)
            if (account.error case final error?)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  error,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          TextButton.icon(
            onPressed: account.status == ListenBrainzStatus.connecting
                ? null
                : () => _openConnectForm(context),
            style: _buttonStyle,
            icon: const Icon(Icons.link),
            label: Text(S.of(context).connectService(service.name)),
          ),
        ],
      ),
    };
  }
}

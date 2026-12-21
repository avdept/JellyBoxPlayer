import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';

class LinkPrivacySheet extends StatelessWidget {
  const LinkPrivacySheet({super.key});

  static Future<void> show(BuildContext context) => showFormModal<void>(
    context,
    width: 640,
    builder: (context) => const LinkPrivacySheet(),
  );

  static List<(String, List<String>)> get _sections => [
    (
      S.current.linkPrivacyContinuityTitle,
      [
        S.current.linkPrivacyContinuitySession,
        S.current.linkPrivacyContinuityIds,
        S.current.linkPrivacyContinuityLatest,
      ],
    ),
    (
      S.current.linkPrivacyRelayTitle,
      [
        S.current.linkPrivacyRelayEncrypted,
        S.current.linkPrivacyRelaySameNetwork,
        S.current.linkPrivacyRelayDiagnostics,
      ],
    ),
    (
      S.current.linkPrivacyArtworkTitle,
      [
        S.current.linkPrivacyArtworkFanart,
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModalFormHeader(S.of(context).whatLinkSees),
          const SizedBox(height: 8),
          for (final (title, lines) in _sections) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        '•  ',
                        style: TextStyle(fontSize: 14, color: muted),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        line,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.3,
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ModalFormActions.buttonStyle(context, primary: true),
              child: Text(S.of(context).gotIt),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/shell/settings/support_links.dart';

class SupportSettings extends StatelessWidget {
  const SupportSettings({super.key});

  static IconData _icon(SupportLinkId id) => switch (id) {
    SupportLinkId.email => Icons.mail_outline,
    SupportLinkId.log => Icons.description_outlined,
    SupportLinkId.discord => Icons.discord,
    SupportLinkId.github => Icons.bug_report_outlined,
    SupportLinkId.donate => Icons.coffee_outlined,
  };

  void _open(BuildContext context, SupportLink link) {
    final messenger = ScaffoldMessenger.of(context);
    unawaited(
      link.open(
        context,
        (message) => messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            supportIntro,
            style: TextStyle(
              fontSize: 14,
              height: 1.3,
              color: theme.colorScheme.onPrimary.withValues(
                alpha: 0.7,
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final link in supportLinks())
            Builder(
              builder: (context) => _tile(
                theme: theme,
                icon: _icon(link.id),
                title: link.title,
                subtitle: link.subtitle,
                onTap: () => _open(context, link),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tile({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: theme.colorScheme.onPrimary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          mouseCursor: WidgetStateMouseCursor.clickable,
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 26, color: theme.colorScheme.onPrimary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.2,
                          color: theme.colorScheme.onPrimary.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onPrimary.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

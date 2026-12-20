import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/tv/tv_tokens.dart';
import 'package:jplayer/src/presentation/tv/widgets/tv_button.dart';

class TvConfirmDialog extends StatelessWidget {
  const TvConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.confirmIcon,
    super.key,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final IconData? confirmIcon;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    IconData? confirmIcon,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => TvConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        confirmIcon: confirmIcon,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(message, style: TvTokens.body),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TvButton(
                  label: S.of(context).cancel,
                  autofocus: true,
                  onSelect: () => Navigator.of(context).pop(false),
                ),
                const SizedBox(width: 10),
                TvButton(
                  label: confirmLabel,
                  icon: confirmIcon,
                  primary: true,
                  onSelect: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

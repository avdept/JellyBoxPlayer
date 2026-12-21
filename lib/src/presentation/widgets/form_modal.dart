import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/shell/dismiss_on_escape.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

export 'package:jplayer/src/presentation/shell/dismiss_on_escape.dart';

Future<T?> showAppDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showAdaptiveDialog<T>(
  context: context,
  builder: (context) => dismissOnEscape(context, builder(context)),
);

Future<T?> showFormModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double width = 360,
}) {
  final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  if (device.isDesktop) {
    return showAppDialog<T>(
      context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: width,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
            child: SingleChildScrollView(child: builder(context)),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    backgroundColor: AppColors.from(context).sheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        top: 12,
        bottom: 16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: dismissOnEscape(context, builder(context)),
      ),
    ),
  );
}

class ModalFormHeader extends StatelessWidget {
  const ModalFormHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ),
        HoverIconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: S.of(context).close,
          color: theme.colorScheme.onPrimary.withValues(alpha: 0.6),
          hoverColor: theme.colorScheme.onPrimary,
          iconSize: 24,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}

class ModalFormActions extends StatelessWidget {
  const ModalFormActions({
    required this.submitLabel,
    required this.onSubmit,
    this.busy = false,
    super.key,
  });

  final String submitLabel;
  final VoidCallback? onSubmit;
  final bool busy;

  static ButtonStyle buttonStyle(
    BuildContext context, {
    bool primary = false,
  }) => TextButton.styleFrom(
    backgroundColor: primary ? Theme.of(context).colorScheme.primary : null,
    foregroundColor: primary ? AppColors.from(context).onPrimaryFill : null,
    disabledForegroundColor: primary
        ? AppColors.from(context).onPrimaryFill.withValues(alpha: 0.6)
        : null,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  );

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        style: buttonStyle(context),
        child: Text(S.of(context).cancel),
      ),
      TextButton(
        onPressed: busy ? null : onSubmit,
        style: buttonStyle(context, primary: true),
        child: busy
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(submitLabel),
      ),
    ],
  );
}

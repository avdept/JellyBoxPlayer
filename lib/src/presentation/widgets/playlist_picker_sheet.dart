import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';

class PlaylistPickerSheet extends ConsumerWidget {
  const PlaylistPickerSheet({required this.isDesktop, super.key});

  final bool isDesktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final data = ref.watch(playlistsProvider);
    final formKey = GlobalKey<FormState>();

    if (data.isLoading) {
      return _shell(
        context,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: TextLinesShimmer(
            count: 2,
            lineHeight: 28,
            alignment: CrossAxisAlignment.stretch,
          ),
        ),
      );
    }

    return _shell(
      context,
      child: Flex(
        mainAxisSize: MainAxisSize.min,
        direction: Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                S.of(context).addToPlaylist,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              HoverIconButton(
                icon: const Icon(Icons.close),
                tooltip: S.of(context).close,
                iconSize: 24,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Form(
            key: formKey,
            child: DropdownButtonFormField<LibraryItem>(
              onSaved: (value) => Navigator.of(context).pop(value),
              hint: Text(
                S.of(context).selectAPlaylist,
                style: const TextStyle(fontSize: 14),
              ),
              onChanged: (_) {},
              items: data.value?.items
                  .where((p) => !p.readOnly && !p.isMood)
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(p.name),
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 36),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: AppColors.from(context).onPrimaryFill,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                    }
                  },
                  child: Text(S.of(context).addToPlaylist),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shell(BuildContext context, {required Widget child}) => Container(
    decoration: BoxDecoration(
      color: AppColors.from(context).sheet,
      borderRadius: BorderRadius.circular(isDesktop ? 6 : 0),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: SizedBox(
          width: isDesktop ? 380 : double.infinity,
          child: child,
        ),
      ),
    ),
  );
}

Future<LibraryItem?> showPlaylistPicker(
  BuildContext context, {
  required bool isDesktop,
}) {
  if (isDesktop) {
    return showAppDialog<LibraryItem>(
      context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: const PlaylistPickerSheet(isDesktop: true),
      ),
    );
  }
  return showModalBottomSheet<LibraryItem>(
    backgroundColor: AppColors.from(context).sheetAlt,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
    ),
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) =>
        dismissOnEscape(context, const PlaylistPickerSheet(isDesktop: false)),
  );
}

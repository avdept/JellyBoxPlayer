import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/presentation/shell/smart_ref_picking.dart';
import 'package:jplayer/src/presentation/shell/smart_rule_editing.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/app_text_input.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_modal_theme.dart';

Future<List<RuleRef>?> showSmartRefPicker(
  BuildContext context, {
  required String title,
  required RefSearch search,
  required List<RuleRef> selected,
}) => showFormModal<List<RuleRef>>(
  context,
  width: 440,
  builder: (_) =>
      SmartRefPicker(title: title, search: search, selected: selected),
);

class SmartRefPicker extends StatefulWidget {
  const SmartRefPicker({
    required this.title,
    required this.search,
    required this.selected,
    super.key,
  });

  final String title;
  final RefSearch search;
  final List<RuleRef> selected;

  @override
  State<SmartRefPicker> createState() => _SmartRefPickerState();
}

class _SmartRefPickerState extends State<SmartRefPicker>
    with SmartRefPicking<SmartRefPicker> {
  @override
  RefSearch get refSearch => widget.search;

  @override
  List<RuleRef> get initialRefs => widget.selected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    final shown = shownRefs;
    return SmartModalTheme(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModalFormHeader(widget.title),
            const SizedBox(height: 12),
            AppTextInput(
              hint: S.of(context).search,
              autofocus: true,
              onChanged: onRefQueryChanged,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 320,
              child: refsLoading && shown.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : refsFailed && shown.isEmpty
                  ? Center(
                      child: Text(
                        S.of(context).couldNotLoadList,
                        style: TextStyle(color: colors.secondaryText),
                      ),
                    )
                  : shown.isEmpty
                  ? Center(
                      child: Text(
                        S.of(context).nothingFoundDot,
                        style: TextStyle(color: colors.secondaryText),
                      ),
                    )
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final ref = shown[index];
                        return AppCheckbox(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          value: pickedRefs.contains(ref),
                          expand: true,
                          label: Text(ref.name),
                          onChanged: (_) => toggleRef(ref),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ModalFormActions.buttonStyle(context),
                  child: Text(S.of(context).cancel),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(pickedRefs),
                  style: ModalFormActions.buttonStyle(context, primary: true),
                  child: Text(S.of(context).done),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/app_text_input.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_modal_theme.dart';

typedef RefSearch = Future<List<RuleRef>> Function(String query);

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

class _SmartRefPickerState extends State<SmartRefPicker> {
  late final List<RuleRef> _selected = [...widget.selected];
  List<RuleRef> _results = const [];
  var _loading = true;
  var _failed = false;
  var _generation = 0;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    unawaited(_load(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_load(query.trim())),
    );
  }

  Future<void> _load(String query) async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final results = await widget.search(query);
      if (!mounted || generation != _generation) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _toggle(RuleRef ref) => setState(() {
    if (!_selected.remove(ref)) _selected.add(ref);
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    final shown = [
      ..._selected,
      for (final ref in _results)
        if (!_selected.contains(ref)) ref,
    ];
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
              onChanged: _onQueryChanged,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 320,
              child: _loading && shown.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _failed && shown.isEmpty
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
                          value: _selected.contains(ref),
                          expand: true,
                          label: Text(ref.name),
                          onChanged: (_) => _toggle(ref),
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
                  onPressed: () => Navigator.of(context).pop(_selected),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/shell/smart_playlist_editing.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/app_chip.dart';
import 'package:jplayer/src/presentation/widgets/app_text_input.dart';
import 'package:jplayer/src/presentation/widgets/choice_chips.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_modal_theme.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_actions.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_rule_rows.dart';

Future<SmartPlaylist?> showSmartPlaylistEditor(
  BuildContext context, {
  SmartPlaylist? existing,
}) {
  if (DeviceType.fromScreenSize(MediaQuery.sizeOf(context)).isDesktop) {
    return showFormModal<SmartPlaylist>(
      context,
      width: 760,
      builder: (_) => SmartPlaylistEditor(existing: existing),
    );
  }
  return showModalBottomSheet<SmartPlaylist>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.from(context).sheet,
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: 640),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
    ),
    builder: (context) => dismissOnEscape(
      context,
      SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.95,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SmartPlaylistEditor(existing: existing, inSheet: true),
        ),
      ),
    ),
  );
}

class SmartPlaylistEditor extends ConsumerStatefulWidget {
  const SmartPlaylistEditor({this.existing, this.inSheet = false, super.key});

  final SmartPlaylist? existing;
  final bool inSheet;

  @override
  ConsumerState<SmartPlaylistEditor> createState() =>
      _SmartPlaylistEditorState();
}

class _SmartPlaylistEditorState extends ConsumerState<SmartPlaylistEditor>
    with SmartPlaylistEditing<SmartPlaylistEditor> {
  static const _previewRows = 5;

  @override
  SmartPlaylist? get existing => widget.existing;

  @override
  Future<bool> confirmLiveRefresh(SmartPlaylist playlist) =>
      confirmEveryTimeRefresh(context, ref, playlist);

  @override
  void onSaved(SmartPlaylist saved) => Navigator.of(context).pop(saved);

  @override
  Widget build(BuildContext context) {
    final sections = [
      if (creating) ..._presets(),
      _label(S.current.name),
      AppTextInput(
        controller: nameController,
        fontSize: 16,
        autofocus: creating && !widget.inSheet,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 16),
      ..._ruleSection(),
      const SizedBox(height: 12),
      ..._shapeSection(),
      const SizedBox(height: 12),
      _label(S.of(context).smartRefreshSection),
      ChoiceChips<SmartRefresh>(
        values: SmartRefresh.values,
        selected: refresh,
        label: (refresh) => Text(smartRefreshLabel(refresh)),
        onSelected: setRefresh,
        layout: (chips) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(spacing: 6, children: chips),
        ),
      ),
      const SizedBox(height: 16),
      _previewSection(),
    ];
    final title = creating
        ? S.current.newSmartPlaylist
        : S.current.editSmartPlaylist;
    if (!widget.inSheet) {
      return SmartModalTheme(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ModalFormHeader(title),
              const SizedBox(height: 12),
              ...sections,
              const SizedBox(height: 20),
              _actions(),
            ],
          ),
        ),
      );
    }
    return SmartModalTheme(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: ModalFormHeader(title),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: sections,
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _actions(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {List<Widget> trailing = const []}) {
    final style = TextStyle(
      fontSize: 12,
      color: AppColors.from(context).secondaryText,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: DefaultTextStyle.merge(
        style: style,
        child: Row(
          children: [
            Text(text, style: style),
            ...trailing,
          ],
        ),
      ),
    );
  }

  List<Widget> _presets() {
    return [
      _label(S.of(context).smartStartFrom),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final preset in presets)
            AppChip(
              label: Text(preset.name),
              onPressed: () => applyPreset(preset),
            ),
        ],
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _ruleSection() {
    final children = rules.root.children;
    final keys = nodeKeys;
    final choices = fields;
    return [
      SmartMatchLine(match: rules.root.match, onChanged: setMatch),
      const SizedBox(height: 8),
      for (final (index, node) in children.indexed)
        _node(index, node, keys[index], choices),
      Wrap(
        spacing: 8,
        children: [
          SmartAddButton(label: S.current.smartAddRule, onPressed: addRule),
          SmartAddButton(label: S.current.smartAddGroup, onPressed: addGroup),
        ],
      ),
    ];
  }

  Widget _node(int index, RuleNode node, int key, List<SmartField> fields) =>
      switch (node) {
        SmartRule() => SmartRuleRow(
          key: ValueKey('rule-$key'),
          keyPrefix: 'rule-$key',
          rule: node,
          fields: fields,
          searchFor: searchFor,
          onChanged: (next) => changeNode(index, next),
          onRemove: () => removeNode(index),
        ),
        RuleGroup() => SmartGroupBox(
          key: ValueKey('group-$key'),
          keyPrefix: 'group-$key',
          group: node,
          fields: fields,
          searchFor: searchFor,
          onChanged: (next) => changeNode(index, next),
          onRemove: () => removeNode(index),
        ),
      };

  List<Widget> _shapeSection() {
    final sort = rules.sort;
    final linked = ref.watch(linkSignedInProvider);
    return [
      _label(S.of(context).smartOrder),
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SmartSelect<SmartSortField>(
            value: sort.field,
            values: sortFields,
            label: (field) => smartSortLabel(field, linked: linked),
            onChanged: setSortField,
          ),
          if (sort.field != SmartSortField.random)
            SmartSelect<bool>(
              value: sort.descending,
              values: const [true, false],
              label: (descending) =>
                  descending ? S.current.highestFirst : S.current.lowestFirst,
              onChanged: (descending) =>
                  setSortDescending(descending: descending),
            ),
        ],
      ),
      const SizedBox(height: 8),
      _label(S.of(context).smartLimit),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 6,
          children: [
            for (final option in SmartLimit.values)
              SmartChoiceChip(
                label: switch (option) {
                  SmartLimit.none => S.current.noLimit,
                  SmartLimit.songs => S.current.songs,
                  SmartLimit.minutes => S.current.minutes,
                },
                selected: option == limit,
                onSelected: () => pickLimit(option),
                field: option == SmartLimit.none
                    ? null
                    : SmartChipField(
                        key: ValueKey('limit-${option.name}'),
                        autofocus: limitJustPicked,
                        invalid: limitMissing,
                        initial:
                            '${(option == SmartLimit.songs ? rules.maxSongs : rules.maxMinutes) ?? ''}',
                        onChanged: setLimitValue,
                      ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          AppCheckbox(
            value: perArtist,
            label: Text(S.current.smartAtMost),
            onChanged: (on) => setPerArtist(on: on),
          ),
          if (perArtist)
            SmartTextField(
              numeric: true,
              whole: true,
              invalid: perArtistMissing,
              initial: '${rules.maxPerArtist ?? ''}',
              onChanged: setPerArtistValue,
            ),
          Text(S.of(context).smartSongsPerArtist),
        ],
      ),
    ];
  }

  Widget _previewSection() {
    final colors = AppColors.from(context);
    final secondary = TextStyle(fontSize: 13, color: colors.secondaryText);
    if (!hasRules) {
      return Text(S.current.smartAddRuleToPreview, style: secondary);
    }
    if (!rules.isValid) {
      return Text(
        S.of(context).smartFinishRulesToPreview,
        style: secondary,
      );
    }
    final preview = this.preview;
    final scanned = this.scanned;
    final children = <Widget>[];
    if (!previewRunning && previewError != null) {
      children.add(
        Text(S.of(context).smartPreviewFailed, style: secondary),
      );
    }
    if (preview != null) {
      children.addAll([
        const SizedBox(height: 4),
        Text(
          smartPreviewCount(preview),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        if (preview.truncated)
          Text(smartPreviewTruncatedNote, style: secondary),
        for (final song in preview.songs.take(_previewRows))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${song.name} · ${song.artistLabel}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: secondary,
            ),
          ),
      ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(
          S.of(context).preview,
          trailing: [
            if (previewRunning) ...[
              const SizedBox(width: 10),
              const SizedBox.square(
                dimension: 10,
                child: CircularProgressIndicator(strokeWidth: 1.5),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  scanned == null
                      ? S.of(context).checkingYourLibrary
                      : S.of(context).checkedSongs(scanned),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        ...children,
      ],
    );
  }

  Widget _actions() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (error case final message?)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            message,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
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
            onPressed: canSave ? save : null,
            style: ModalFormActions.buttonStyle(context, primary: true),
            child: busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(creating ? S.current.create : S.current.save),
          ),
        ],
      ),
    ],
  );
}

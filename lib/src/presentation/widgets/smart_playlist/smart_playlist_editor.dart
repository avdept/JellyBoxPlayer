import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_presets.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlists_notifier.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_rule_search.dart';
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
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_ref_picker.dart';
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

class _SmartPlaylistEditorState extends ConsumerState<SmartPlaylistEditor> {
  static const _previewDelay = Duration(milliseconds: 700);
  static const _previewRows = 5;
  static const _codecs = [
    'flac',
    'alac',
    'mp3',
    'aac',
    'opus',
    'vorbis',
    'wav',
    'aiff',
    'wma',
    'dsd',
  ];

  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late SmartRules _rules =
      widget.existing?.rules ??
      SmartRules(
        root: RuleGroup(children: [SmartRule.initial(SmartField.genre)]),
        maxSongs: 100,
      );
  late SmartRefresh _refresh = widget.existing?.refresh ?? SmartRefresh.daily;
  late _Limit _limit = _rules.maxMinutes != null
      ? _Limit.minutes
      : _rules.maxSongs != null
      ? _Limit.songs
      : _Limit.none;
  late bool _perArtist = _rules.maxPerArtist != null;
  var _focusLimit = false;

  SmartResult? _preview;
  int? _scanned;
  Object? _previewError;
  var _previewRunning = false;
  var _previewAgain = false;
  Timer? _previewTimer;
  String? _error;
  var _busy = false;
  var _nodeKeys = <int>[];
  var _nextKey = 0;

  bool get _creating => widget.existing == null;

  bool get _hasRules => _rules.root.allRules.isNotEmpty;

  bool get _limitMissing => switch (_limit) {
    _Limit.none => false,
    _Limit.songs => _unset(_rules.maxSongs),
    _Limit.minutes => _unset(_rules.maxMinutes),
  };

  bool get _perArtistMissing => _perArtist && _unset(_rules.maxPerArtist);

  bool _unset(int? value) => value == null || value < 1;

  bool get _canSave =>
      !_busy &&
      _name.text.trim().isNotEmpty &&
      _hasRules &&
      _rules.isValid &&
      !_limitMissing &&
      !_perArtistMissing;

  @override
  void initState() {
    super.initState();
    _schedulePreview(immediately: true);
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    _name.dispose();
    super.dispose();
  }

  void _setRules(SmartRules next) {
    setState(() => _rules = next);
    _schedulePreview();
  }

  void _setRoot(List<RuleNode> children, List<int> keys) {
    _nodeKeys = keys;
    _setRules(_rules.copyWith(root: _rules.root.copyWith(children: children)));
  }

  void _schedulePreview({bool immediately = false}) {
    _previewTimer?.cancel();
    _previewTimer = Timer(
      immediately ? Duration.zero : _previewDelay,
      () => unawaited(_runPreview()),
    );
  }

  Future<void> _runPreview() async {
    if (_previewRunning) {
      _previewAgain = true;
      return;
    }
    final rules = _rules;
    if (!_hasRules || !rules.isValid) {
      setState(() {
        _preview = null;
        _previewError = null;
      });
      return;
    }
    setState(() {
      _previewRunning = true;
      _scanned = null;
    });
    try {
      final result = await ref
          .read(smartPlaylistRefresherProvider)
          .preview(
            rules,
            playlistId: widget.existing?.id,
            onProgress: (scanned) {
              if (mounted) setState(() => _scanned = scanned);
            },
          );
      if (!mounted) return;
      setState(() {
        if (identical(rules, _rules)) _preview = result;
        _previewError = null;
      });
    } on Object catch (error) {
      if (mounted) setState(() => _previewError = error);
    } finally {
      if (mounted) setState(() => _previewRunning = false);
      if (_previewAgain && mounted) {
        _previewAgain = false;
        unawaited(_runPreview());
      }
    }
  }

  void _applyPreset(SmartPreset preset) {
    if (_name.text.trim().isEmpty ||
        smartPresets.any((p) => p.name == _name.text.trim())) {
      _name.text = preset.name;
    }
    _nodeKeys = [for (final _ in preset.rules.root.children) _nextKey++];
    _setRules(preset.rules);
  }

  RefSearch _searchFor(SmartField field) => switch (field) {
    SmartField.codec => (query) async => [
      for (final codec in _codecs)
        if (query.isEmpty || codec.contains(query.toLowerCase()))
          RuleRef(id: codec, name: codec.toUpperCase()),
    ],
    _ =>
      (query) => ref
          .read(smartRuleSearchProvider)
          .search(field, query, excludePlaylistId: widget.existing?.id),
  };

  Future<void> _save() async {
    if (!_canSave) return;
    final existing = widget.existing;
    if (existing != null &&
        _refresh == SmartRefresh.live &&
        existing.refresh != SmartRefresh.live &&
        !await confirmEveryTimeRefresh(context, ref, existing)) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final notifier = ref.read(smartPlaylistsProvider.notifier);
    try {
      final saved = existing == null
          ? await notifier.create(
              name: _name.text.trim(),
              rules: _rules,
              refresh: _refresh,
            )
          : await notifier.edit(
              existing.id,
              name: _name.text.trim(),
              rules: _rules,
              refresh: _refresh,
            );
      if (existing == null) {
        await ref
            .read(playlistCoversProvider.notifier)
            .save(
              saved.id,
              PlaylistCoverDesign.initial(
                saved.name,
                seed: saved.id.hashCode,
              ).copyWith(icon: () => 'sparkle'),
            )
            .catchError((Object _) {});
      }
      if (mounted) Navigator.of(context).pop(saved);
    } on SmartPlaylistCycle {
      _fail(S.current.smartPlaylistCycle);
    } on InvalidSmartRules {
      _fail(S.current.smartRulesIncomplete);
    } on Object catch (error) {
      _fail(S.current.couldNotSaveError('$error'));
    }
  }

  void _fail(String message) {
    if (mounted) {
      setState(() {
        _busy = false;
        _error = message;
      });
    }
  }

  bool get _ratings => ref.read(serverCapabilitiesProvider).ratings;

  bool get _albumRatings {
    final capabilities = ref.read(serverCapabilitiesProvider);
    return capabilities.ratings && capabilities.albumRatingSort;
  }

  bool get _artistRatings {
    final capabilities = ref.read(serverCapabilitiesProvider);
    return capabilities.ratings && capabilities.artistRatingSort;
  }

  List<SmartField> get _fields => [
    for (final field in SmartField.values)
      if (switch (field) {
        SmartField.rating => _ratings,
        SmartField.albumRating => _albumRatings,
        SmartField.artistRating => _artistRatings,
        _ => true,
      })
        field,
  ];

  @override
  Widget build(BuildContext context) {
    final sections = [
      if (_creating) ..._presets(),
      _label(S.of(context).name),
      AppTextInput(
        controller: _name,
        fontSize: 16,
        autofocus: _creating && !widget.inSheet,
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
        selected: _refresh,
        label: (refresh) => Text(smartRefreshLabel(refresh)),
        onSelected: (refresh) => setState(() => _refresh = refresh),
        layout: (chips) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(spacing: 6, children: chips),
        ),
      ),
      const SizedBox(height: 16),
      _previewSection(),
    ];
    final title = _creating
        ? S.of(context).newSmartPlaylist
        : S.of(context).editSmartPlaylist;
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
    final ratings = _ratings;
    return [
      _label(S.of(context).smartStartFrom),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final preset in smartPresets)
            if (!preset.needsRatings || ratings)
              AppChip(
                label: Text(preset.name),
                onPressed: () => _applyPreset(preset),
              ),
        ],
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _ruleSection() {
    final children = _rules.root.children;
    if (_nodeKeys.length != children.length) {
      _nodeKeys = [for (final _ in children) _nextKey++];
    }
    final fields = _fields;
    return [
      SmartMatchLine(
        match: _rules.root.match,
        onChanged: (match) => _setRules(
          _rules.copyWith(root: _rules.root.copyWith(match: match)),
        ),
      ),
      const SizedBox(height: 8),
      for (final (index, node) in children.indexed)
        _node(index, node, children, fields),
      Wrap(
        spacing: 8,
        children: [
          SmartAddButton(
            label: S.of(context).smartAddRule,
            onPressed: () => _setRoot(
              [...children, SmartRule.initial(SmartField.genre)],
              [..._nodeKeys, _nextKey++],
            ),
          ),
          SmartAddButton(
            label: S.of(context).smartAddGroup,
            onPressed: () => _setRoot(
              [
                ...children,
                RuleGroup(
                  match: _rules.root.match == RuleMatch.all
                      ? RuleMatch.any
                      : RuleMatch.all,
                  children: [SmartRule.initial(SmartField.genre)],
                ),
              ],
              [..._nodeKeys, _nextKey++],
            ),
          ),
        ],
      ),
    ];
  }

  Widget _node(
    int index,
    RuleNode node,
    List<RuleNode> children,
    List<SmartField> fields,
  ) {
    final key = _nodeKeys[index];
    void change(RuleNode next) =>
        _setRoot([...children]..[index] = next, _nodeKeys);
    void remove() => _setRoot(
      [...children]..removeAt(index),
      [..._nodeKeys]..removeAt(index),
    );
    return switch (node) {
      SmartRule() => SmartRuleRow(
        key: ValueKey('rule-$key'),
        keyPrefix: 'rule-$key',
        rule: node,
        fields: fields,
        searchFor: _searchFor,
        onChanged: change,
        onRemove: remove,
      ),
      RuleGroup() => SmartGroupBox(
        key: ValueKey('group-$key'),
        keyPrefix: 'group-$key',
        group: node,
        fields: fields,
        searchFor: _searchFor,
        onChanged: change,
        onRemove: remove,
      ),
    };
  }

  List<Widget> _shapeSection() {
    final sort = _rules.sort;
    final limit = _limit;
    final linked = ref.watch(linkSignedInProvider);
    return [
      _label(S.of(context).smartOrder),
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SmartSelect<SmartSortField>(
            value: sort.field,
            values: [
              for (final field in SmartSortField.values)
                if (field != SmartSortField.rating ||
                    field == sort.field ||
                    _ratings)
                  field,
            ],
            label: (field) => smartSortLabel(field, linked: linked),
            onChanged: (field) => _setRules(
              _rules.copyWith(
                sort: SmartSort(
                  field,
                  descending:
                      field != SmartSortField.title &&
                      field != SmartSortField.artist &&
                      field != SmartSortField.album,
                ),
              ),
            ),
          ),
          if (sort.field != SmartSortField.random)
            SmartSelect<bool>(
              value: sort.descending,
              values: const [true, false],
              label: (descending) =>
                  descending
                  ? S.of(context).highestFirst
                  : S.of(context).lowestFirst,
              onChanged: (descending) => _setRules(
                _rules.copyWith(
                  sort: SmartSort(
                    sort.field,
                    descending: descending,
                    window: sort.window,
                  ),
                ),
              ),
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
            for (final option in _Limit.values)
              SmartChoiceChip(
                label: switch (option) {
                  _Limit.none => S.of(context).noLimit,
                  _Limit.songs => S.of(context).songs,
                  _Limit.minutes => S.of(context).minutes,
                },
                selected: option == limit,
                onSelected: () {
                  _limit = option;
                  _focusLimit = true;
                  _setRules(
                    _rules.copyWith(
                      maxSongs: () => option == _Limit.songs ? 100 : null,
                      maxMinutes: () => option == _Limit.minutes ? 120 : null,
                    ),
                  );
                },
                field: option == _Limit.none
                    ? null
                    : SmartChipField(
                        key: ValueKey('limit-${option.name}'),
                        autofocus: _focusLimit,
                        invalid: _limitMissing,
                        initial:
                            '${(option == _Limit.songs ? _rules.maxSongs : _rules.maxMinutes) ?? ''}',
                        onChanged: (text) {
                          final value = int.tryParse(text);
                          _setRules(
                            option == _Limit.songs
                                ? _rules.copyWith(maxSongs: () => value)
                                : _rules.copyWith(maxMinutes: () => value),
                          );
                        },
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
            value: _perArtist,
            label: Text(S.of(context).smartAtMost),
            onChanged: (on) {
              _perArtist = on;
              _setRules(
                _rules.copyWith(maxPerArtist: () => _perArtist ? 3 : null),
              );
            },
          ),
          if (_perArtist)
            SmartTextField(
              numeric: true,
              whole: true,
              invalid: _perArtistMissing,
              initial: '${_rules.maxPerArtist ?? ''}',
              onChanged: (text) => _setRules(
                _rules.copyWith(maxPerArtist: () => int.tryParse(text)),
              ),
            ),
          Text(S.of(context).smartSongsPerArtist),
        ],
      ),
    ];
  }

  Widget _previewSection() {
    final colors = AppColors.from(context);
    final secondary = TextStyle(fontSize: 13, color: colors.secondaryText);
    if (!_hasRules) {
      return Text(S.of(context).smartAddRuleToPreview, style: secondary);
    }
    if (!_rules.isValid) {
      return Text(
        S.of(context).smartFinishRulesToPreview,
        style: secondary,
      );
    }
    final preview = _preview;
    final scanned = _scanned;
    final children = <Widget>[];
    if (!_previewRunning && _previewError != null) {
      children.add(
        Text(S.of(context).smartPreviewFailed, style: secondary),
      );
    }
    if (preview != null) {
      final allKept = preview.songs.length == preview.matched;
      final summary = switch ((preview.truncated, allKept)) {
        (true, true) => S.of(context).smartAtLeastMatch(preview.matched),
        (false, true) => S.of(context).smartMatch(preview.matched),
        (true, false) => S.of(
          context,
        ).smartAtLeastMatchKept(preview.matched, preview.songs.length),
        (false, false) => S.of(
          context,
        ).smartMatchKept(preview.matched, preview.songs.length),
      };
      children.addAll([
        const SizedBox(height: 4),
        Text(
          summary,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        if (preview.truncated)
          Text(
            S.of(context).smartPreviewTruncatedNote,
            style: secondary,
          ),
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
            if (_previewRunning) ...[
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
      if (_error case final error?)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            error,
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
            onPressed: _canSave ? _save : null,
            style: ModalFormActions.buttonStyle(context, primary: true),
            child: _busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    _creating ? S.of(context).create : S.of(context).save,
                  ),
          ),
        ],
      ),
    ],
  );
}

enum _Limit { none, songs, minutes }

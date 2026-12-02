import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_presets.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/user_playlists_provider.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlists_notifier.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/app_chip.dart';
import 'package:jplayer/src/presentation/widgets/choice_chips.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';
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

  SmartResult? _preview;
  SmartProgress? _progress;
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

  bool get _canSave =>
      !_busy && _name.text.trim().isNotEmpty && _hasRules && _rules.isValid;

  @override
  void initState() {
    super.initState();
    _nodeKeys = [for (final _ in _rules.root.children) _nextKey++];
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
      _progress = null;
    });
    try {
      final result = await ref
          .read(smartPlaylistRefresherProvider)
          .preview(
            rules,
            playlistId: widget.existing?.id,
            onProgress: (progress) {
              if (mounted) setState(() => _progress = progress);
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

  RefSearch _searchFor(SmartField field) {
    final client = ref.read(mediaServerClientProvider);
    final libraryId = ref.read(currentLibraryProvider).valueOrNull?.id;
    bool matches(String name, String query) =>
        query.isEmpty || name.toLowerCase().contains(query.toLowerCase());
    List<RuleRef> refs(Iterable<LibraryItem> items) => [
      for (final item in items) RuleRef(id: item.id, name: item.name),
    ];

    return switch (field) {
      SmartField.genre => (query) async {
        final page = await client.getGenres(
          LibraryQuery(libraryId: libraryId, limit: 1000),
        );
        return refs(page.items.where((g) => matches(g.name, query)));
      },
      SmartField.artist || SmartField.albumArtist => (query) async {
        final page = query.isEmpty
            ? await client.getArtists(
                LibraryQuery(libraryId: libraryId, limit: 50),
              )
            : await client.searchArtists(
                SearchQuery(term: query, libraryId: libraryId, limit: 50),
              );
        return refs(page.items);
      },
      SmartField.album => (query) async {
        final page = query.isEmpty
            ? await client.getAlbums(
                LibraryQuery(
                  libraryId: libraryId,
                  limit: 50,
                  sort: ItemSort.dateCreated,
                  direction: SortDirection.descending,
                ),
              )
            : await client.searchAlbums(
                SearchQuery(term: query, libraryId: libraryId, limit: 50),
              );
        return refs(page.items);
      },
      SmartField.playlist => (query) async {
        final server = await client.getPlaylists(
          const LibraryQuery(limit: 500),
        );
        return refs(
          [
            ...ref.read(userPlaylistsProvider),
            ...ref.read(smartPlaylistItemsProvider),
            ...server.items,
          ].where(
            (p) => p.id != widget.existing?.id && matches(p.name, query),
          ),
        );
      },
      SmartField.codec => (query) async => [
        for (final codec in _codecs)
          if (matches(codec, query))
            RuleRef(id: codec, name: codec.toUpperCase()),
      ],
      _ => (_) async => const [],
    };
  }

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final notifier = ref.read(smartPlaylistsProvider.notifier);
    try {
      final existing = widget.existing;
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
      _fail('A playlist in these rules already uses this one.');
    } on InvalidSmartRules {
      _fail('Some rules are incomplete.');
    } on Object catch (error) {
      _fail("Couldn't save: $error");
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

  List<SmartField> get _fields {
    final ratings = ref.read(serverCapabilitiesProvider).ratings;
    return [
      for (final field in SmartField.values)
        if (field != SmartField.rating || ratings) field,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final sections = [
      if (_creating) ..._presets(),
      LabeledTextField(
        label: 'Name',
        controller: _name,
        autofocus: _creating && !widget.inSheet,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 16),
      ..._ruleSection(),
      const SizedBox(height: 12),
      ..._shapeSection(),
      const SizedBox(height: 12),
      _label('Refresh'),
      ChoiceChips<SmartRefresh>(
        values: SmartRefresh.values,
        selected: _refresh,
        label: (refresh) => Text(smartRefreshLabel(refresh)),
        onSelected: (refresh) => setState(() => _refresh = refresh),
      ),
      const SizedBox(height: 16),
      _previewSection(),
    ];
    final title = _creating ? 'New smart playlist' : 'Edit smart playlist';
    if (!widget.inSheet) {
      return Padding(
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
      );
    }
    return Column(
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
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: AppColors.from(context).secondaryText,
      ),
    ),
  );

  List<Widget> _presets() {
    final ratings = ref.read(serverCapabilitiesProvider).ratings;
    return [
      _label('Start from'),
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
        switch (node) {
          SmartRule() => SmartRuleRow(
            key: ValueKey('rule-${_nodeKeys[index]}'),
            keyPrefix: 'rule-${_nodeKeys[index]}',
            rule: node,
            fields: fields,
            searchFor: _searchFor,
            onChanged: (next) =>
                _setRoot([...children]..[index] = next, _nodeKeys),
            onRemove: () => _setRoot(
              [...children]..removeAt(index),
              [..._nodeKeys]..removeAt(index),
            ),
          ),
          RuleGroup() => SmartGroupBox(
            key: ValueKey('group-${_nodeKeys[index]}'),
            keyPrefix: 'group-${_nodeKeys[index]}',
            group: node,
            fields: fields,
            searchFor: _searchFor,
            onChanged: (next) =>
                _setRoot([...children]..[index] = next, _nodeKeys),
            onRemove: () => _setRoot(
              [...children]..removeAt(index),
              [..._nodeKeys]..removeAt(index),
            ),
          ),
        },
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            style: ModalFormActions.buttonStyle(context),
            onPressed: () => _setRoot(
              [...children, SmartRule.initial(SmartField.genre)],
              [..._nodeKeys, _nextKey++],
            ),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Rule'),
          ),
          TextButton.icon(
            style: ModalFormActions.buttonStyle(context),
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
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Group'),
          ),
        ],
      ),
    ];
  }

  List<Widget> _shapeSection() {
    final sort = _rules.sort;
    final limit = _rules.maxMinutes != null
        ? _Limit.minutes
        : _rules.maxSongs != null
        ? _Limit.songs
        : _Limit.none;
    return [
      _label('Order'),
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
                    ref.read(serverCapabilitiesProvider).ratings)
                  field,
            ],
            label: smartSortLabel,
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
                  descending ? 'Highest first' : 'Lowest first',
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
      _label('Limit'),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ChoiceChips<_Limit>(
            values: _Limit.values,
            selected: limit,
            label: (limit) => Text(switch (limit) {
              _Limit.none => 'No limit',
              _Limit.songs => 'Songs',
              _Limit.minutes => 'Minutes',
            }),
            onSelected: (next) => _setRules(
              _rules.copyWith(
                maxSongs: () => next == _Limit.songs ? 100 : null,
                maxMinutes: () => next == _Limit.minutes ? 120 : null,
              ),
            ),
          ),
          if (limit != _Limit.none)
            SmartTextField(
              key: ValueKey('limit-${limit.name}'),
              width: 70,
              numeric: true,
              whole: true,
              initial:
                  '${(limit == _Limit.songs ? _rules.maxSongs : _rules.maxMinutes) ?? ''}',
              onChanged: (text) {
                final value = int.tryParse(text);
                _setRules(
                  limit == _Limit.songs
                      ? _rules.copyWith(maxSongs: () => value)
                      : _rules.copyWith(maxMinutes: () => value),
                );
              },
            ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Checkbox(
            value: _rules.maxPerArtist != null,
            onChanged: (on) => _setRules(
              _rules.copyWith(maxPerArtist: () => on ?? false ? 3 : null),
            ),
          ),
          const Text('At most'),
          if (_rules.maxPerArtist != null)
            SmartTextField(
              width: 70,
              numeric: true,
              whole: true,
              initial: '${_rules.maxPerArtist ?? ''}',
              onChanged: (text) => _setRules(
                _rules.copyWith(maxPerArtist: () => int.tryParse(text)),
              ),
            ),
          const Text('songs per artist'),
        ],
      ),
    ];
  }

  Widget _previewSection() {
    final colors = AppColors.from(context);
    final secondary = TextStyle(fontSize: 13, color: colors.secondaryText);
    if (!_hasRules) {
      return Text('Add a rule to see which songs match.', style: secondary);
    }
    if (!_rules.isValid) {
      return Text(
        'Finish the highlighted rules to see a preview.',
        style: secondary,
      );
    }
    final preview = _preview;
    final progress = _progress;
    final children = <Widget>[];
    if (_previewRunning) {
      children.add(
        Row(
          children: [
            const SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text(
              progress == null
                  ? 'Checking your library…'
                  : 'Checked ${progress.scanned} songs…',
              style: secondary,
            ),
          ],
        ),
      );
    } else if (_previewError != null) {
      children.add(
        Text("Couldn't check the library. Try again later.", style: secondary),
      );
    }
    if (preview != null) {
      final count = preview.truncated
          ? 'At least ${preview.matched} songs match'
          : '${preview.matched} songs match';
      final kept = preview.songs.length == preview.matched
          ? ''
          : ', ${preview.songs.length} kept';
      children.addAll([
        const SizedBox(height: 4),
        Text(
          '$count$kept',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        if (preview.truncated)
          Text(
            'These rules cover a large part of the library, so only part '
            'of it was checked. Add a genre, artist or date rule to narrow it.',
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
      children: [_label('Preview'), ...children],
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
            child: const Text('Cancel'),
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
                : Text(_creating ? 'Create' : 'Save'),
          ),
        ],
      ),
    ],
  );
}

enum _Limit { none, songs, minutes }

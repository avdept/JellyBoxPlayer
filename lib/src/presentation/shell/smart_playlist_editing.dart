import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_presets.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlists_notifier.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_rule_search.dart';
import 'package:jplayer/src/presentation/shell/smart_rule_editing.dart';

enum SmartLimit { none, songs, minutes }

const smartCodecs = [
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

bool smartSortStartsDescending(SmartSortField field) =>
    field != SmartSortField.title &&
    field != SmartSortField.artist &&
    field != SmartSortField.album;

String smartPreviewCount(SmartResult preview) {
  final kept = preview.songs.length;
  return switch ((preview.truncated, kept == preview.matched)) {
    (true, true) => S.current.smartAtLeastMatch(preview.matched),
    (false, true) => S.current.smartMatch(preview.matched),
    (true, false) => S.current.smartAtLeastMatchKept(preview.matched, kept),
    (false, false) => S.current.smartMatchKept(preview.matched, kept),
  };
}

String get smartPreviewTruncatedNote => S.current.smartPreviewTruncatedNote;

mixin SmartPlaylistEditing<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  static const _previewDelay = Duration(milliseconds: 700);

  SmartPlaylist? get existing;

  Future<bool> confirmLiveRefresh(SmartPlaylist playlist);

  void onSaved(SmartPlaylist saved);

  late final TextEditingController nameController = TextEditingController(
    text: existing?.name ?? '',
  );
  late SmartRules rules =
      existing?.rules ??
      SmartRules(
        root: RuleGroup(children: [SmartRule.initial(SmartField.genre)]),
        maxSongs: 100,
      );
  late SmartRefresh refresh = existing?.refresh ?? SmartRefresh.daily;
  late SmartLimit limit = rules.maxMinutes != null
      ? SmartLimit.minutes
      : rules.maxSongs != null
      ? SmartLimit.songs
      : SmartLimit.none;
  late bool perArtist = rules.maxPerArtist != null;
  bool limitJustPicked = false;

  SmartResult? preview;
  int? scanned;
  Object? previewError;
  bool previewRunning = false;
  String? error;
  bool busy = false;

  bool _previewAgain = false;
  Timer? _previewTimer;
  List<int> _nodeKeys = [];
  int _nextKey = 0;

  bool get creating => existing == null;

  bool get hasRules => rules.root.allRules.isNotEmpty;

  bool get limitMissing => switch (limit) {
    SmartLimit.none => false,
    SmartLimit.songs => _unset(rules.maxSongs),
    SmartLimit.minutes => _unset(rules.maxMinutes),
  };

  bool get perArtistMissing => perArtist && _unset(rules.maxPerArtist);

  bool _unset(int? value) => value == null || value < 1;

  bool get canSave =>
      !busy &&
      nameController.text.trim().isNotEmpty &&
      hasRules &&
      rules.isValid &&
      !limitMissing &&
      !perArtistMissing;

  bool get ratings => ref.read(serverCapabilitiesProvider).ratings;

  List<SmartField> get fields {
    final capabilities = ref.read(serverCapabilitiesProvider);
    return [
      for (final field in SmartField.values)
        if (switch (field) {
          SmartField.rating => capabilities.ratings,
          SmartField.albumRating =>
            capabilities.ratings && capabilities.albumRatingSort,
          SmartField.artistRating =>
            capabilities.ratings && capabilities.artistRatingSort,
          _ => true,
        })
          field,
    ];
  }

  List<SmartSortField> get sortFields => [
    for (final field in SmartSortField.values)
      if (field != SmartSortField.rating ||
          field == rules.sort.field ||
          ratings)
        field,
  ];

  List<SmartPreset> get presets => [
    for (final preset in smartPresets)
      if (!preset.needsRatings || ratings) preset,
  ];

  int? get limitValue => switch (limit) {
    SmartLimit.none => null,
    SmartLimit.songs => rules.maxSongs,
    SmartLimit.minutes => rules.maxMinutes,
  };

  List<int> get nodeKeys {
    final count = rules.root.children.length;
    if (_nodeKeys.length != count) {
      _nodeKeys = [for (var i = 0; i < count; i++) _nextKey++];
    }
    return _nodeKeys;
  }

  @override
  void initState() {
    super.initState();
    _schedulePreview(immediately: true);
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    nameController.dispose();
    super.dispose();
  }

  void setRules(SmartRules next) {
    setState(() => rules = next);
    _schedulePreview();
  }

  void setMatch(RuleMatch match) =>
      setRules(rules.copyWith(root: rules.root.copyWith(match: match)));

  void _setRoot(List<RuleNode> children, List<int> keys) {
    _nodeKeys = keys;
    setRules(rules.copyWith(root: rules.root.copyWith(children: children)));
  }

  void addRule() => _setRoot(
    [...rules.root.children, SmartRule.initial(SmartField.genre)],
    [...nodeKeys, _nextKey++],
  );

  void addGroup() => _setRoot(
    [
      ...rules.root.children,
      RuleGroup(
        match: rules.root.match == RuleMatch.all
            ? RuleMatch.any
            : RuleMatch.all,
        children: [SmartRule.initial(SmartField.genre)],
      ),
    ],
    [...nodeKeys, _nextKey++],
  );

  void changeNode(int index, RuleNode next) =>
      _setRoot([...rules.root.children]..[index] = next, nodeKeys);

  void removeNode(int index) => _setRoot(
    [...rules.root.children]..removeAt(index),
    [...nodeKeys]..removeAt(index),
  );

  void applyPreset(SmartPreset preset) {
    final name = nameController.text.trim();
    if (name.isEmpty || smartPresets.any((p) => p.name == name)) {
      nameController.text = preset.name;
    }
    _nodeKeys = [for (final _ in preset.rules.root.children) _nextKey++];
    setRules(preset.rules);
  }

  void setSortField(SmartSortField field) => setRules(
    rules.copyWith(
      sort: SmartSort(field, descending: smartSortStartsDescending(field)),
    ),
  );

  void setSortDescending({required bool descending}) => setRules(
    rules.copyWith(
      sort: SmartSort(
        rules.sort.field,
        descending: descending,
        window: rules.sort.window,
      ),
    ),
  );

  void pickLimit(SmartLimit option) {
    limit = option;
    limitJustPicked = true;
    setRules(
      rules.copyWith(
        maxSongs: () => option == SmartLimit.songs ? 100 : null,
        maxMinutes: () => option == SmartLimit.minutes ? 120 : null,
      ),
    );
  }

  void setLimitValue(String text) {
    final value = int.tryParse(text);
    setRules(
      limit == SmartLimit.songs
          ? rules.copyWith(maxSongs: () => value)
          : rules.copyWith(maxMinutes: () => value),
    );
  }

  void setPerArtist({required bool on}) {
    perArtist = on;
    setRules(rules.copyWith(maxPerArtist: () => on ? 3 : null));
  }

  void setPerArtistValue(String text) =>
      setRules(rules.copyWith(maxPerArtist: () => int.tryParse(text)));

  void setRefresh(SmartRefresh next) => setState(() => refresh = next);

  RefSearch searchFor(SmartField field) => switch (field) {
    SmartField.codec => (query) async => [
      for (final codec in smartCodecs)
        if (query.isEmpty || codec.contains(query.toLowerCase()))
          RuleRef(id: codec, name: codec.toUpperCase()),
    ],
    _ =>
      (query) => ref
          .read(smartRuleSearchProvider)
          .search(field, query, excludePlaylistId: existing?.id),
  };

  void _schedulePreview({bool immediately = false}) {
    _previewTimer?.cancel();
    _previewTimer = Timer(
      immediately ? Duration.zero : _previewDelay,
      () => unawaited(_runPreview()),
    );
  }

  Future<void> _runPreview() async {
    if (!mounted) return;
    if (previewRunning) {
      _previewAgain = true;
      return;
    }
    final checked = rules;
    if (!hasRules || !checked.isValid) {
      setState(() {
        preview = null;
        previewError = null;
      });
      return;
    }
    setState(() {
      previewRunning = true;
      scanned = null;
    });
    try {
      final result = await ref
          .read(smartPlaylistRefresherProvider)
          .preview(
            checked,
            playlistId: existing?.id,
            onProgress: (count) {
              if (mounted) setState(() => scanned = count);
            },
          );
      if (!mounted) return;
      setState(() {
        if (identical(checked, rules)) preview = result;
        previewError = null;
      });
    } on Object catch (failure) {
      if (mounted) setState(() => previewError = failure);
    } finally {
      if (mounted) setState(() => previewRunning = false);
      if (_previewAgain && mounted) {
        _previewAgain = false;
        unawaited(_runPreview());
      }
    }
  }

  Future<void> save() async {
    if (!canSave) return;
    final current = existing;
    if (current != null &&
        refresh == SmartRefresh.live &&
        current.refresh != SmartRefresh.live &&
        !await confirmLiveRefresh(current)) {
      return;
    }
    if (!mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    final notifier = ref.read(smartPlaylistsProvider.notifier);
    final name = nameController.text.trim();
    try {
      final saved = current == null
          ? await notifier.create(name: name, rules: rules, refresh: refresh)
          : await notifier.edit(
              current.id,
              name: name,
              rules: rules,
              refresh: refresh,
            );
      if (current == null) {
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
      if (mounted) onSaved(saved);
    } on SmartPlaylistCycle {
      _fail(S.current.smartPlaylistCycle);
    } on InvalidSmartRules {
      _fail(S.current.smartRulesIncomplete);
    } on Object catch (failure) {
      _fail(S.current.couldNotSaveError('$failure'));
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      busy = false;
      error = message;
    });
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/presentation/shell/smart_rule_editing.dart';

mixin SmartRefPicking<T extends StatefulWidget> on State<T> {
  RefSearch get refSearch;

  List<RuleRef> get initialRefs;

  late final List<RuleRef> pickedRefs = [...initialRefs];
  List<RuleRef> _results = const [];
  bool refsLoading = true;
  bool refsFailed = false;
  int _generation = 0;
  Timer? _debounce;

  List<RuleRef> get shownRefs => [
    ...pickedRefs,
    for (final ref in _results)
      if (!pickedRefs.contains(ref)) ref,
  ];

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

  void onRefQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_load(query.trim())),
    );
  }

  Future<void> _load(String query) async {
    final generation = ++_generation;
    setState(() {
      refsLoading = true;
      refsFailed = false;
    });
    try {
      final results = await refSearch(query);
      if (!mounted || generation != _generation) return;
      setState(() {
        _results = results;
        refsLoading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        refsLoading = false;
        refsFailed = true;
      });
    }
  }

  void toggleRef(RuleRef ref) => setState(() {
    if (!pickedRefs.remove(ref)) pickedRefs.add(ref);
  });
}

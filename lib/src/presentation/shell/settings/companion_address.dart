import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/domain/providers/companion_provider.dart';

class CompanionAddressChecker extends ChangeNotifier {
  CompanionAddressChecker({
    this.check = checkCompanion,
    this.delay = const Duration(milliseconds: 400),
  });

  final Future<CompanionCheck> Function(String address) check;
  final Duration delay;

  Timer? _timer;
  int _run = 0;
  bool _checking = false;
  CompanionCheck? _result;

  bool get checking => _checking;

  CompanionCheck? get result => _checking ? null : _result;

  String? get reachableUrl => switch (result) {
    CompanionReachable(:final url) => url,
    _ => null,
  };

  void schedule(String text) {
    _timer?.cancel();
    final run = ++_run;
    if (text.trim().isEmpty) {
      _checking = false;
      _result = null;
      notifyListeners();
      return;
    }
    _checking = true;
    notifyListeners();
    _timer = Timer(delay, () async {
      final found = await check(text);
      if (run != _run) return;
      _checking = false;
      _result = found;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _run++;
    super.dispose();
  }
}

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/companion/companion_discovery.dart';
import 'package:jplayer/src/domain/providers/companion_provider.dart';
import 'package:jplayer/src/presentation/shell/settings/companion_address.dart';

CompanionCheck _reachable(String url) => CompanionReachable(
  url,
  FoundCompanion(id: url, address: url),
);

void main() {
  test('checks the address once typing stops', () {
    fakeAsync((async) {
      final asked = <String>[];
      final checker =
          CompanionAddressChecker(
              check: (address) async {
                asked.add(address);
                return _reachable(address);
              },
            )
            ..schedule('http://a')
            ..schedule('http://ab');
      expect(checker.checking, isTrue);
      expect(checker.reachableUrl, isNull);
      async.elapse(const Duration(milliseconds: 500));
      expect(asked, ['http://ab']);
      expect(checker.checking, isFalse);
      expect(checker.reachableUrl, 'http://ab');
    });
  });

  test('ignores an answer for an address that was changed since', () {
    fakeAsync((async) {
      final answers = <String, Completer<CompanionCheck>>{};
      final checker = CompanionAddressChecker(
        check: (address) => (answers[address] = Completer()).future,
      )..schedule('http://old');
      async.elapse(const Duration(milliseconds: 500));
      checker.schedule('http://new');
      async.elapse(const Duration(milliseconds: 500));
      answers['http://old']!.complete(_reachable('http://old'));
      async.flushMicrotasks();
      expect(checker.checking, isTrue);
      expect(checker.reachableUrl, isNull);
      answers['http://new']!.complete(
        const CompanionUnreachable('http://new', 'Nothing answers.'),
      );
      async.flushMicrotasks();
      expect(checker.checking, isFalse);
      expect(checker.result, isA<CompanionUnreachable>());
    });
  });

  test('an emptied field clears the result without asking', () {
    fakeAsync((async) {
      var asked = 0;
      final checker = CompanionAddressChecker(
        check: (address) async {
          asked++;
          return _reachable(address);
        },
      )..schedule('http://a');
      async.elapse(const Duration(milliseconds: 500));
      checker.schedule('  ');
      async.elapse(const Duration(milliseconds: 500));
      expect(asked, 1);
      expect(checker.checking, isFalse);
      expect(checker.result, isNull);
    });
  });
}

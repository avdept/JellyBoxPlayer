import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';

MediaItem _item(String id) => MediaItem(
  id: id,
  title: id,
  artUri: Uri.parse('http://server/Items/$id/Images/Primary'),
);

void main() {
  late ProviderContainer container;
  late StateController<MediaItem?> shown;
  final settled = <String?>[];

  const delay = Duration(milliseconds: 40);

  setUpAll(() => SettledMediaItem.settleDelay = delay);
  tearDownAll(
    () => SettledMediaItem.settleDelay = const Duration(milliseconds: 300),
  );

  setUp(() {
    final source = StateProvider<MediaItem?>((ref) => _item('a'));
    container = ProviderContainer(
      overrides: [
        barMediaItemProvider.overrideWith((ref) => ref.watch(source)),
      ],
    );
    shown = container.read(source.notifier);
    settled.clear();
    container.listen(
      settledMediaItemProvider,
      (_, item) => settled.add(item?.id),
      fireImmediately: true,
    );
  });

  tearDown(() => container.dispose());

  Future<void> wait([Duration extra = Duration.zero]) =>
      Future<void>.delayed(delay + const Duration(milliseconds: 30) + extra);

  test('- the first song is there at once', () {
    expect(settled, ['a']);
  });

  test('- a new song arrives once it stays put', () async {
    shown.state = _item('b');
    await Future<void>.delayed(Duration.zero);
    expect(settled, ['a']);

    await wait();
    expect(settled, ['a', 'b']);
  });

  test('- songs flicked past in quick succession are never settled', () async {
    for (final id in ['b', 'c', 'd', 'e']) {
      shown.state = _item(id);
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await wait();

    expect(settled, ['a', 'e']);
  });

  test('- nothing settles while a skip burst is running', () async {
    container.read(skippingProvider.notifier).state = true;
    shown.state = _item('b');
    shown.state = _item('c');
    await wait(const Duration(milliseconds: 60));
    expect(settled, ['a']);

    container.read(skippingProvider.notifier).state = false;
    await wait();
    expect(settled, ['a', 'c']);
  });
}

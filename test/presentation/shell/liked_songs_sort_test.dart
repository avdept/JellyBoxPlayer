import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/presentation/shell/song_set.dart';

void main() {
  const withLikedDate = MediaServerCapabilities(likedTimestamp: true);
  const withoutLikedDate = MediaServerCapabilities();

  test('uses the server default until a sort is chosen', () {
    expect(
      likedSongsFilter(null, withLikedDate),
      defaultLikedSongsFilter(withLikedDate),
    );
  });

  test('keeps the chosen sort', () {
    const chosen = Filter(orderBy: EntityFilter.sortName);

    expect(likedSongsFilter(chosen, withLikedDate), chosen);
  });

  test('drops date liked on a server that does not record it', () {
    const chosen = Filter(orderBy: EntityFilter.dateLiked, desc: true);

    expect(
      likedSongsFilter(chosen, withoutLikedDate),
      defaultLikedSongsFilter(withoutLikedDate),
    );
    expect(
      likedSongsSortOptions(withoutLikedDate).keys,
      isNot(contains(EntityFilter.dateLiked)),
    );
    expect(
      likedSongsSortOptions(withLikedDate).keys,
      contains(EntityFilter.dateLiked),
    );
  });

  test('choosing the same field again reverses the direction', () {
    const current = Filter(orderBy: EntityFilter.sortName);

    expect(
      nextLikedSongsFilter(EntityFilter.sortName, current),
      const Filter(orderBy: EntityFilter.sortName, desc: true),
    );
  });

  test('date sorts start newest first, other sorts ascending', () {
    const current = Filter(orderBy: EntityFilter.sortName);

    expect(nextLikedSongsFilter(EntityFilter.dateLiked, current).desc, isTrue);
    expect(
      nextLikedSongsFilter(EntityFilter.dateCreated, current).desc,
      isTrue,
    );
    expect(
      nextLikedSongsFilter(EntityFilter.albumArtist, current).desc,
      isFalse,
    );
  });
}

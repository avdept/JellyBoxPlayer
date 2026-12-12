import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/services/fallback_image.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:mocktail/mocktail.dart';

class MockMediaServerClient extends Mock implements MediaServerClient {}

void main() {
  late MockMediaServerClient mockClient;
  late ImageService imageService;

  final song = LibraryItem(
    id: 'song-1',
    name: 'Roads',
    kind: ItemKind.song,
    albumId: 'album-1',
    images: const ImageRefs(albumPrimary: 'tag-1'),
  );

  setUpAll(() {
    registerFallbackValue(song);
    registerFallbackValue(ImageKind.primary);
    registerFallbackValue(Uri.parse('http://server.local/'));
  });

  setUp(() {
    mockClient = MockMediaServerClient();
    imageService = ImageService(client: () => mockClient);
  });

  void stubImageUri(Uri? uri) => when(
    () => mockClient.imageUri(
      any(),
      kind: any(named: 'kind'),
      size: any(named: 'size'),
    ),
  ).thenReturn(uri);

  group('songArtUri', () {
    const coverless = LibraryItem(
      id: 'song-9',
      name: 'Untagged',
      kind: ItemKind.song,
      albumId: 'album-9',
    );

    const ownAlbum = LibraryItem(
      id: 'album-9',
      name: 'Untagged album',
      kind: ItemKind.album,
      images: ImageRefs(primary: 'album-tag'),
    );

    const playlist = LibraryItem(
      id: 'playlist-1',
      name: 'Road trip',
      kind: ItemKind.playlist,
      images: ImageRefs(primary: 'playlist-tag'),
    );

    test('- falls back to the cover of the album the song belongs to', () {
      final cover = Uri.parse('http://server.local/Items/album-9/Primary');
      stubImageUri(cover);

      expect(imageService.songArtUri(coverless, album: ownAlbum), cover);
    });

    test('- never borrows the cover of an unrelated playback context', () {
      stubImageUri(Uri.parse('http://server.local/Items/playlist-1/Primary'));

      expect(imageService.songArtUri(coverless, album: playlist), isNull);
    });

    test('- leaves a coverless song bare when there is no album', () {
      stubImageUri(Uri.parse('http://server.local/Items/song-9/Primary'));

      expect(imageService.songArtUri(coverless), isNull);
    });
  });

  group('itemUri', () {
    test('- hands the item to the backend to resolve', () {
      final resolved = Uri.parse('http://server.local/Items/album-1/Primary');
      stubImageUri(resolved);

      expect(imageService.itemUri(song), resolved);
      verify(
        () => mockClient.imageUri(song, kind: ImageKind.primary, size: null),
      ).called(1);
    });

    test('- passes the requested kind and size through', () {
      final artist = song.copyWith(
        images: const ImageRefs(backdrops: ['backdrop-1']),
      );
      stubImageUri(Uri.parse('http://server.local/backdrop'));

      imageService.itemUri(artist, kind: ImageKind.backdrop, size: 800);

      verify(
        () => mockClient.imageUri(artist, kind: ImageKind.backdrop, size: 800),
      ).called(1);
    });

    test('- returns null when the backend has no image for the item', () {
      stubImageUri(null);

      expect(imageService.itemUri(song), isNull);
    });

    test('- gives the liked songs playlist its bundled cover', () {
      stubImageUri(Uri.parse('http://server.local/never'));
      final liked = LibraryItem(
        id: EphemeralPlaylistId.likedSongs('user-1'),
        name: 'Liked songs',
        kind: ItemKind.playlist,
      );

      expect(
        imageService.itemUri(liked),
        Uri.parse('asset:///${Images.likedSongs}'),
      );
      expect(
        imageService.itemImage(liked),
        const AssetImage(Images.likedSongs),
      );
      verifyNever(
        () => mockClient.imageUri(
          any(),
          kind: any(named: 'kind'),
          size: any(named: 'size'),
        ),
      );
    });

    test('- does not ask the backend for an item carrying no image refs', () {
      stubImageUri(Uri.parse('http://server.local/never'));

      expect(
        imageService.itemUri(song.copyWith(images: const ImageRefs())),
        isNull,
      );
      verifyNever(
        () => mockClient.imageUri(
          any(),
          kind: any(named: 'kind'),
          size: any(named: 'size'),
        ),
      );
    });

    test(
      '- does not ask the backend for a backdrop the item does not have',
      () {
        stubImageUri(Uri.parse('http://server.local/never'));

        expect(imageService.itemUri(song, kind: ImageKind.backdrop), isNull);
        verifyNever(
          () => mockClient.imageUri(
            any(),
            kind: any(named: 'kind'),
            size: any(named: 'size'),
          ),
        );
      },
    );
  });

  group('itemImage', () {
    test('- wraps a resolved url in a network image provider', () {
      stubImageUri(Uri.parse('http://server.local/Items/album-1/Primary'));

      expect(imageService.itemImage(song), isNot(isA<AssetImage>()));
    });

    test('- falls back to the placeholder asset when there is no image', () {
      stubImageUri(null);

      expect(
        imageService.itemImage(song),
        isA<AssetImage>().having((it) => it.assetName, 'asset', Images.album),
      );
    });

    test('- takes the fallback asset the caller asks for', () {
      stubImageUri(null);

      expect(
        imageService.itemImage(song, fallback: Images.librarySample),
        isA<AssetImage>().having(
          (it) => it.assetName,
          'asset',
          Images.librarySample,
        ),
      );
    });

    test('- returns null instead of a placeholder when asked for it', () {
      stubImageUri(null);

      expect(imageService.itemImageOrNull(song), isNull);
    });

    test(
      '- asks for the smaller size first and falls back to the full one',
      () {
        when(
          () => mockClient.imageUri(any(), kind: any(named: 'kind')),
        ).thenReturn(Uri.parse('http://server.local/art?fillWidth=420'));
        when(
          () => mockClient.imageUri(any(), kind: any(named: 'kind'), size: 128),
        ).thenReturn(Uri.parse('http://server.local/art?fillWidth=128'));

        final image = imageService.itemImage(song, size: 128);

        expect(
          image,
          isA<FallbackImage>()
              .having(
                (it) => (it.primary as CachedNetworkImageProvider).url,
                'primary',
                'http://server.local/art?fillWidth=128',
              )
              .having(
                (it) => (it.fallback as CachedNetworkImageProvider).url,
                'fallback',
                'http://server.local/art?fillWidth=420',
              ),
        );
      },
    );

    test('- loads a single image when no size is asked for', () {
      stubImageUri(Uri.parse('http://server.local/art?fillWidth=420'));

      expect(
        imageService.itemImage(song),
        isA<CachedNetworkImageProvider>(),
      );
    });
  });

  group('artworkImage', () {
    test('- asks the backend to resize a url when a size is given', () {
      final artUri = Uri.parse('http://server.local/art?fillWidth=420');
      final resized = Uri.parse('http://server.local/art?fillWidth=1024');
      when(() => mockClient.resizedImageUri(any(), any())).thenReturn(resized);

      imageService.artworkImage(artUri, size: 1024);

      verify(() => mockClient.resizedImageUri(artUri, 1024)).called(1);
    });

    test('- falls back to the original url when the resized one fails', () {
      final artUri = Uri.parse('http://server.local/art?fillWidth=420');
      final resized = Uri.parse('http://server.local/art?fillWidth=256');
      when(() => mockClient.resizedImageUri(any(), any())).thenReturn(resized);

      final image = imageService.artworkImage(artUri, size: 256);

      expect(
        image,
        isA<FallbackImage>().having(
          (it) => (it.fallback as CachedNetworkImageProvider).url,
          'fallback',
          artUri.toString(),
        ),
      );
    });

    test('- leaves the url alone when no size is given', () {
      imageService.artworkImage(
        Uri.parse('http://server.local/art?fillWidth=420'),
      );

      verifyNever(() => mockClient.resizedImageUri(any(), any()));
    });

    test('- reads a downloaded cover straight off disk', () {
      final image = imageService.artworkImage(
        Uri.file('/music/album-1/cover.jpg'),
        size: 1024,
      );

      expect(image, isA<FileImage>());
      verifyNever(() => mockClient.resizedImageUri(any(), any()));
    });

    test('- falls back to the placeholder asset without a url', () {
      expect(
        imageService.artworkImage(null),
        isA<AssetImage>().having((it) => it.assetName, 'asset', Images.album),
      );
    });
  });

  group('sizeFor', () {
    test('- small covers ask for the smallest size that stays sharp', () {
      expect(ImageService.sizeFor(45, 2.625), 128);
      expect(ImageService.sizeFor(69, 3.5), 256);
      expect(ImageService.sizeFor(92, 2), 256);
    });

    test('- large covers keep the server default', () {
      expect(ImageService.sizeFor(380, 3.5), isNull);
      expect(ImageService.sizeFor(300, 1), isNull);
    });
  });
}

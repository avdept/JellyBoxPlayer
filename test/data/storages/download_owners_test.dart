import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:path/path.dart' hide equals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  var counter = 0;

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('download_owners_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
  });

  Future<void> deleteDb() async {
    await databaseFactory.deleteDatabase(
      join(await getDatabasesPath(), 'downloads.db'),
    );
  }

  setUp(() async {
    await deleteDb();
    tempDir = await Directory.systemTemp.createTemp('download_owners_test');
    DownloadPaths.root = tempDir.path;
  });

  tearDown(() async {
    DownloadPaths.root = null;
    await deleteDb();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  DownloadDatabase dbFor(String userId) =>
      DownloadDatabase(serverId: 'srv', userId: userId);

  LibraryItem song({String albumId = 'album-x'}) => LibraryItem(
    id: 'song-${counter++}',
    name: 'song',
    kind: ItemKind.song,
    albumId: albumId,
  );

  const album = LibraryItem(id: 'album-x', name: 'X', kind: ItemKind.album);
  const playlist = LibraryItem(
    id: 'playlist-p',
    name: 'P',
    kind: ItemKind.playlist,
  );

  File fileFor(LibraryItem item) =>
      File(join(tempDir.path, item.albumId ?? 'none', '${item.id}.flac'))
        ..createSync(recursive: true)
        ..writeAsBytesSync(List.filled(100, 1));

  Future<void> downloadAlbum(
    DownloadDatabase db,
    List<LibraryItem> songs,
  ) async {
    final files = <File>[];
    for (final item in songs) {
      final existing = await db.getDownloadedSongPath(item.id);
      final file = existing == null ? fileFor(item) : File(existing);
      if (existing == null) {
        await db.insertDownloadedSong(item, file: file, pending: true);
      }
      files.add(file);
    }
    await db.insertDownloadedAlbum(album, files: files);
  }

  Future<File> downloadSong(DownloadDatabase db, LibraryItem item) async {
    final file = fileFor(item);
    await db.insertDownloadedSong(item, file: file);
    return file;
  }

  test('each person sees only what they downloaded', () async {
    final anna = dbFor('anna');
    final ben = dbFor('ben');
    final albumSong = song();
    final single = song(albumId: 'album-y');

    await downloadAlbum(anna, [albumSong]);
    await downloadSong(ben, single);

    expect((await anna.getDownloadedAlbums()).map((a) => a.item.id), [
      album.id,
    ]);
    expect(await anna.getStandaloneSongs(), isEmpty);
    expect(await anna.isSongDownloaded(albumSong.id), isTrue);
    expect(await anna.isSongDownloaded(single.id), isFalse);
    expect(await anna.albumIds(), {album.id});

    expect(await ben.getDownloadedAlbums(), isEmpty);
    expect(await ben.isAlbumDownloaded(album.id), isFalse);
    expect((await ben.getStandaloneSongs()).map((s) => s.item.id), [
      single.id,
    ]);
    expect(await ben.isSongDownloaded(albumSong.id), isFalse);
    expect(await ben.getDownloadedSongs(album.id), isEmpty);
  });

  test('an album both people downloaded keeps its files until the '
      'last one deletes it', () async {
    final anna = dbFor('anna');
    final ben = dbFor('ben');
    final albumSong = song();

    await downloadAlbum(anna, [albumSong]);
    await downloadAlbum(ben, [albumSong]);
    final path = (await anna.getDownloadedSongPath(albumSong.id))!;

    expect(await anna.deleteDownloadedAlbum(album.id), isFalse);
    expect(File(path).existsSync(), isTrue);
    expect(await anna.isAlbumDownloaded(album.id), isFalse);
    expect(await ben.isAlbumDownloaded(album.id), isTrue);
    expect(await ben.isSongDownloaded(albumSong.id), isTrue);

    expect(await ben.deleteDownloadedAlbum(album.id), isTrue);
    expect(File(path).existsSync(), isFalse);
    expect(await ben.getDownloadedSongPath(albumSong.id), isNull);
  });

  test("removing a song keeps it when someone else's album holds it", () async {
    final anna = dbFor('anna');
    final ben = dbFor('ben');
    final shared = song();

    await downloadAlbum(ben, [shared]);
    final file = await downloadSong(anna, shared);
    await anna.deleteDownloadedSong(shared.id);

    expect(await anna.getStandaloneSongs(), isEmpty);
    expect(await ben.isSongDownloaded(shared.id), isTrue);
    expect(await anna.getDownloadedSongPath(shared.id), isNotNull);
    expect(file.existsSync(), isTrue);
  });

  test("deleting a playlist keeps songs in another person's album", () async {
    final anna = dbFor('anna');
    final ben = dbFor('ben');
    final shared = song();
    final own = song(albumId: 'album-z');

    await downloadAlbum(ben, [shared]);
    final ownFile = fileFor(own);
    await anna.insertDownloadedSong(own, file: ownFile, pending: true);
    await anna.insertDownloadedPlaylist(
      playlist,
      songs: [shared, own],
      files: [File((await anna.getDownloadedSongPath(shared.id))!), ownFile],
    );

    expect(await anna.deleteDownloadedPlaylist(playlist.id), isTrue);

    expect(await ben.isSongDownloaded(shared.id), isTrue);
    expect(await anna.getDownloadedSongPath(shared.id), isNotNull);
    expect(ownFile.existsSync(), isFalse);
  });

  test('removing a person deletes only files nobody else uses', () async {
    final anna = dbFor('anna');
    final ben = dbFor('ben');
    final albumSong = song();
    final shared = song(albumId: 'album-s');
    final own = song(albumId: 'album-o');

    await downloadAlbum(anna, [albumSong]);
    await downloadSong(anna, shared);
    await downloadSong(ben, shared);
    final ownFile = await downloadSong(anna, own);

    expect(await anna.removableDownloads(wholeServer: false), (
      songs: 2,
      bytes: 200,
    ));
    expect(await anna.removableDownloads(wholeServer: true), (
      songs: 3,
      bytes: 300,
    ));

    final directories = await anna.deleteForUser();

    expect(directories, [album.id]);
    expect(ownFile.existsSync(), isFalse);
    expect(await anna.getDownloadedSongPath(albumSong.id), isNull);
    expect((await ben.getStandaloneSongs()).map((s) => s.item.id), [
      shared.id,
    ]);
    expect(await anna.getStandaloneSongs(), isEmpty);
  });

  test('removing the server deletes every file and row', () async {
    final anna = dbFor('anna');
    final ben = dbFor('ben');
    final albumSong = song();
    final single = song(albumId: 'album-y');

    await downloadAlbum(anna, [albumSong]);
    final file = await downloadSong(ben, single);

    final directories = await anna.deleteServerDownloads();

    expect(directories, containsAll([album.id, 'album-y']));
    expect(file.existsSync(), isFalse);
    expect(await ben.getStandaloneSongs(), isEmpty);
    expect(await anna.getDownloadedSongPath(albumSong.id), isNull);
  });

  group('downloads saved before profiles', () {
    Future<void> seedVersion20() async {
      final db = await databaseFactory.openDatabase(
        join(await getDatabasesPath(), 'downloads.db'),
        options: OpenDatabaseOptions(
          version: 20,
          onCreate: (db, version) async {
            await db.execute('''
CREATE TABLE Downloads (
    Id TEXT PRIMARY KEY,
    AlbumId TEXT,
    FilePath TEXT NOT NULL,
    SizeInBytes INTEGER NOT NULL,
    DownloadDate INTEGER NOT NULL,
    Data TEXT NOT NULL,
    ServerId TEXT NOT NULL DEFAULT '',
    Pending INTEGER NOT NULL DEFAULT 0,
    Lyrics TEXT
)''');
            await db.execute('''
CREATE TABLE Albums (
    Id TEXT PRIMARY KEY,
    SizeInBytes INTEGER NOT NULL,
    DownloadDate INTEGER NOT NULL,
    Data TEXT NOT NULL,
    ServerId TEXT NOT NULL DEFAULT ''
)''');
            await db.execute('''
CREATE TABLE Playlists (
    Id TEXT NOT NULL,
    ServerId TEXT NOT NULL DEFAULT '',
    SizeInBytes INTEGER NOT NULL,
    DownloadDate INTEGER NOT NULL,
    Data TEXT NOT NULL,
    PRIMARY KEY (Id, ServerId)
)''');
            await db.execute('''
CREATE TABLE PlaylistSongs (
    PlaylistId TEXT NOT NULL,
    SongId TEXT NOT NULL,
    ServerId TEXT NOT NULL DEFAULT '',
    Position INTEGER NOT NULL,
    PRIMARY KEY (PlaylistId, SongId, ServerId)
)''');
          },
        ),
      );
      Map<String, Object?> row(LibraryItem item) => {
        'Id': item.id,
        'AlbumId': item.albumId,
        'FilePath': relative(fileFor(item).path, from: tempDir.path),
        'SizeInBytes': 100,
        'DownloadDate': 1,
        'Data': jsonEncode(item.toJson()),
        'ServerId': 'srv',
      };
      await db.insert(
        'Downloads',
        row(
          const LibraryItem(
            id: 'a1',
            name: 'a1',
            kind: ItemKind.song,
            albumId: 'al',
          ),
        ),
      );
      await db.insert(
        'Downloads',
        row(
          const LibraryItem(
            id: 's1',
            name: 's1',
            kind: ItemKind.song,
            albumId: 'sa',
          ),
        ),
      );
      await db.insert(
        'Downloads',
        row(
          const LibraryItem(
            id: 'p1',
            name: 'p1',
            kind: ItemKind.song,
            albumId: 'pa',
          ),
        ),
      );
      await db.insert('Albums', {
        'Id': 'al',
        'SizeInBytes': 100,
        'DownloadDate': 1,
        'Data': jsonEncode(
          const LibraryItem(
            id: 'al',
            name: 'al',
            kind: ItemKind.album,
          ).toJson(),
        ),
        'ServerId': 'srv',
      });
      await db.insert('Playlists', {
        'Id': playlist.id,
        'ServerId': 'srv',
        'SizeInBytes': 100,
        'DownloadDate': 1,
        'Data': jsonEncode(playlist.toJson()),
      });
      await db.insert('PlaylistSongs', {
        'PlaylistId': playlist.id,
        'SongId': 'p1',
        'ServerId': 'srv',
        'Position': 0,
      });
      await db.close();
    }

    test('belong to nobody until the account claims them', () async {
      await seedVersion20();
      final anna = dbFor('anna');

      expect(await anna.getDownloadedAlbums(), isEmpty);
      expect(await anna.getStandaloneSongs(), isEmpty);

      await anna.claimUnowned(serverId: 'srv', userId: 'anna');

      expect((await anna.getDownloadedAlbums()).map((a) => a.item.id), [
        'al',
      ]);
      expect((await anna.getDownloadedPlaylists()).map((p) => p.item.id), [
        playlist.id,
      ]);
      expect((await anna.getStandaloneSongs()).map((s) => s.item.id), ['s1']);
      expect(await dbFor('ben').getDownloadedAlbums(), isEmpty);
      expect(await dbFor('ben').isSongDownloaded('s1'), isFalse);
    });

    test('unclaimed downloads are kept when someone deletes theirs', () async {
      await seedVersion20();
      final ben = dbFor('ben');

      await ben.deleteDownloadedSong('s1');

      expect(await ben.getDownloadedSongPath('s1'), isNotNull);
    });
  });
}

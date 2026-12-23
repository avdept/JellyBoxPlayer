import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/companion/companion_models.dart';
import 'package:jplayer/src/domain/providers/companion_import_provider.dart';
import 'package:jplayer/src/presentation/shell/companion_import.dart';

void main() {
  UploadBatch batch(UploadBatchStatus status) => UploadBatch(
    id: 1,
    title: 'Album',
    fileCount: 3,
    totalBytes: 100,
    status: status,
  );

  CompanionJob job(String state, List<String> albumStates) =>
      CompanionJob.fromJson({
        'id': 'j',
        'state': state,
        'albums': [
          for (final album in albumStates) {'state': album},
        ],
      });

  group('removing an import from the list', () {
    test('is not offered while files are still being sent', () {
      expect(
        companionBatchCanDismiss(batch(UploadBatchStatus.uploading), null),
        isFalse,
      );
      expect(
        companionBatchCanDismiss(batch(UploadBatchStatus.starting), null),
        isFalse,
      );
    });

    test('is offered for a failed or cancelled upload', () {
      expect(
        companionBatchCanDismiss(batch(UploadBatchStatus.failed), null),
        isTrue,
      );
      expect(
        companionBatchCanDismiss(batch(UploadBatchStatus.cancelled), null),
        isTrue,
      );
    });

    test('waits for albums the companion is still working on', () {
      final started = batch(UploadBatchStatus.started);

      expect(
        companionBatchCanDismiss(
          started,
          job(CompanionJobState.review, [CompanionAlbumState.processing, '']),
        ),
        isFalse,
      );
      expect(
        companionBatchCanDismiss(
          started,
          job(CompanionJobState.review, ['', CompanionAlbumState.skipped]),
        ),
        isTrue,
      );
      expect(
        companionBatchCanDismiss(
          started,
          job(CompanionJobState.done, [CompanionAlbumState.placing]),
        ),
        isTrue,
      );
    });
  });

  test('album details leave out what the files did not say', () {
    CompanionAlbum album(Map<String, dynamic> shown) =>
        CompanionAlbum.fromJson(0, {'shown': shown});

    expect(
      companionAlbumDetails(
        album({
          'artist': 'Pyramaze',
          'year': '2020',
          'tracks': [1, 2, 3],
        }),
      ),
      'Pyramaze · 2020 · 3 tracks',
    );
    expect(
      companionAlbumDetails(
        album({
          'tracks': [1],
        }),
      ),
      '1 track',
    );
    expect(companionAlbumDetails(album({})), '');
  });

  test('sizes are shown in the unit that fits', () {
    expect(companionSizeLabel(512 * 1024), '512 KB');
    expect(companionSizeLabel(5 * 1024 * 1024 + 512 * 1024), '5.5 MB');
    expect(companionSizeLabel(3 * 1024 * 1024 * 1024), '3.00 GB');
  });
}

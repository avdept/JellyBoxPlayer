import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/telemetry/telemetry.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:optional_features/lidarr.dart';

export 'package:jplayer/src/domain/providers/lidarr_provider.dart'
    show
        LidarrAddPlan,
        LidarrAlbumTarget,
        LidarrArtistTarget,
        LidarrEntityState,
        LidarrEntityStatus,
        LidarrPlacement,
        LidarrTarget,
        lidarrAddVisibleProvider,
        lidarrAdderProvider,
        lidarrClientProvider,
        lidarrPlacementProvider;

typedef LidarrCandidate = ({String title, String subtitle});

LidarrEntityStatus? watchLidarrStatus(WidgetRef ref, LidarrTarget target) =>
    switch (target) {
      LidarrAlbumTarget(:final album) =>
        ref
            .watch(
              lidarrAlbumStatusProvider((
                upc: album.upc,
                artistName: album.artistName,
              )),
            )
            .valueOrNull,
      LidarrArtistTarget(:final artist) =>
        ref.watch(lidarrArtistStatusProvider(artist.name)).valueOrNull,
    };

String lidarrButtonLabel(LidarrTarget target, LidarrEntityStatus? status) =>
    switch (status?.state) {
      null || LidarrEntityState.notAdded => 'Add to Lidarr',
      LidarrEntityState.added => switch (target) {
        LidarrArtistTarget() => 'Already in Lidarr',
        LidarrAlbumTarget() => 'In Lidarr, not monitored',
      },
      LidarrEntityState.monitored => 'Monitored',
      LidarrEntityState.downloading =>
        'Adding ${((status?.progress ?? 0) * 100).round()}%',
      LidarrEntityState.downloaded => 'Added',
    };

int? lidarrSearchableAlbumId(LidarrEntityStatus? status) =>
    status?.state == LidarrEntityState.monitored ? status?.albumId : null;

String describeLidarrError(Object error) =>
    error is LidarrException ? error.message : 'Lidarr request failed: $error';

Future<String> searchLidarrAgain(
  WidgetRef ref,
  int albumId,
  String title,
) async {
  try {
    await ref.read(lidarrAdderProvider).searchAlbum(albumId);
    return 'Lidarr is searching for "$title"';
  } on Object catch (error) {
    return describeLidarrError(error);
  }
}

mixin LidarrAdding<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  LidarrTarget get target;

  void lidarrFinished(String message);

  LidarrAddPlan? addPlan;
  String? addError;
  int selectedCandidate = 0;
  bool monitorArtist = true;
  bool submitting = false;
  bool confirmingMonitor = false;

  @override
  void initState() {
    super.initState();
    final connected = ref.read(lidarrClientProvider) != null;
    Telemetry.track(
      'lidarr-add-opened',
      props: {'kind': _kind, 'connected': '$connected'},
    );
    if (connected) unawaited(loadAddPlan());
  }

  String get _kind => switch (target) {
    LidarrAlbumTarget() => 'album',
    LidarrArtistTarget() => 'artist',
  };

  void _trackSubmit(String result) => Telemetry.track(
    'lidarr-add-confirmed',
    props: {
      'kind': _kind,
      'result': result,
      if (target is LidarrAlbumTarget) 'monitor-artist': '$monitorArtist',
    },
  );

  Future<void> loadAddPlan() async {
    try {
      final plan = await ref.read(lidarrAdderProvider).plan(target);
      if (!mounted) return;
      setState(() => addPlan = plan);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => addError = describeLidarrError(error));
    }
  }

  bool get lidarrConnected => ref.watch(lidarrClientProvider) != null;

  bool get alreadyAdded {
    final plan = addPlan;
    if (plan == null) return false;
    return plan.albums.isNotEmpty
        ? plan.albums[selectedCandidate].isAdded
        : plan.artists[selectedCandidate].isAdded;
  }

  bool get artistIsNew {
    final plan = addPlan;
    if (plan == null || plan.albums.isEmpty) return false;
    final album = plan.albums[selectedCandidate];
    return !album.isAdded && !(album.artist?.isAdded ?? true);
  }

  String get monitoredArtistName =>
      addPlan?.albums.elementAtOrNull(selectedCandidate)?.artist?.name ??
      'this artist';

  LidarrEntityStatus? get existingStatus {
    final plan = addPlan;
    final target = this.target;
    if (plan == null || !plan.exact || !alreadyAdded) return null;
    if (target is! LidarrAlbumTarget) return null;
    final status = ref
        .watch(
          lidarrAlbumStatusProvider((
            upc: target.album.upc,
            artistName: target.album.artistName,
          )),
        )
        .valueOrNull;
    if (status == null || status.state == LidarrEntityState.notAdded) {
      return null;
    }
    return status;
  }

  int? get unmonitoredAlbumId {
    final status = existingStatus;
    return status?.state == LidarrEntityState.added ? status?.albumId : null;
  }

  bool get canAdd {
    final plan = addPlan;
    return plan != null && plan.candidateCount > 0 && !alreadyAdded;
  }

  List<LidarrCandidate> get candidates {
    final plan = addPlan;
    if (plan == null) return const [];
    return [
      for (final album in plan.albums)
        (
          title: album.title,
          subtitle: [
            ?album.artist?.name,
            ?album.albumType,
            if (album.releaseDate case final date?) '${date.year}',
            if (album.isAdded) 'already in Lidarr',
          ].join(' · '),
        ),
      for (final artist in plan.artists)
        (
          title: artist.name,
          subtitle: [
            ?artist.disambiguation,
            if (artist.isAdded) 'already in Lidarr',
          ].join(' · '),
        ),
    ];
  }

  String statusLine(LidarrEntityStatus status) {
    final title = target.title;
    return switch (status.state) {
      LidarrEntityState.monitored => 'Lidarr monitors "$title"',
      LidarrEntityState.downloading =>
        'Lidarr adds "$title" at ${((status.progress ?? 0) * 100).round()}%',
      LidarrEntityState.downloaded => 'Lidarr added "$title"',
      LidarrEntityState.added || LidarrEntityState.notAdded =>
        'Lidarr has "$title" but does not monitor it',
    };
  }

  String placementSummary(AsyncValue<LidarrPlacement?> placement) {
    final value = placement.valueOrNull;
    return switch (placement) {
      AsyncError() => 'Could not read the Lidarr root folders.',
      AsyncData() when value == null =>
        'Choose a root folder for Lidarr in Settings first.',
      AsyncData() => [
        'Root folder: ${value!.rootFolder.label}',
        'Quality: ${value.qualityProfile?.name ?? '?'}',
        'Metadata: ${value.metadataProfile?.name ?? '?'}',
        switch (target) {
          LidarrArtistTarget() => 'All albums will be monitored',
          LidarrAlbumTarget() when artistIsNew && monitorArtist =>
            'All albums will be monitored',
          LidarrAlbumTarget() => 'Only this album will be monitored',
        },
      ].join(' · '),
      _ => 'Reading Lidarr settings…',
    };
  }

  void selectCandidate(int index) => setState(() => selectedCandidate = index);

  void setMonitorArtist({required bool value}) =>
      setState(() => monitorArtist = value);

  void cancelMonitorConfirmation() => setState(() => confirmingMonitor = false);

  void requestAdd() {
    if (addPlan == null) return;
    final confirmed = ref.read(
      settingProvider(AppSetting.lidarrMonitorArtistConfirmed),
    );
    if (artistIsNew && monitorArtist && !confirmed) {
      setState(() => confirmingMonitor = true);
      return;
    }
    unawaited(_submit());
  }

  void confirmMonitor() {
    ref
        .read(appSettingsProvider.notifier)
        .setEnabled(AppSetting.lidarrMonitorArtistConfirmed, value: true);
    setState(() => confirmingMonitor = false);
    unawaited(_submit());
  }

  Future<void> _submit() async {
    final plan = addPlan;
    final placement = ref.read(lidarrPlacementProvider).valueOrNull;
    if (plan == null || placement == null || submitting) return;
    setState(() {
      submitting = true;
      addError = null;
    });
    final adder = ref.read(lidarrAdderProvider);
    final search = ref.read(settingProvider(AppSetting.lidarrSearchOnAdd));
    try {
      final outcome = plan.albums.isNotEmpty
          ? await adder.addAlbum(
              plan.albums[selectedCandidate],
              defaults: placement.defaults,
              search: search,
              monitorArtist: monitorArtist,
            )
          : await adder.addArtist(
              plan.artists[selectedCandidate],
              defaults: placement.defaults,
              search: search,
            );
      _trackSubmit(switch (outcome) {
        LidarrAddOutcome.added => 'added',
        LidarrAddOutcome.alreadyAdded => 'already-added',
      });
      if (!mounted) return;
      final name = plan.albums.isNotEmpty
          ? plan.albums[selectedCandidate].title
          : plan.artists[selectedCandidate].name;
      lidarrFinished(switch (outcome) {
        LidarrAddOutcome.added => 'Added "$name" to Lidarr',
        LidarrAddOutcome.alreadyAdded => '"$name" is already in Lidarr',
      });
    } on Object catch (error) {
      _fail(error);
    }
  }

  Future<void> monitorExisting(int albumId) async {
    if (submitting) return;
    setState(() {
      submitting = true;
      addError = null;
    });
    final search = ref.read(settingProvider(AppSetting.lidarrSearchOnAdd));
    try {
      await ref.read(lidarrAdderProvider).monitorAlbum(albumId, search: search);
      _trackSubmit('monitored');
      if (!mounted) return;
      lidarrFinished('Lidarr now monitors "${target.title}"');
    } on Object catch (error) {
      _fail(error);
    }
  }

  void _fail(Object error) {
    _trackSubmit('failed');
    if (!mounted) return;
    setState(() {
      submitting = false;
      addError = describeLidarrError(error);
    });
  }
}

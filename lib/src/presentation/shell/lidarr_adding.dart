import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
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
      null || LidarrEntityState.notAdded => S.current.addToLidarr,
      LidarrEntityState.added => switch (target) {
        LidarrArtistTarget() => S.current.alreadyInLidarr,
        LidarrAlbumTarget() => S.current.inLidarrNotMonitored,
      },
      LidarrEntityState.monitored => S.current.lidarrMonitored,
      LidarrEntityState.downloading => S.current.lidarrAddingPercent(
        ((status?.progress ?? 0) * 100).round(),
      ),
      LidarrEntityState.downloaded => S.current.added,
    };

int? lidarrSearchableAlbumId(LidarrEntityStatus? status) =>
    status?.state == LidarrEntityState.monitored ? status?.albumId : null;

String describeLidarrError(Object error) => error is LidarrException
    ? error.message
    : S.current.lidarrRequestFailed('$error');

Future<String> searchLidarrAgain(
  WidgetRef ref,
  int albumId,
  String title,
) async {
  try {
    await ref.read(lidarrAdderProvider).searchAlbum(albumId);
    return S.current.lidarrIsSearchingFor(title);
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
      S.current.thisArtist;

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
            if (album.isAdded) S.current.alreadyInLidarrLower,
          ].join(' · '),
        ),
      for (final artist in plan.artists)
        (
          title: artist.name,
          subtitle: [
            ?artist.disambiguation,
            if (artist.isAdded) S.current.alreadyInLidarrLower,
          ].join(' · '),
        ),
    ];
  }

  String statusLine(LidarrEntityStatus status) {
    final title = target.title;
    return switch (status.state) {
      LidarrEntityState.monitored => S.current.lidarrMonitorsTitle(title),
      LidarrEntityState.downloading => S.current.lidarrAddsTitleAt(
        title,
        ((status.progress ?? 0) * 100).round(),
      ),
      LidarrEntityState.downloaded => S.current.lidarrAddedTitle(title),
      LidarrEntityState.added ||
      LidarrEntityState.notAdded => S.current.lidarrHasTitleNotMonitored(title),
    };
  }

  String placementSummary(AsyncValue<LidarrPlacement?> placement) {
    final value = placement.valueOrNull;
    return switch (placement) {
      AsyncError() => S.current.couldNotReadLidarrRootFolders,
      AsyncData() when value == null => S.current.chooseLidarrRootFolderFirst,
      AsyncData() => [
        S.current.lidarrRootFolderValue(value!.rootFolder.label),
        S.current.lidarrQualityValue(value.qualityProfile?.name ?? '?'),
        S.current.lidarrMetadataValue(value.metadataProfile?.name ?? '?'),
        switch (target) {
          LidarrArtistTarget() => S.current.allAlbumsWillBeMonitored,
          LidarrAlbumTarget() when artistIsNew && monitorArtist =>
            S.current.allAlbumsWillBeMonitored,
          LidarrAlbumTarget() => S.current.onlyThisAlbumWillBeMonitored,
        },
      ].join(' · '),
      _ => S.current.readingLidarrSettings,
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
        LidarrAddOutcome.added => S.current.addedToLidarr(name),
        LidarrAddOutcome.alreadyAdded => S.current.nameAlreadyInLidarr(name),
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
      lidarrFinished(S.current.lidarrNowMonitors(target.title));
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

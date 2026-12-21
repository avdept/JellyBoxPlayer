import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/telemetry/telemetry.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/lidarr_connect_form.dart';
import 'package:optional_features/lidarr.dart';

Future<void> showLidarrAddSheet(BuildContext context, LidarrTarget target) =>
    showFormModal<void>(
      context,
      builder: (context) => LidarrAddSheet(target: target),
    );

class LidarrAddSheet extends ConsumerStatefulWidget {
  const LidarrAddSheet({
    required this.target,
    this.padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    super.key,
  });

  final LidarrTarget target;
  final EdgeInsets padding;

  @override
  ConsumerState<LidarrAddSheet> createState() => _LidarrAddSheetState();
}

class _LidarrAddSheetState extends ConsumerState<LidarrAddSheet> {
  LidarrAddPlan? _plan;
  String? _error;
  var _selected = 0;
  var _monitorArtist = true;
  var _submitting = false;
  var _confirmingMonitor = false;

  @override
  void initState() {
    super.initState();
    final connected = ref.read(lidarrClientProvider) != null;
    Telemetry.track(
      'lidarr-add-opened',
      props: {'kind': _kind, 'connected': '$connected'},
    );
    if (connected) unawaited(_load());
  }

  String get _kind => switch (widget.target) {
    LidarrAlbumTarget() => 'album',
    LidarrArtistTarget() => 'artist',
  };

  void _trackSubmit(String result) => Telemetry.track(
    'lidarr-add-confirmed',
    props: {
      'kind': _kind,
      'result': result,
      if (widget.target is LidarrAlbumTarget)
        'monitor-artist': '$_monitorArtist',
    },
  );

  Future<void> _load() async {
    try {
      final plan = await ref.read(lidarrAdderProvider).plan(widget.target);
      if (!mounted) return;
      setState(() => _plan = plan);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = _describe(error));
    }
  }

  void _onAdd() {
    final plan = _plan;
    if (plan == null) return;
    final confirmed = ref.read(
      settingProvider(AppSetting.lidarrMonitorArtistConfirmed),
    );
    if (_artistIsNew(plan) && _monitorArtist && !confirmed) {
      setState(() => _confirmingMonitor = true);
      return;
    }
    unawaited(_submit());
  }

  void _confirmMonitor() {
    ref
        .read(appSettingsProvider.notifier)
        .setEnabled(AppSetting.lidarrMonitorArtistConfirmed, value: true);
    setState(() => _confirmingMonitor = false);
    unawaited(_submit());
  }

  Future<void> _submit() async {
    final plan = _plan;
    final placement = ref.read(lidarrPlacementProvider).valueOrNull;
    if (plan == null || placement == null || _submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final adder = ref.read(lidarrAdderProvider);
    final search = ref.read(settingProvider(AppSetting.lidarrSearchOnAdd));
    try {
      final outcome = plan.albums.isNotEmpty
          ? await adder.addAlbum(
              plan.albums[_selected],
              defaults: placement.defaults,
              search: search,
              monitorArtist: _monitorArtist,
            )
          : await adder.addArtist(
              plan.artists[_selected],
              defaults: placement.defaults,
              search: search,
            );
      _trackSubmit(switch (outcome) {
        LidarrAddOutcome.added => 'added',
        LidarrAddOutcome.alreadyAdded => 'already-added',
      });
      if (!mounted) return;
      final name = plan.albums.isNotEmpty
          ? plan.albums[_selected].title
          : plan.artists[_selected].name;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(switch (outcome) {
            LidarrAddOutcome.added => S.current.addedToLidarr(name),
            LidarrAddOutcome.alreadyAdded => S.current.nameAlreadyInLidarr(
              name,
            ),
          }),
        ),
      );
    } on Object catch (error) {
      _trackSubmit('failed');
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = _describe(error);
      });
    }
  }

  Future<void> _monitor(int albumId) async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final search = ref.read(settingProvider(AppSetting.lidarrSearchOnAdd));
    try {
      await ref.read(lidarrAdderProvider).monitorAlbum(albumId, search: search);
      _trackSubmit('monitored');
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.current.lidarrNowMonitors(widget.target.title)),
        ),
      );
    } on Object catch (error) {
      _trackSubmit('failed');
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = _describe(error);
      });
    }
  }

  static String _describe(Object error) => error is LidarrException
      ? error.message
      : S.current.lidarrRequestFailed('$error');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    final connected = ref.watch(lidarrClientProvider) != null;
    final placement = ref.watch(lidarrPlacementProvider);
    final plan = _plan;
    final status = switch (widget.target) {
      LidarrAlbumTarget(:final album) =>
        ref
            .watch(
              lidarrAlbumStatusProvider((
                upc: album.upc,
                artistName: album.artistName,
              )),
            )
            .valueOrNull,
      LidarrArtistTarget() => null,
    };
    final inLidarr =
        plan != null &&
        plan.exact &&
        _alreadyAdded(plan) &&
        status != null &&
        status.state != LidarrEntityState.notAdded;
    final unmonitoredId = inLidarr && status.state == LidarrEntityState.added
        ? status.albumId
        : null;

    return SafeArea(
      top: false,
      minimum: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModalFormHeader(
            inLidarr ? widget.target.title : S.of(context).addToLidarr,
          ),
          const SizedBox(height: 12),
          if (_confirmingMonitor) ...[
            Text(
              switch (plan?.albums[_selected].artist?.name) {
                final name? => S.of(context).monitorArtistNote(name),
                null => S.of(context).monitorThisArtistNote,
              },
              style: TextStyle(fontSize: 14, color: muted),
            ),
            const SizedBox(height: 8),
            Text(
              S.of(context).monitorArtistUncheckNote,
              style: TextStyle(fontSize: 13, color: muted),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => setState(() => _confirmingMonitor = false),
                  style: ModalFormActions.buttonStyle(context),
                  child: Text(S.of(context).back),
                ),
                TextButton(
                  onPressed: _confirmMonitor,
                  style: ModalFormActions.buttonStyle(context, primary: true),
                  child: Text(S.of(context).confirm),
                ),
              ],
            ),
          ] else if (!connected) ...[
            Text(
              S.of(context).connectLidarrFirst,
              style: TextStyle(fontSize: 14, color: muted),
            ),
            const SizedBox(height: 8),
            LidarrConnectForm.embedded(onConnected: () => unawaited(_load())),
          ] else if (plan == null && _error == null) ...[
            Row(
              children: [
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(
                  S.of(context).lookingUpInLidarr(widget.target.title),
                  style: TextStyle(fontSize: 14, color: muted),
                ),
              ],
            ),
          ] else ...[
            if (plan != null) ...[
              if (plan.candidateCount == 0)
                Text(
                  S.of(context).lidarrCouldNotFind(widget.target.title),
                  style: TextStyle(fontSize: 14, color: muted),
                )
              else if (inLidarr) ...[
                Text(
                  _statusLine(status),
                  style: TextStyle(fontSize: 14, color: muted),
                ),
              ] else ...[
                Text(
                  plan.exact
                      ? S.of(context).lidarrWillAdd
                      : S.of(context).lidarrFoundPickOne,
                  style: TextStyle(fontSize: 14, color: muted),
                ),
                const SizedBox(height: 8),
                ..._candidates(plan, theme),
                if (_artistIsNew(plan))
                  AppCheckbox(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    value: _monitorArtist,
                    expand: true,
                    label: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(S.of(context).monitorArtist),
                        Text(
                          S.of(context).monitorArtistSubtitle,
                          style: TextStyle(fontSize: 13, color: muted),
                        ),
                      ],
                    ),
                    onChanged: _submitting
                        ? null
                        : (value) => setState(() => _monitorArtist = value),
                  ),
                const SizedBox(height: 12),
                _placementSummary(placement, muted, plan),
              ],
            ],
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  error,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (unmonitoredId != null)
              ModalFormActions(
                submitLabel: S.of(context).monitor,
                onSubmit: () => unawaited(_monitor(unmonitoredId)),
                busy: _submitting,
              )
            else if (plan != null &&
                plan.candidateCount > 0 &&
                !_alreadyAdded(plan))
              ModalFormActions(
                submitLabel: S.of(context).add,
                onSubmit: placement.valueOrNull == null ? () {} : _onAdd,
                busy: _submitting || placement.isLoading,
              ),
          ],
        ],
      ),
    );
  }

  String _statusLine(LidarrEntityStatus status) {
    final title = widget.target.title;
    return switch (status.state) {
      LidarrEntityState.monitored => S.current.lidarrMonitorsTitle(title),
      LidarrEntityState.downloading => S.current.lidarrAddsTitleAt(
        title,
        ((status.progress ?? 0) * 100).round(),
      ),
      LidarrEntityState.downloaded => S.current.lidarrAddedTitle(title),
      LidarrEntityState.added || LidarrEntityState.notAdded =>
        S.current.lidarrHasTitleNotMonitored(title),
    };
  }

  bool _alreadyAdded(LidarrAddPlan plan) => plan.albums.isNotEmpty
      ? plan.albums[_selected].isAdded
      : plan.artists[_selected].isAdded;

  bool _artistIsNew(LidarrAddPlan plan) =>
      plan.albums.isNotEmpty &&
      !plan.albums[_selected].isAdded &&
      !(plan.albums[_selected].artist?.isAdded ?? true);

  List<Widget> _candidates(LidarrAddPlan plan, ThemeData theme) {
    final rows = <({String title, String subtitle, bool added})>[
      for (final album in plan.albums)
        (
          title: album.title,
          subtitle: [
            ?album.artist?.name,
            ?album.albumType,
            if (album.releaseDate case final date?) '${date.year}',
            if (album.isAdded) S.current.alreadyInLidarrLower,
          ].join(' · '),
          added: album.isAdded,
        ),
      for (final artist in plan.artists)
        (
          title: artist.name,
          subtitle: [
            ?artist.disambiguation,
            if (artist.isAdded) S.current.alreadyInLidarrLower,
          ].join(' · '),
          added: artist.isAdded,
        ),
    ];
    if (rows.length == 1) {
      final row = rows.single;
      return [
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(
            row.title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: row.subtitle.isEmpty ? null : Text(row.subtitle),
        ),
      ];
    }
    return [
      RadioGroup<int>(
        groupValue: _selected,
        onChanged: (value) => setState(() => _selected = value ?? 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < rows.length; index++)
              RadioListTile<int>(
                value: index,
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  rows[index].title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: rows[index].subtitle.isEmpty
                    ? null
                    : Text(rows[index].subtitle),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _placementSummary(
    AsyncValue<LidarrPlacement?> placement,
    Color muted,
    LidarrAddPlan plan,
  ) {
    final value = placement.valueOrNull;
    final text = switch (placement) {
      AsyncError() => S.current.couldNotReadLidarrRootFolders,
      AsyncData() when value == null =>
        S.current.chooseLidarrRootFolderFirst,
      AsyncData() => [
        S.current.lidarrRootFolderValue(value!.rootFolder.label),
        S.current.lidarrQualityValue(value.qualityProfile?.name ?? '?'),
        S.current.lidarrMetadataValue(value.metadataProfile?.name ?? '?'),
        switch (widget.target) {
          LidarrArtistTarget() => S.current.allAlbumsWillBeMonitored,
          LidarrAlbumTarget() when _artistIsNew(plan) && _monitorArtist =>
            S.current.allAlbumsWillBeMonitored,
          LidarrAlbumTarget() => S.current.onlyThisAlbumWillBeMonitored,
        },
      ].join(' · '),
      _ => S.current.readingLidarrSettings,
    };
    return Text(text, style: TextStyle(fontSize: 12, color: muted));
  }
}

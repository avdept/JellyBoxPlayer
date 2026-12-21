import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/shell/lidarr_adding.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/lidarr_connect_form.dart';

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

class _LidarrAddSheetState extends ConsumerState<LidarrAddSheet>
    with LidarrAdding {
  @override
  LidarrTarget get target => widget.target;

  @override
  void lidarrFinished(String message) {
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    final connected = lidarrConnected;
    final placement = ref.watch(lidarrPlacementProvider);
    final plan = addPlan;
    final status = existingStatus;
    final inLidarr = status != null;
    final unmonitoredId = unmonitoredAlbumId;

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
          if (confirmingMonitor) ...[
            Text(
              'Monitoring the artist tells Lidarr to monitor every album '
              'by $monitoredArtistName, '
              'not only this one. Lidarr will also keep adding new '
              'releases as they come out.',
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
                  onPressed: cancelMonitorConfirmation,
                  style: ModalFormActions.buttonStyle(context),
                  child: Text(S.of(context).back),
                ),
                TextButton(
                  onPressed: confirmMonitor,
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
            LidarrConnectForm.embedded(
              onConnected: () => unawaited(loadAddPlan()),
            ),
          ] else if (plan == null && addError == null) ...[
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
                  statusLine(status),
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
                ..._candidates(),
                if (artistIsNew)
                  AppCheckbox(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    value: monitorArtist,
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
                    onChanged: submitting
                        ? null
                        : (value) => setMonitorArtist(value: value),
                  ),
                const SizedBox(height: 12),
                Text(
                  placementSummary(placement),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ],
            if (addError case final error?)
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
                submitLabel: 'Monitor',
                onSubmit: () => unawaited(monitorExisting(unmonitoredId)),
                busy: submitting,
              )
            else if (canAdd)
              ModalFormActions(
                submitLabel: 'Add',
                onSubmit: placement.valueOrNull == null ? () {} : requestAdd,
                busy: submitting || placement.isLoading,
              ),
          ],
        ],
      ),
    );
  }

  List<Widget> _candidates() {
    final rows = candidates;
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
        groupValue: selectedCandidate,
        onChanged: (value) => selectCandidate(value ?? 0),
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
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/sleep_timer_provider.dart';
import 'package:jplayer/src/presentation/shell/sleep_timer_data.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

class SleepTimerButton extends ConsumerWidget {
  const SleepTimerButton({this.color, this.iconSize, this.style, super.key});

  final Color? color;
  final double? iconSize;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = ref.watch(sleepTimerProvider) != null;
    return HoverIconButton(
      onPressed: () => unawaited(showSleepTimerModal(context)),
      color: color,
      selectedColor: Colors.redAccent,
      iconSize: iconSize,
      style: style,
      tooltip: S.of(context).sleepTimer,
      icon: const Icon(Icons.schedule),
      selectedIcon: const Icon(Icons.watch_later),
      isSelected: isActive,
    );
  }
}

Future<void> showSleepTimerModal(BuildContext context) =>
    showFormModal<void>(context, builder: (context) => const SleepTimerForm());

class SleepTimerForm extends ConsumerStatefulWidget {
  const SleepTimerForm({super.key});

  @override
  ConsumerState<SleepTimerForm> createState() => _SleepTimerFormState();
}

class _SleepTimerFormState extends ConsumerState<SleepTimerForm>
    with SleepTimerData {
  late final TextEditingController _tracksController;

  TimeOfDay get _time =>
      TimeOfDay(hour: sleepTime.hour, minute: sleepTime.minute);

  @override
  void initState() {
    super.initState();
    _tracksController = TextEditingController(text: '$sleepTracks');
  }

  @override
  void dispose() {
    _tracksController.dispose();
    super.dispose();
  }

  int? get _trackCount => int.tryParse(_tracksController.text);

  bool get _canSave => canStartSleepTimer(tracks: _trackCount);

  void _save() {
    if (!startSleepTimer(tracks: _trackCount)) return;
    Navigator.of(context).pop();
  }

  Future<void> _pickTime() async {
    setState(() => sleepMode = SleepTimerMode.time);
    final isDesktop = DeviceType.fromScreenSize(
      MediaQuery.sizeOf(context),
    ).isDesktop;
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      initialEntryMode: isDesktop
          ? TimePickerEntryMode.input
          : TimePickerEntryMode.dial,
    );
    if (picked == null || !mounted) return;
    setState(() => sleepTime = (hour: picked.hour, minute: picked.minute));
  }

  void _cancel() {
    stopSleepTimer();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModalFormHeader(S.of(context).sleepTimerStopIn),
        const SizedBox(height: 8),
        RadioGroup<SleepTimerMode>(
          groupValue: sleepMode,
          onChanged: (mode) => setState(() => sleepMode = mode ?? sleepMode),
          child: Column(
            children: [
              Row(
                children: [
                  const Radio(value: SleepTimerMode.tracks),
                  SizedBox(width: 64, child: _tracksField()),
                  const SizedBox(width: 10),
                  Text(S.of(context).sleepTimerTracks),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Radio(value: SleepTimerMode.minutes),
                  Expanded(
                    child: Slider(
                      value: sleepMinutes.toDouble(),
                      min: 1,
                      max: 60,
                      divisions: 59,
                      label: S.of(context).minutesShort(sleepMinutes),
                      onChanged: (value) => setState(() {
                        sleepMode = SleepTimerMode.minutes;
                        sleepMinutes = value.round();
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 56,
                    child: Text(S.of(context).minutesShort(sleepMinutes)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Radio(value: SleepTimerMode.time),
                  Text(S.of(context).sleepTimerAt),
                  const SizedBox(width: 10),
                  _timeButton(),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: _cancel,
              style: ModalFormActions.buttonStyle(context),
              child: Text(
                sleepTimerRunning
                    ? S.of(context).stopTimer
                    : S.of(context).cancel,
              ),
            ),
            TextButton(
              onPressed: _canSave ? _save : null,
              style: ModalFormActions.buttonStyle(context, primary: true),
              child: Text(S.of(context).save),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _timeButton() => TextButton(
    onPressed: () => unawaited(_pickTime()),
    style: TextButton.styleFrom(
      backgroundColor: AppColors.from(context).field,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    child: Text(
      _time.format(context),
      style: TextStyle(color: AppColors.from(context).onField),
    ),
  );

  Widget _tracksField() => TextField(
    controller: _tracksController,
    keyboardType: TextInputType.number,
    textAlign: TextAlign.center,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(3),
    ],
    onTap: () => setState(() => sleepMode = SleepTimerMode.tracks),
    onChanged: (_) => setState(() => sleepMode = SleepTimerMode.tracks),
    style: TextStyle(color: AppColors.from(context).onField),
    decoration: InputDecoration(
      filled: true,
      fillColor: AppColors.from(context).field,
      isDense: true,
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    ),
  );
}

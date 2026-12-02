import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/widgets/app_chip.dart';
import 'package:jplayer/src/presentation/widgets/app_dropdown.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_ref_picker.dart';

typedef RefSearchFor = RefSearch Function(SmartField field);

class SmartRuleRow extends StatelessWidget {
  const SmartRuleRow({
    required this.rule,
    required this.fields,
    required this.searchFor,
    required this.onChanged,
    required this.onRemove,
    required this.keyPrefix,
    super.key,
  });

  final SmartRule rule;
  final List<SmartField> fields;
  final RefSearchFor searchFor;
  final ValueChanged<SmartRule> onChanged;
  final VoidCallback onRemove;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
      decoration: BoxDecoration(
        color: colors.field.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: rule.isValid
              ? Colors.transparent
              : Theme.of(context).colorScheme.error.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SmartSelect<SmartField>(
                  value: rule.field,
                  values: fields.contains(rule.field)
                      ? fields
                      : [...fields, rule.field],
                  label: smartFieldLabel,
                  onChanged: (field) => onChanged(SmartRule.initial(field)),
                ),
                SmartSelect<RuleOperator>(
                  value: rule.operator,
                  values: [
                    for (final op in RuleOperator.values)
                      if (op == rule.operator ||
                          operatorsFor(rule.field).contains(op))
                        op,
                  ],
                  label: (op) => smartOperatorLabel(rule.field, op),
                  onChanged: (op) => onChanged(rule.withOperator(op)),
                ),
                ..._value(context),
              ],
            ),
          ),
          SmartRemoveButton(tooltip: 'Remove rule', onPressed: onRemove),
        ],
      ),
    );
  }

  String _key(String part) => '$keyPrefix-${rule.field.name}-$part';

  List<Widget> _value(BuildContext context) {
    switch (rule.operator) {
      case RuleOperator.isAnyOf || RuleOperator.isNoneOf:
        return [
          _RefChips(
            refs: rule.refs,
            onChanged: (refs) => onChanged(rule.copyWith(refs: refs)),
            onAdd: () async {
              final picked = await showSmartRefPicker(
                context,
                title: smartFieldLabel(rule.field),
                search: searchFor(rule.field),
                selected: rule.refs,
              );
              if (picked != null) onChanged(rule.copyWith(refs: picked));
            },
          ),
        ];
      case RuleOperator.equals when rule.field == SmartField.title:
      case RuleOperator.contains || RuleOperator.notContains:
        return [
          SmartTextField(
            key: ValueKey(_key('text')),
            initial: rule.text ?? '',
            width: 180,
            onChanged: (text) => onChanged(rule.copyWith(text: () => text)),
          ),
        ];
      case RuleOperator.equals ||
          RuleOperator.greaterThan ||
          RuleOperator.lessThan:
        return [
          ..._number(rule.number, 'n', (v) => rule.copyWith(number: () => v)),
          ..._recentWindow(),
        ];
      case RuleOperator.between:
        return [
          ..._number(rule.number, 'n', (v) => rule.copyWith(number: () => v)),
          const Text('and'),
          ..._number(rule.upper, 'u', (v) => rule.copyWith(upper: () => v)),
          ..._recentWindow(),
        ];
      case RuleOperator.inLast || RuleOperator.notInLast:
        return _period();
      case RuleOperator.isEmpty ||
          RuleOperator.isNotEmpty ||
          RuleOperator.isTrue ||
          RuleOperator.isFalse:
        return const [];
    }
  }

  List<Widget> _number(
    num? value,
    String part,
    SmartRule Function(num? value) update,
  ) {
    if (rule.field == SmartField.rating) {
      return [
        SmartSelect<int>(
          value: (value ?? 3).toInt().clamp(1, 5),
          values: const [1, 2, 3, 4, 5],
          label: (stars) => '$stars ★',
          onChanged: (stars) => onChanged(update(stars)),
        ),
      ];
    }
    final minutes = rule.field == SmartField.duration;
    return [
      SmartTextField(
        key: ValueKey(_key(part)),
        initial: value == null
            ? ''
            : _formatNumber(minutes ? value / 60 : value),
        width: 70,
        numeric: true,
        onChanged: (text) {
          final parsed = num.tryParse(text);
          onChanged(
            update(parsed == null ? null : (minutes ? parsed * 60 : parsed)),
          );
        },
      ),
      if (minutes) const Text('min'),
    ];
  }

  List<Widget> _recentWindow() {
    if (rule.field != SmartField.recentPlays) return const [];
    return [const Text('times in the last'), ..._period()];
  }

  List<Widget> _period() {
    final period = rule.period ?? RulePeriod.month;
    return [
      SmartTextField(
        key: ValueKey(_key('period')),
        initial: '${period.amount}',
        width: 56,
        numeric: true,
        onChanged: (text) => onChanged(
          rule.copyWith(
            period: () => RulePeriod(int.tryParse(text) ?? 0, period.unit),
          ),
        ),
      ),
      SmartSelect<PeriodUnit>(
        value: period.unit,
        values: PeriodUnit.values,
        label: periodUnitLabel,
        onChanged: (unit) => onChanged(
          rule.copyWith(period: () => RulePeriod(period.amount, unit)),
        ),
      ),
    ];
  }
}

class SmartGroupBox extends StatelessWidget {
  const SmartGroupBox({
    required this.group,
    required this.fields,
    required this.searchFor,
    required this.onChanged,
    required this.onRemove,
    required this.keyPrefix,
    super.key,
  });

  final RuleGroup group;
  final List<SmartField> fields;
  final RefSearchFor searchFor;
  final ValueChanged<RuleGroup> onChanged;
  final VoidCallback onRemove;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    final rules = group.children.whereType<SmartRule>().toList();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 4, 4, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.muted.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SmartMatchLine(
                  match: group.match,
                  suffix: 'of',
                  onChanged: (match) => onChanged(group.copyWith(match: match)),
                ),
              ),
              SmartRemoveButton(tooltip: 'Remove group', onPressed: onRemove),
            ],
          ),
          for (final (index, rule) in rules.indexed)
            SmartRuleRow(
              key: ValueKey('$keyPrefix-$index'),
              keyPrefix: '$keyPrefix-$index',
              rule: rule,
              fields: fields,
              searchFor: searchFor,
              onChanged: (next) => onChanged(
                group.copyWith(children: [...rules]..[index] = next),
              ),
              onRemove: () => onChanged(
                group.copyWith(children: [...rules]..removeAt(index)),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: SmartAddButton(
              label: 'Rule',
              onPressed: () => onChanged(
                group.copyWith(
                  children: [...rules, SmartRule.initial(SmartField.genre)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SmartMatchLine extends StatelessWidget {
  const SmartMatchLine({
    required this.match,
    required this.onChanged,
    this.suffix = 'of these rules',
    super.key,
  });

  final RuleMatch match;
  final ValueChanged<RuleMatch> onChanged;
  final String suffix;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Text('Match'),
      SmartSelect<RuleMatch>(
        value: match,
        values: RuleMatch.values,
        label: (match) => match == RuleMatch.all ? 'all' : 'any',
        onChanged: onChanged,
      ),
      Text(suffix),
    ],
  );
}

class _RefChips extends StatelessWidget {
  const _RefChips({
    required this.refs,
    required this.onChanged,
    required this.onAdd,
  });

  final List<RuleRef> refs;
  final ValueChanged<List<RuleRef>> onChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final ref in refs)
        InputChip(
          label: Text(ref.name),
          labelStyle: AppChip.labelStyle(context, selected: false),
          shape: AppChip.shape,
          backgroundColor: AppChip.color(context, selected: false),
          deleteIconColor: AppChip.labelColor(context, selected: false),
          onDeleted: () => onChanged([
            for (final r in refs)
              if (r != ref) r,
          ]),
        ),
      AppChip(
        avatar: const Icon(Icons.add, size: 16),
        label: Text(refs.isEmpty ? 'Choose' : 'More'),
        onPressed: onAdd,
      ),
    ],
  );
}

final ButtonStyle smartCompactButton = IconButton.styleFrom(
  visualDensity: VisualDensity.compact,
);

class SmartAddButton extends StatelessWidget {
  const SmartAddButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: ModalFormActions.buttonStyle(context),
    onPressed: onPressed,
    icon: const Icon(Icons.add, size: 18),
    label: Text(label),
  );
}

class SmartRemoveButton extends StatelessWidget {
  const SmartRemoveButton({
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => HoverIconButton(
    tooltip: tooltip,
    iconSize: 18,
    style: smartCompactButton,
    icon: const Icon(Icons.close),
    onPressed: onPressed,
  );
}

class SmartTextField extends StatefulWidget {
  const SmartTextField({
    required this.initial,
    required this.width,
    required this.onChanged,
    this.numeric = false,
    this.whole = false,
    super.key,
  });

  final String initial;
  final double width;
  final bool numeric;
  final bool whole;
  final ValueChanged<String> onChanged;

  @override
  State<SmartTextField> createState() => _SmartTextFieldState();
}

class _SmartTextFieldState extends State<SmartTextField> {
  late final _controller = TextEditingController(text: widget.initial);
  final _focus = FocusNode();

  @override
  void didUpdateWidget(SmartTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && _controller.text != widget.initial) {
      _controller.text = widget.initial;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: LabeledTextField(
      dense: true,
      controller: _controller,
      focusNode: _focus,
      onChanged: widget.onChanged,
      keyboardType: !widget.numeric
          ? TextInputType.text
          : widget.whole
          ? TextInputType.number
          : const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: !widget.numeric
          ? null
          : widget.whole
          ? [FilteringTextInputFormatter.digitsOnly]
          : [FilteringTextInputFormatter.allow(RegExp('[0-9.]'))],
    ),
  );
}

String _formatNumber(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';

class SmartSelect<T> extends StatelessWidget {
  const SmartSelect({
    required this.value,
    required this.values,
    required this.label,
    required this.onChanged,
    super.key,
  });

  final T value;
  final List<T> values;
  final String Function(T value) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    return AppDropdown<T>(
      value: value,
      width: 120,
      entries: [
        for (final option in values)
          AppDropdownEntry(value: option, label: label(option)),
      ],
      onChanged: (next) {
        if (next != value) onChanged(next);
      },
      buttonBuilder: (opened) => Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 2, 6),
        decoration: BoxDecoration(
          color: colors.field,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: opened
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label(value),
              style: const TextStyle(
                fontSize: 14,
                height: 1.2,
                color: AppColors.onFieldFill,
              ),
            ),
            const Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: AppColors.onFieldFill,
            ),
          ],
        ),
      ),
    );
  }
}

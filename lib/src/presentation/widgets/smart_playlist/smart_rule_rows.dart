import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/widgets/app_chip.dart';
import 'package:jplayer/src/presentation/widgets/app_dropdown.dart';
import 'package:jplayer/src/presentation/widgets/app_text_input.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_ref_picker.dart';

typedef RefSearchFor = RefSearch Function(SmartField field);

class SmartRuleRow extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.from(context);
    final linked = ref.watch(linkSignedInProvider);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
      decoration: BoxDecoration(
        color: colors.tint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: rule.isValid
              ? Colors.transparent
              : Theme.of(context).colorScheme.error.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SmartSelect<SmartField>(
                  value: _shownField,
                  values: _withCurrent(_fieldChoices, _shownField),
                  label: (field) => smartFieldLabel(field, linked: linked),
                  onChanged: (field) => onChanged(SmartRule.initial(field)),
                ),
                if (_ratingTargets case final targets?)
                  SmartSelect<SmartField>(
                    value: rule.field,
                    values: targets,
                    label: ratingOfLabel,
                    onChanged: _rateOf,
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
          SmartRemoveButton(
            tooltip: S.of(context).removeRule,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }

  bool get _isRating => ratingFields.contains(rule.field);

  SmartField get _shownField => _isRating ? SmartField.rating : rule.field;

  List<SmartField> get _fieldChoices => [
    for (final field in fields)
      if (field == SmartField.rating || !ratingFields.contains(field)) field,
  ];

  List<SmartField>? get _ratingTargets {
    if (!_isRating) return null;
    final targets = _withCurrent(
      [
        for (final field in ratingFields)
          if (fields.contains(field)) field,
      ],
      rule.field,
    );
    return targets.length > 1 ? targets : null;
  }

  List<SmartField> _withCurrent(List<SmartField> values, SmartField current) =>
      values.contains(current) ? values : [...values, current];

  void _rateOf(SmartField field) => onChanged(
    SmartRule(
      field: field,
      operator: rule.operator,
      number: rule.number,
      upper: rule.upper,
    ),
  );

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
          Text(S.current.smartBetweenAnd),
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
    if (_isRating) {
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
        numeric: true,
        onChanged: (text) {
          final parsed = num.tryParse(text);
          onChanged(
            update(parsed == null ? null : (minutes ? parsed * 60 : parsed)),
          );
        },
      ),
      if (minutes) Text(S.current.smartMinutesUnit),
    ];
  }

  List<Widget> _recentWindow() {
    if (rule.field != SmartField.recentPlays) return const [];
    return [Text(S.current.smartTimesInTheLast), ..._period()];
  }

  List<Widget> _period() {
    final period = rule.period ?? RulePeriod.month;
    return [
      SmartTextField(
        key: ValueKey(_key('period')),
        initial: '${period.amount}',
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
                  suffix: S.of(context).smartOfGroup,
                  onChanged: (match) => onChanged(group.copyWith(match: match)),
                ),
              ),
              SmartRemoveButton(
                tooltip: S.of(context).removeGroup,
                onPressed: onRemove,
              ),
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
              label: S.of(context).smartAddRule,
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
    this.suffix,
    super.key,
  });

  final RuleMatch match;
  final ValueChanged<RuleMatch> onChanged;
  final String? suffix;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(S.of(context).smartMatchPrefix),
      SmartSelect<RuleMatch>(
        value: match,
        values: RuleMatch.values,
        label: (match) => match == RuleMatch.all
            ? S.of(context).smartMatchAll
            : S.of(context).smartMatchAny,
        onChanged: onChanged,
      ),
      Text(suffix ?? S.of(context).smartOfTheseRules),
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
          mouseCursor: SystemMouseCursors.click,
          labelStyle: AppChip.labelStyle(context, selected: false),
          shape: AppChip.shape,
          backgroundColor: AppChip.color(context, selected: false),
          deleteIconColor: AppChip.labelColor(context, selected: false),
          onDeleted: () => onChanged([
            for (final r in refs)
              if (r != ref) r,
          ]),
        ),
      if (refs.isEmpty)
        AppChip(
          avatar: const Icon(Icons.add, size: 16),
          label: Text(S.of(context).choose),
          onPressed: onAdd,
        )
      else
        SizedBox.square(
          dimension: AppChip.height(context),
          child: Material(
            color: AppChip.color(context, selected: false),
            shape: AppChip.shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              mouseCursor: SystemMouseCursors.click,
              onTap: onAdd,
              child: Icon(
                Icons.add,
                size: 18,
                color: AppChip.labelColor(context, selected: false),
              ),
            ),
          ),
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
    style: IconButton.styleFrom(
      minimumSize: const Size.square(32),
      fixedSize: const Size.square(32),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: const Icon(Icons.close),
    onPressed: onPressed,
  );
}

class SmartTextField extends StatefulWidget {
  const SmartTextField({
    required this.initial,
    required this.onChanged,
    this.width = 180,
    this.numeric = false,
    this.whole = false,
    this.invalid = false,
    super.key,
  });

  final String initial;
  final double width;
  final bool numeric;
  final bool whole;
  final bool invalid;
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
  Widget build(BuildContext context) => widget.numeric
      ? InlineNumberInput(
          controller: _controller,
          focusNode: _focus,
          onChanged: widget.onChanged,
          decimal: !widget.whole,
          invalid: widget.invalid,
        )
      : SizedBox(
          width: widget.width,
          child: AppTextInput(
            controller: _controller,
            focusNode: _focus,
            onChanged: widget.onChanged,
            invalid: widget.invalid,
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
      buttonBuilder: (opened) {
        final color = opened ? colors.primary : colors.text;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label(value),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.2,
                  color: color,
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.dotted,
                  decorationColor: opened ? colors.primary : colors.muted,
                ),
              ),
              Icon(Icons.arrow_drop_down, size: 18, color: color),
            ],
          ),
        );
      },
    );
  }
}

class SmartChoiceChip extends StatelessWidget {
  const SmartChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.field,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final Widget? field;

  @override
  Widget build(BuildContext context) => Material(
    color: AppChip.color(context, selected: selected),
    shape: AppChip.shape,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      mouseCursor: selected ? MouseCursor.defer : SystemMouseCursors.click,
      onTap: selected ? null : onSelected,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.centerLeft,
        child: Container(
          height: 34,
          padding: EdgeInsets.fromLTRB(
            12,
            0,
            selected && field != null ? 3 : 12,
            0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppChip.labelStyle(context, selected: selected),
              ),
              if (selected && field != null) ...[
                const SizedBox(width: 8),
                field!,
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class SmartChipField extends StatefulWidget {
  const SmartChipField({
    required this.initial,
    required this.onChanged,
    this.invalid = false,
    this.autofocus = false,
    super.key,
  });

  final String initial;
  final ValueChanged<String> onChanged;
  final bool invalid;
  final bool autofocus;

  @override
  State<SmartChipField> createState() => _SmartChipFieldState();
}

class _SmartChipFieldState extends State<SmartChipField> {
  late final _controller = TextEditingController(text: widget.initial);
  final _focus = FocusNode();

  @override
  void didUpdateWidget(SmartChipField oldWidget) {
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
    width: 56,
    child: AppTextInput(
      controller: _controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      invalid: widget.invalid,
      height: 28,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    ),
  );
}

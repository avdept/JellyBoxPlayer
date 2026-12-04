import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';

class AppTextInput extends StatelessWidget {
  const AppTextInput({
    this.controller,
    this.focusNode,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.hint,
    this.autofocus = false,
    this.invalid = false,
    this.height = 34,
    this.fontSize = 14,
    this.textAlign = TextAlign.start,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? hint;
  final bool autofocus;
  final bool invalid;
  final double height;
  final double fontSize;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    final error = Theme.of(context).colorScheme.error;
    OutlineInputBorder border(Color? color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: color == null ? BorderSide.none : BorderSide(color: color),
    );
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(visualDensity: VisualDensity.standard),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        autofocus: autofocus,
        textAlign: textAlign,
        textAlignVertical: TextAlignVertical.center,
        cursorColor: colors.primary,
        style: TextStyle(fontSize: fontSize, height: 1.2, color: colors.text),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: colors.chip,
          hoverColor: colors.text.withValues(alpha: 0.04),
          constraints: BoxConstraints.tightFor(height: height),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: (height - fontSize * 1.2) / 2,
          ),
          hintText: hint,
          hintStyle: TextStyle(fontSize: fontSize, color: colors.secondaryText),
          border: border(invalid ? error : null),
          enabledBorder: border(invalid ? error : null),
          focusedBorder: border(invalid ? error : colors.primary),
        ),
      ),
    );
  }
}

class InlineNumberInput extends StatelessWidget {
  const InlineNumberInput({
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.decimal = false,
    this.autofocus = false,
    this.invalid = false,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final bool decimal;
  final bool autofocus;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.from(context);
    final error = Theme.of(context).colorScheme.error;
    final style = TextStyle(
      fontSize: 14,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: invalid ? error : colors.text,
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
      decorationColor: invalid ? error : colors.muted,
    );
    return IntrinsicWidth(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 18),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          autofocus: autofocus,
          textAlign: TextAlign.center,
          cursorColor: colors.primary,
          style: style,
          keyboardType: decimal
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.number,
          inputFormatters: [
            if (decimal)
              FilteringTextInputFormatter.allow(RegExp('[0-9.]'))
            else
              FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration.collapsed(
            hintText: '–',
            hintStyle: style,
          ),
        ),
      ),
    );
  }
}

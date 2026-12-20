import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';

enum SignInMethod {
  password,
  apiKey,
  quickConnect;

  String get label => switch (this) {
    password => S.current.password,
    apiKey => S.current.apiKey,
    quickConnect => 'Quick Connect',
  };
}

class SignInMethodSelector extends StatelessWidget {
  const SignInMethodSelector({
    required this.methods,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final List<SignInMethod> methods;
  final SignInMethod selected;
  final ValueChanged<SignInMethod> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (final method in methods) Expanded(child: _choice(context, method)),
    ],
  );

  Widget _choice(BuildContext context, SignInMethod method) {
    final isSelected = method == selected;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return Material(
      color: isSelected ? AppColors.from(context).field : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        mouseCursor: WidgetStateMouseCursor.clickable,
        onTap: isSelected ? null : () => onSelect(method),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : onPrimary.withValues(alpha: 0.38),
            ),
          ),
          child: Text(
            method.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.inter,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isSelected ? AppColors.onFieldFill : onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

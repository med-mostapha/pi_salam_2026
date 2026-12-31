import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';

/// A text field with its label above it.
class SalamTextField extends StatelessWidget {
  const SalamTextField({
    required this.label,
    this.controller,
    this.hint,
    this.error,
    this.onChanged,
    this.keyboardType,
    this.maxLines = 1,
    this.isNumber = false,
    this.prefix,
    this.formatters,
    this.autofillHint,
    this.onSubmitted,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// What is wrong with the text, or null when it is fine.
  final String? error;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final int maxLines;

  /// Keeps the content from left to right, as numbers are in Arabic too.
  final bool isNumber;

  /// Stays in front of the text, such as a country code.
  final String? prefix;
  final List<TextInputFormatter>? formatters;

  /// One of [AutofillHints].
  final String? autofillHint;

  /// The button of the keyboard. The keyboard stays open.
  final VoidCallback? onSubmitted;
  final bool readOnly;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final errorLine = _errorLine(error);

    return _Labelled(
      label: label,
      child: Semantics(
        label: label,
        child: Directionality(
          textDirection: isNumber ? TextDirection.ltr : direction,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            readOnly: readOnly,
            onChanged: onChanged,
            onEditingComplete: onSubmitted,
            keyboardType: keyboardType,
            inputFormatters: formatters,
            autofillHints: autofillHint == null ? null : [autofillHint!],
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: prefix == null ? null : _Prefix(prefix!),
              error: errorLine == null
                  ? null
                  : Directionality(textDirection: direction, child: errorLine),
            ),
          ),
        ),
      ),
    );
  }
}

class _Prefix extends StatelessWidget {
  const _Prefix(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSpacing.space16,
      end: AppSpacing.space8,
    ),
    child: Center(
      widthFactor: 1,
      child: Text(text, style: Theme.of(context).textTheme.body),
    ),
  );
}

/// A field that opens a choice instead of the keyboard.
class SalamSelectField extends StatefulWidget {
  const SalamSelectField({
    required this.label,
    required this.onTap,
    this.value,
    this.hint,
    this.error,
    super.key,
  });

  final String label;
  final VoidCallback onTap;

  /// The current choice, or null when nothing is chosen yet.
  final String? value;
  final String? hint;
  final String? error;

  @override
  State<SalamSelectField> createState() => _SalamSelectFieldState();
}

class _SalamSelectFieldState extends State<SalamSelectField> {
  var _isFocused = false;
  var _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final value = widget.value;

    return _Labelled(
      label: widget.label,
      child: Semantics(
        button: true,
        label: widget.label,
        child: InkWell(
          borderRadius: AppRadius.field,
          onTap: widget.onTap,
          onFocusChange: (isFocused) => setState(() => _isFocused = isFocused),
          onHighlightChanged: (isPressed) =>
              setState(() => _isPressed = isPressed),
          child: InputDecorator(
            isFocused: _isFocused,
            // The white field would hide the usual ripple, so a press changes
            // the color of the field itself.
            isHovering: _isPressed,
            isEmpty: value == null,
            decoration: InputDecoration(
              hintText: widget.hint,
              hoverColor: AppColors.divider,
              error: _errorLine(widget.error),
              suffixIcon: const Icon(
                Icons.expand_more,
                color: AppColors.asphalt,
              ),
            ),
            child: value == null ? null : Text(value),
          ),
        ),
      ),
    );
  }
}

/// Opens a sheet with one option per line. Gives the chosen one, or null.
Future<T?> showOptions<T extends Object>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  T? selected,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  // Covers the bottom bar too, so that no tab changes behind the sheet.
  useRootNavigator: true,
  useSafeArea: true,
  // Material leaves the bottom of the sheet to its content.
  builder: (context) => SafeArea(
    top: false,
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: AppSpacing.space24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space16,
            0,
            AppSpacing.space16,
            AppSpacing.space8,
          ),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.title),
          ),
        ),
        for (final MapEntry(key: option, value: name) in options.entries)
          ListTile(
            title: Text(name),
            selected: option == selected,
            trailing: option == selected ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, option),
          ),
      ],
    ),
  ),
);

class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.space8,
    children: [
      // The field itself already carries the label for screen readers.
      ExcludeSemantics(
        child: Text(
          label,
          style: Theme.of(context).textTheme.body
              .copyWith(color: AppColors.gray),
        ),
      ),
      child,
    ],
  );
}

Widget? _errorLine(String? error) => error == null
    ? null
    : Row(
        spacing: AppSpacing.space8,
        children: [
          const Icon(Icons.error_outline, color: AppColors.critical),
          Expanded(child: Text(error)),
        ],
      );

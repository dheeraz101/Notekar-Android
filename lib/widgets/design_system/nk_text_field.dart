import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/theme/app_tokens.dart';

/// Standardized Apple HIG text field for NoteKar.
class NkTextField extends StatelessWidget {
  const NkTextField({
    super.key,
    required this.p,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.textCapitalization = TextCapitalization.sentences,
  });

  final Palette p;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final int? maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final bool enabled;
  final bool readOnly;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final borderShape = OutlineInputBorder(
      borderRadius: NkTokens.radii.md,
      borderSide: BorderSide(
        color: p.border.withValues(alpha: NkTokens.borders.standard),
        width: NkTokens.borders.hairline,
      ),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: NkTokens.radii.md,
      borderSide: BorderSide(color: p.accent, width: 1.5),
    );

    final errorBorder = OutlineInputBorder(
      borderRadius: NkTokens.radii.md,
      borderSide: BorderSide(color: p.red, width: 1.5),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null && label!.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
            child: Text(
              label!,
              style: NkTokens.typography
                  .subheadline(p.text2)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
        TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          obscureText: obscureText,
          maxLines: maxLines,
          minLines: minLines,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofocus: autofocus,
          enabled: enabled,
          readOnly: readOnly,
          textCapitalization: textCapitalization,
          style: NkTokens.typography.body(p.text),
          cursorColor: p.accent,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: NkTokens.typography.body(p.text3),
            errorText: errorText,
            errorStyle: NkTokens.typography.caption(p.red),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: p.surface2.withValues(alpha: 0.72),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 14.0,
            ),
            border: borderShape,
            enabledBorder: borderShape,
            focusedBorder: focusedBorder,
            errorBorder: errorBorder,
            focusedErrorBorder: errorBorder,
          ),
        ),
      ],
    );
  }
}

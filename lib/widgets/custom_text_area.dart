import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';

class CustomTextArea extends StatelessWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final bool enabled;
  final int minLines;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const CustomTextArea({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.enabled = true,
    this.minLines = 3,
    this.maxLines = 10,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextInput(
      padding: .zero,
      label: label,
      hint: hint,
      controller: controller,
      enabled: enabled,
      minLines: minLines,
      maxLines: maxLines,
      onChanged: onChanged,
      // Ensure vertical alignment for text area
      textAlign: TextAlign.start,
      // We can add specific styling here if needed, but CustomTextInput defaults should work.
    );
  }
}

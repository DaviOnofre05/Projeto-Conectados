import 'package:flutter/material.dart';

class CustomSelectorInput extends StatelessWidget {
  const CustomSelectorInput({
    super.key,
    required this.items,
    this.borderRadius,
    this.underline,
    this.padding,
    required this.value,
    this.hint,
    this.isExpanded,
    this.enabled = true,
    required this.onChanged,
  });

  final BorderRadius? borderRadius;
  final Widget? underline;
  final EdgeInsets? padding;
  final String? value;
  final Widget? hint;
  final bool? isExpanded;
  final List<DropdownMenuItem<String>> items;
  final bool enabled;
  final Function(String?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: SizedBox(
        height: 50,
        child: DropdownButton<String>(
          borderRadius: borderRadius,
          underline: underline,
          padding: padding,
          value: value,
          hint: hint,
          isExpanded: isExpanded ?? false,
          items: items,
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}

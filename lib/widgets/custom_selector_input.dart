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
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 32),
      child: SizedBox(
        height: 50,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: borderRadius ?? .all(Radius.circular(8)),
            border: Border.all(color: Colors.grey.shade400, width: 1),
          ),
          child: DropdownButton<String>(
            borderRadius: borderRadius ?? .all(Radius.circular(8)),
            underline: underline,
            padding: .symmetric(horizontal: 8),
            value: value,
            hint: hint,
            isExpanded: isExpanded ?? false,
            items: items,
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ),
    );
  }
}

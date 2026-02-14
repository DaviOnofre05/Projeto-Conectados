import 'package:flutter/material.dart';

class CustomSwitchInput extends StatelessWidget {
  const CustomSwitchInput({
    super.key,
    this.enabled = true,
    this.trueLabel,
    this.falseLabel,
    this.padding,
    this.toolTip,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final String? trueLabel;
  final String? falseLabel;
  final bool enabled;
  final Function(bool) onChanged;
  final EdgeInsets? padding;
  final String? toolTip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const .symmetric(horizontal: 32),
      child: Row(
        children: [
          Text(
            value ? trueLabel ?? "Ativo" : falseLabel ?? "Inativo",
            style: const TextStyle(fontSize: 16),
          ),
          Tooltip(
            message: toolTip ?? "",
            child: Switch(value: value, onChanged: enabled ? onChanged : null),
          ),
        ],
      ),
    );
  }
}

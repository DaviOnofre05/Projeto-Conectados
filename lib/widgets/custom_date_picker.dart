import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomDatePicker extends StatelessWidget {
  final String? hint;
  final String? label;
  final ValueChanged<String>? onFieldSubmitted;
  final EdgeInsetsGeometry? padding;
  final bool required;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final bool autofocus;
  final bool readOnly;
  final bool enabled;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final String? suffixText;
  final TextAlign textAlign;
  final FormFieldValidator<String>? validator;
  final DateTime? firstDate;
  final DateTime? lastDate;

  late final TextEditingController controller;

  CustomDatePicker({
    super.key,
    this.hint,
    this.label,
    this.onFieldSubmitted,
    this.padding,
    required this.required,
    required this.keyboardType,
    required this.textCapitalization,
    required this.textInputAction,
    required this.autofocus,
    required this.readOnly,
    required this.enabled,
    this.maxLength,
    this.onChanged,
    this.suffixText,
    required this.textAlign,
    this.validator,
    this.firstDate,
    this.lastDate,
    required this.controller,
  });

  DateTime? str2Date(String? date) {
    if (date?.isEmpty ?? true) return;
    final DateFormat dateFormat = DateFormat("dd/MM/yyyy");
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextInput(
      hint: hint,
      label: label,
      onFieldSubmitted: onFieldSubmitted,
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      required: required,
      padding: padding,
      autofocus: autofocus,
      readOnly: readOnly,
      icon: readOnly
          ? null
          : Focus(
        // Impede foco no botão (via teclado, foco somente no textinput)
        canRequestFocus: false,
        descendantsAreFocusable: false,
        child: IconButton(
          icon: const Icon(Icons.calendar_today),
          splashRadius: 24,
          onPressed: () async {
            DateTime? oldDate = str2Date(controller.text);
            var newDate = await showDatePicker(
              context: context,
              initialDate: oldDate ?? DateTime.now(),
              firstDate: firstDate ?? DateTime(1900),
              lastDate: lastDate ?? DateTime(2100),
            );
            if (newDate != null) {
              reformat(newDate);
            }
          },
        ),
      ),
      maxLength: maxLength,
      onChanged: onChanged,
      enabled: enabled,
      suffixText: suffixText,
      textAlign: textAlign,
      validator: validator ??
              (value) {
            if (!enabled) return null; // Componente desabilitado não faz validação
            if (!required && (value == null || value.isEmpty)) return null;
            if (str2Date(value) == null) return "Inválido";
            return null;
          },
    );
  }
}

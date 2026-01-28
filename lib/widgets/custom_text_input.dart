import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextInput extends StatelessWidget {
  final String? hint;
  final String? label;
  final FocusNode? focusNode;
  final ValueChanged<String>? onFieldSubmitted;
  final TextEditingController? controller;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? contentPadding;
  final bool required;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextCapitalization? textCapitalization;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final String? initialValue;
  final bool readOnly;
  final bool enabled;
  final Widget? icon;
  final Widget? prefix;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final String? suffixText;
  final String? prefixText;
  final TextAlign? textAlign;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final int? minLines;
  final int? maxLines;
  final bool hasBorder;
  final OutlineInputBorder? enabledBorder;
  final OutlineInputBorder? focusedBorder;
  final OutlineInputBorder? errorBorder;
  final OutlineInputBorder? focusedErrorBorder;
  final TextStyle? labelStyle;
  final TextStyle? floatingLabelStyle;
  final TextStyle? style;
  final Color? cursorColor;

  const CustomTextInput({
    super.key,
    this.hint,
    this.label,
    this.onFieldSubmitted,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textCapitalization,
    this.textInputAction,
    this.required = true,
    this.obscureText = false,
    this.padding,
    this.autofocus = false,
    this.initialValue,
    this.readOnly = false,
    this.icon,
    this.prefix,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.enabled = true,
    this.suffixText,
    this.prefixText,
    this.textAlign,
    this.validator,
    this.onSaved,
    this.minLines,
    this.maxLines,
    this.contentPadding,
    this.hasBorder = true,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.labelStyle,
    this.floatingLabelStyle,
    this.style,
    this.cursorColor,
  });

  List<TextInputFormatter>? defaultInputFormatters() {
    return null;
  }

  String? _internalValidator(String? value) {
    if (!enabled) return null; // Componente desabilitado não faz validação
    return defaultValidator(value);
  }

  String? defaultValidator(String? value) {
    if (!enabled) return null; // Componente desabilitado não faz validação
    if (required && (value == null || value.isEmpty)) return "Obrigatório";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? .symmetric(horizontal: 32, vertical: 8),
      child: TextFormField(
        style: style ?? const TextStyle(color: Colors.black),
        controller: controller,
        initialValue: initialValue,
        focusNode: focusNode,
        readOnly: readOnly,
        enabled: enabled,
        maxLength: maxLength,
        inputFormatters: inputFormatters ?? defaultInputFormatters(),
        onChanged: onChanged,
        textAlign: textAlign ?? TextAlign.start,
        obscureText: obscureText,
        cursorColor: cursorColor ?? Colors.black,
        decoration: InputDecoration(
          labelText: label,
          labelStyle:
              labelStyle ??
              TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
          floatingLabelStyle:
              floatingLabelStyle ?? const TextStyle(color: Colors.black),
          hintText: hint,
          contentPadding: contentPadding,
          prefix: prefix,
          suffixIcon: icon,
          suffixText: suffixText,
          prefixText: prefixText,
          enabledBorder:
              enabledBorder ??
              OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade400, width: 1.0),
                borderRadius: BorderRadius.circular(8.0),
              ),
          focusedBorder:
              focusedBorder ??
              OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.grey, width: 2.0),
                borderRadius: BorderRadius.circular(8.0),
              ),
          errorBorder:
              errorBorder ??
              OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.red, width: 1.0),
                borderRadius: BorderRadius.circular(8.0),
              ),
          focusedErrorBorder:
              focusedErrorBorder ??
              OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.red, width: 2.0),
                borderRadius: BorderRadius.circular(8.0),
              ),
        ),
        autofocus: autofocus,
        autovalidateMode: validator != null
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization ?? TextCapitalization.none,
        textInputAction: textInputAction ?? TextInputAction.next,
        onSaved: onSaved,
        validator: validator ?? _internalValidator,
        onFieldSubmitted: onFieldSubmitted,
        minLines: minLines ?? 1,
        // Padrão é 1 se não informado (para não expandir no enter)
        maxLines: max(minLines ?? 1, maxLines ?? 1),
      ),
    );
  }
}

class LowerCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var loText = newValue.text.toLowerCase();
    var loNewValue = newValue.copyWith(text: loText);
    return loNewValue;
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var loText = newValue.text.toUpperCase();
    var loNewValue = newValue.copyWith(text: loText);
    return loNewValue;
  }
}

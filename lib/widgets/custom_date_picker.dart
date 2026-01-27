import 'package:app_conectados/util/format_things.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';

class CustomDatePicker extends StatefulWidget {
  // ... (todas as suas propriedades permanecem as mesmas)
  final String? hint;
  final String? label;
  final ValueChanged<String>? onFieldSubmitted;
  final EdgeInsetsGeometry? padding;
  final bool required;
  final bool autofocus;
  final bool readOnly;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final String? suffixText;
  final TextAlign textAlign;
  final FormFieldValidator<String>? validator;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final TextEditingController controller;
  final Color? cursorColor;

  const CustomDatePicker({
    super.key,
    this.hint,
    this.label,
    this.onFieldSubmitted,
    this.padding,
    this.required = false,
    this.autofocus = false,
    this.readOnly = false,
    this.enabled = true,
    this.onChanged,
    this.suffixText,
    this.textAlign = TextAlign.start,
    this.validator,
    this.firstDate,
    this.lastDate,
    required this.controller,
    this.cursorColor,
  });

  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      final date = str2Date(widget.controller.text);
      if (date != null) {
        _formatAndSetDate(date);
      }
    }
  }

  void _formatAndSetDate(DateTime date) {
    final formattedDate = formatDate(date, "dd/MM/yyyy");
    if (widget.controller.text != formattedDate) {
      widget.controller.text = formattedDate;
      widget.onChanged?.call(widget.controller.text);
    }
  }

  Widget? _buildCalendarIcon() {
    if (widget.readOnly) return null;
    return IconButton(
      icon: const Icon(Icons.calendar_today),
      onPressed: () async {
        FocusScope.of(context).unfocus();
        final initialDate = str2Date(widget.controller.text);
        final newDate = await showDatePicker(
          context: context,
          initialDate: initialDate ?? DateTime.now(),
          firstDate: widget.firstDate ?? DateTime(1900),
          lastDate: widget.lastDate ?? DateTime(2100),
        );
        if (newDate != null) {
          _formatAndSetDate(newDate);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextInput(
      cursorColor: widget.cursorColor,
      focusNode: _focusNode,
      controller: widget.controller,
      label: widget.label,
      hint: widget.hint,
      padding: widget.padding,
      required: widget.required,
      autofocus: widget.autofocus,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      onChanged: widget.onChanged,
      suffixText: widget.suffixText,
      textAlign: widget.textAlign,
      onFieldSubmitted: widget.onFieldSubmitted,
      keyboardType: TextInputType.number,
      maxLength: 10,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        createDateInputFormatter(),
      ],
      icon: _buildCalendarIcon(),
      validator:
          widget.validator ??
          (value) {
            if (!widget.enabled) return null;
            if (!widget.required && (value == null || value.isEmpty)) {
              return null;
            }
            if (str2Date(value) == null) return "Data inválida";
            return null;
          },
    );
  }
}

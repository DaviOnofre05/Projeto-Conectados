import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

String getValueOrDefault(String? text, {String onError = ""}) {
  if (text?.isNotEmpty ?? false) return text!;
  if (onError.isNotEmpty) return onError;
  return "";
}

DateTime? str2Date(
  String? date, {
  String format = "dd/MM/yyyy",
  DateTime? onError,
}) {
  if (date == null || date.trim().isEmpty) {
    return onError;
  }
  DateTime? result = DateFormat(format).tryParse(date);
  result ??= DateTime.tryParse(date);
  return result ?? onError;
}

String formatDate(DateTime? date, [String format = "dd/MM/yyyy HH:mm:ss"]) {
  if (date == null) return '';
  final formatter = DateFormat(format);
  return formatter.format(date);
}

String? reformatDate(String? date, [String format = "dd/MM/yyyy"]) {
  final dateTime = str2Date(date);
  if (dateTime != null) {
    return formatDate(dateTime, format);
  }
  return null;
}

String? cleanNumber(String? dirtNumber) {
  if (dirtNumber == null) return null;
  const stripRegex = r'[^\d]';
  RegExp regExp = RegExp(stripRegex);
  return dirtNumber.replaceAll(regExp, "");
}

TextInputFormatter createDateInputFormatter() {
  return TextInputFormatter.withFunction((oldValue, newValue) {
    String digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 8) {
      digitsOnly = digitsOnly.substring(0, 8);
    }

    String formattedText = '';
    if (digitsOnly.length > 4) {
      formattedText =
          '${digitsOnly.substring(0, 2)}/${digitsOnly.substring(2, 4)}/${digitsOnly.substring(4)}';
    } else if (digitsOnly.length > 2) {
      formattedText =
          '${digitsOnly.substring(0, 2)}/${digitsOnly.substring(2)}';
    } else {
      formattedText = digitsOnly;
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  });
}

extension StringExtensions on String? {
  bool isNullOrEmpty() {
    return this == null || this!.isEmpty;
  }
}

String formatDateToBD(String? dateString, {String? onError}) {
  if (dateString == null) {
    return onError ?? '';
  }
  DateTime date = str2Date(dateString)!;

  final hoursNow = "${date.hour}:${date.minute}:${date.second}";

  final utcDate = date.toUtc();

  final formatter = DateFormat('yyyy-MM-dd $hoursNow');

  return '${formatter.format(utcDate)}+00';
}

Color hexToColor(String hexString) {
  if (hexString.isEmpty) return Colors.transparent;
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
  buffer.write(hexString.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

String colorToHex(Color color) {
  final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
  final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
  final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');

  return '#$r$g$b'.toUpperCase();
}

extension ColorExtension on Color {
  Color darken([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);

    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));

    return hslDark.toColor();
  }
}

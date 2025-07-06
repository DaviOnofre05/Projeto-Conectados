String getValueOrDefault(String? text, {String onError = ""}) {
  if (text?.isNotEmpty ?? false) return text!;
  if (onError.isNotEmpty) return onError;
  return "";
}

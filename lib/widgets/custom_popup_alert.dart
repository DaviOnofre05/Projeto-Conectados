import 'dart:async';

import 'package:flutter/material.dart';

class CustomPopupAlert {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  static BuildContext? getAlertContext() {
    var context = navigatorKey.currentContext;
    var state = navigatorKey.currentState;
    if (context != null && state != null && state.mounted) {
      // Somente tem contexto válido se state está montado
      return context;
    }
    return null;
  }

  static bool canShowAlert() => getAlertContext() != null;

  static Future<void> info(
    String message, {
    BuildContext? context,
    String? title,
    String? buttonLabel,
    Duration? timeout,
  }) async {
    context ??= getAlertContext();
    if (context == null) return;

    Timer? t;
    var result = await showDialog<void>(
      context: context,
      builder: (BuildContext buildContext) {
        if (timeout != null) {
          t = Timer(timeout, () {
            if (t?.isActive ?? false) {
              t?.cancel();
              t = null;
              Navigator.pop(buildContext);
            }
          });
        }
        return AlertDialog(
          title: title == null ? null : Text(title),
          content: Text(message),
          actions: [
            TextButton(
              autofocus: true,
              child: Text(buttonLabel ?? "OK"),
              onPressed: () {
                t?.cancel();
                t = null;
                Navigator.pop(buildContext);
              },
            ),
          ],
        );
      },
    );
    t?.cancel();
    t = null;
    // HardwareKeyboard.instance.removeHandler(keyHandler);
    return result;
  }

  static void snackBar(
    String message, {
    Color? backgroundColor,
    BuildContext? context,
    IconData? icon,
    int duration = 3000,
  }) {
    context ??= getAlertContext();
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: backgroundColor,
        content: icon == null
            ? Text(message)
            : Row(
                children: <Widget>[
                  Icon(
                    icon, //?? Icons.check,
                    color:
                        Theme.of(
                          context,
                        ).snackBarTheme.contentTextStyle?.color ??
                        Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(message)),
                ],
              ),
        duration: Duration(milliseconds: duration),
      ),
    );
  }

  static Future<bool> yesOrNo({
    required BuildContext context,
    required String title,
    required String content,
    String confirmButtonText = 'Confirmar',
    String cancelButtonText = 'Cancelar',
    bool isDestructive = false,
  }) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        actionsAlignment: MainAxisAlignment.spaceBetween,
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelButtonText),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              confirmButtonText,
              style: TextStyle(color: isDestructive ? Colors.red : null),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

}

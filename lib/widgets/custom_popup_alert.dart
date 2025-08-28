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
}

import 'package:flutter/material.dart';

/// Shows short confirmation messages from anywhere, including controllers.
///
/// [messengerKey] is attached to the app's `MaterialApp`.
abstract final class Toast {
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static void show(String message) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    final iconColor = Theme.of(messenger.context).snackBarTheme.contentTextStyle?.color;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_rounded, size: 18, color: iconColor),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          duration: const Duration(milliseconds: 4500),
        ),
      );
  }
}

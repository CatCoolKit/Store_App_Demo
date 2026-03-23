import 'package:flutter/material.dart';

enum ToastType { success, error, warning, info }

abstract final class AppToast {
  static void showSuccess(BuildContext context, String message) {
    _show(context, message, ToastType.success);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message, ToastType.error);
  }

  static void showWarning(BuildContext context, String message) {
    _show(context, message, ToastType.warning);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message, ToastType.info);
  }

  static void _show(BuildContext context, String message, ToastType type) {
    final style = _styleOf(type);

    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.fixed,
          backgroundColor: style.backgroundColor,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              Icon(style.icon, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  static _ToastStyle _styleOf(ToastType type) {
    switch (type) {
      case ToastType.success:
        return const _ToastStyle(
          icon: Icons.check_circle_rounded,
          backgroundColor: Color(0xFF2E7D32),
        );
      case ToastType.error:
        return const _ToastStyle(
          icon: Icons.error_rounded,
          backgroundColor: Color(0xFFC62828),
        );
      case ToastType.warning:
        return const _ToastStyle(
          icon: Icons.warning_amber_rounded,
          backgroundColor: Color(0xFFEF6C00),
        );
      case ToastType.info:
        return const _ToastStyle(
          icon: Icons.info_rounded,
          backgroundColor: Color(0xFF1565C0),
        );
    }
  }
}

class _ToastStyle {
  const _ToastStyle({
    required this.icon,
    required this.backgroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
}

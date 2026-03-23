import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';

class SettingsLogoutButton extends StatelessWidget {
  const SettingsLogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F5F5),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(46),
          side: const BorderSide(color: Color(0xFFFFCDD2)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () {
          Navigator.pushNamedAndRemoveUntil(
            context,
            RouteNames.login,
            (route) => false,
          );
        },
        icon: const Icon(Icons.logout_rounded, color: Color(0xFFF44336)),
        label: const Text(
          'Đăng xuất',
          style: TextStyle(
            color: Color(0xFFF44336),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

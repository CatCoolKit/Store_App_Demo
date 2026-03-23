import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

abstract final class AddSupplierFieldDecorations {
  static InputDecoration outline({
    required String hintText,
    IconData? icon,
    bool requiredMark = false,
  }) {
    return InputDecoration(
      hintText: hintText,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      prefixIcon: icon == null
          ? null
          : Icon(icon, color: AppColors.primary.withValues(alpha: 0.9), size: 20),
      suffix: requiredMark
          ? const Text(
              '*',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
            )
          : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }
}

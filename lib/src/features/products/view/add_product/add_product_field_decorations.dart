import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

abstract final class AddProductFieldDecorations {
  static InputDecoration outline({
    String? hintText,
    String? labelText,
    String? suffixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      labelText: labelText,
      suffixText: suffixText,
      suffixStyle: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      floatingLabelBehavior: labelText != null
          ? FloatingLabelBehavior.auto
          : FloatingLabelBehavior.never,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
        borderSide: BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }
}

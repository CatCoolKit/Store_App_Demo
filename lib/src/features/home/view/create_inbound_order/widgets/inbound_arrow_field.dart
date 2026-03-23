import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class InboundArrowField extends StatelessWidget {
  const InboundArrowField({
    super.key,
    this.label,
    required this.hintText,
    required this.controller,
    required this.onArrowTap,
    this.readOnly = false,
  });

  final String? label;
  final String hintText;
  final TextEditingController controller;
  final VoidCallback onArrowTap;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final field = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            decoration: InputDecoration(
              hintText: hintText,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade400),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade400),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                borderSide: BorderSide(color: AppColors.primary, width: 1.4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: AppColors.brandBrown,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onArrowTap,
            borderRadius: BorderRadius.circular(8),
            child: const SizedBox(
              width: 46,
              height: 48,
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ],
    );

    if (label == null) {
      return field;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label!,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}

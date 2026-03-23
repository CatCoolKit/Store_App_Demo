import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class AddProductApplyTaxRow extends StatelessWidget {
  const AddProductApplyTaxRow({
    super.key,
    required this.applyTax,
    required this.onChanged,
  });

  final bool applyTax;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Áp dụng thuế',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Switch(
          value: applyTax,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.primary,
        ),
      ],
    );
  }
}

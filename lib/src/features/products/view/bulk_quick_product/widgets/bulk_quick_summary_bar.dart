import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class BulkQuickSummaryBar extends StatelessWidget {
  const BulkQuickSummaryBar({
    super.key,
    required this.addedCount,
    required this.selectedCount,
    required this.onDeleteSelected,
  });

  final int addedCount;
  final int selectedCount;
  final VoidCallback? onDeleteSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.surfaceMuted,
      child: Row(
        children: [
          Text(
            'Đã thêm $addedCount',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: onDeleteSelected,
            child: Text(
              'Xoá ($selectedCount)',
              style: TextStyle(
                color: selectedCount > 0
                    ? AppColors.accent
                    : Colors.grey.shade500,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

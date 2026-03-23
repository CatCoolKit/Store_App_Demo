import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
class BulkQuickBottomBar extends StatelessWidget {
  const BulkQuickBottomBar({
    super.key,
    required this.onAddTenRows,
    required this.onFinish,
  });

  final VoidCallback onAddTenRows;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onAddTenRows,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tạo thêm 10 dòng'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onFinish,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Hoàn tất'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

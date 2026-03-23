import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class AddProductSettingsToggles extends StatelessWidget {
  const AddProductSettingsToggles({
    super.key,
    required this.syncBranches,
    required this.initInventory,
    required this.combo,
    required this.onSyncBranches,
    required this.onInitInventory,
    required this.onCombo,
  });

  final bool syncBranches;
  final bool initInventory;
  final bool combo;
  final ValueChanged<bool> onSyncBranches;
  final ValueChanged<bool> onInitInventory;
  final ValueChanged<bool> onCombo;

  @override
  Widget build(BuildContext context) {
    Widget tile(String title, bool value, ValueChanged<bool> onChanged) {
      return Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.primary,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile(
          'Đồng bộ giá các chi nhánh',
          syncBranches,
          onSyncBranches,
        ),
        Divider(height: 1, color: Colors.grey.shade300),
        tile(
          'Khởi tạo kho hàng',
          initInventory,
          onInitInventory,
        ),
        Divider(height: 1, color: Colors.grey.shade300),
        tile(
          'Combo',
          combo,
          onCombo,
        ),
      ],
    );
  }
}

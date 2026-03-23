import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/bulk_quick_product_constants.dart';

class BulkQuickTableHeader extends StatelessWidget {
  const BulkQuickTableHeader({
    super.key,
    required this.rowCount,
    required this.selectedCount,
    required this.onSelectAllChanged,
  });

  final int rowCount;
  final int selectedCount;
  final ValueChanged<bool?> onSelectAllChanged;

  @override
  Widget build(BuildContext context) {
    TextStyle th() =>
        const TextStyle(fontWeight: FontWeight.w700, fontSize: 13);
    Widget star() => const Text(
          '*',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
        );

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 44,
            child: Center(
              child: Checkbox(
                tristate: true,
                activeColor: AppColors.primary,
                value: rowCount == 0
                    ? false
                    : (selectedCount == rowCount
                        ? true
                        : (selectedCount == 0 ? false : null)),
                onChanged: onSelectAllChanged,
              ),
            ),
          ),
          SizedBox(
            width: 200,
            child: Row(
              children: [
                Text('Tên sản phẩm ', style: th()),
                star(),
              ],
            ),
          ),
          SizedBox(width: 110, child: Text('Đơn vị', style: th())),
          SizedBox(width: 88, child: Text('Tồn kho', style: th())),
          SizedBox(
            width: 112,
            child: Row(
              children: [
                Text('Giá bán', style: th()),
                star(),
              ],
            ),
          ),
          SizedBox(
            width: 112,
            child: Row(
              children: [
                Text('Giá nhập ', style: th()),
                star(),
              ],
            ),
          ),
          SizedBox(
            width: BulkQuickProductConstants.barcodeColumnWidth,
            child: Text('Mã vạch', style: th()),
          ),
        ],
      ),
    );
  }
}

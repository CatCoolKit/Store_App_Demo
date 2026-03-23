import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/bulk_quick_input_decoration.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/bulk_quick_product_constants.dart';

class BulkQuickTableDataRow extends StatelessWidget {
  const BulkQuickTableDataRow({
    super.key,
    required this.index,
    required this.name,
    required this.unit,
    required this.stock,
    required this.sellPrice,
    required this.costPrice,
    required this.barcode,
    required this.isSelected,
    required this.onSelectedChanged,
    required this.onNameChanged,
    required this.onBarcodeScan,
  });

  final int index;
  final TextEditingController name;
  final TextEditingController unit;
  final TextEditingController stock;
  final TextEditingController sellPrice;
  final TextEditingController costPrice;
  final TextEditingController barcode;
  final bool isSelected;
  final ValueChanged<bool?> onSelectedChanged;
  final VoidCallback onNameChanged;
  final VoidCallback onBarcodeScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: index.isEven ? AppColors.surfaceAlt : Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 44,
            child: Center(
              child: Checkbox(
                value: isSelected,
                activeColor: AppColors.primary,
                checkColor: Colors.white,
                onChanged: onSelectedChanged,
              ),
            ),
          ),
          SizedBox(
            width: 200,
            child: TextField(
              controller: name,
              onChanged: (_) => onNameChanged(),
              decoration: bulkQuickCellDecoration(),
            ),
          ),
          SizedBox(
            width: 110,
            child: TextField(
              controller: unit,
              decoration: bulkQuickCellDecoration(),
            ),
          ),
          SizedBox(
            width: 88,
            child: TextField(
              controller: stock,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: bulkQuickCellDecoration(),
            ),
          ),
          SizedBox(
            width: 112,
            child: TextField(
              controller: sellPrice,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              decoration: bulkQuickCellDecoration(),
            ),
          ),
          SizedBox(
            width: 112,
            child: TextField(
              controller: costPrice,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              decoration: bulkQuickCellDecoration(),
            ),
          ),
          SizedBox(
            width: BulkQuickProductConstants.barcodeColumnWidth,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: barcode,
                    decoration: bulkQuickCellDecoration(),
                  ),
                ),
                IconButton(
                  onPressed: onBarcodeScan,
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  color: AppColors.support,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

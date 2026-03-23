import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/bulk_quick_product_constants.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/widgets/bulk_quick_table_data_row.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/widgets/bulk_quick_table_header.dart';

class BulkQuickTable extends StatelessWidget {
  const BulkQuickTable({
    super.key,
    required this.constraints,
    required this.rowCount,
    required this.selectedCount,
    required this.name,
    required this.unit,
    required this.stock,
    required this.sellPrice,
    required this.costPrice,
    required this.barcode,
    required this.rowSelected,
    required this.onHeaderCheckboxChanged,
    required this.onRowCheckboxChanged,
    required this.onNameChanged,
  });

  final BoxConstraints constraints;
  final int rowCount;
  final int selectedCount;
  final List<TextEditingController> name;
  final List<TextEditingController> unit;
  final List<TextEditingController> stock;
  final List<TextEditingController> sellPrice;
  final List<TextEditingController> costPrice;
  final List<TextEditingController> barcode;
  final List<bool> rowSelected;
  final ValueChanged<bool?> onHeaderCheckboxChanged;
  final void Function(int index, bool? value) onRowCheckboxChanged;
  final VoidCallback onNameChanged;

  @override
  Widget build(BuildContext context) {
    final minW = constraints.maxWidth < BulkQuickProductConstants.tableMinWidth
        ? BulkQuickProductConstants.tableMinWidth
        : constraints.maxWidth;

    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: minW,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BulkQuickTableHeader(
                    rowCount: rowCount,
                    selectedCount: selectedCount,
                    onSelectAllChanged: onHeaderCheckboxChanged,
                  ),
                  ...List.generate(
                    rowCount,
                    (i) => BulkQuickTableDataRow(
                      index: i,
                      name: name[i],
                      unit: unit[i],
                      stock: stock[i],
                      sellPrice: sellPrice[i],
                      costPrice: costPrice[i],
                      barcode: barcode[i],
                      isSelected: rowSelected[i],
                      onSelectedChanged: (v) =>
                          onRowCheckboxChanged(i, v),
                      onNameChanged: onNameChanged,
                      onBarcodeScan: () {
                        AppToast.showInfo(context, 'Quét mã vạch — demo');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

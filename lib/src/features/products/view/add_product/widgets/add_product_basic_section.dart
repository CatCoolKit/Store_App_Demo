import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/products/view/add_product/add_product_field_decorations.dart';

class AddProductBasicSection extends StatelessWidget {
  const AddProductBasicSection({
    super.key,
    required this.nameController,
    required this.skuController,
    required this.unitValue,
    required this.unitOptions,
    required this.onUnitChanged,
  });

  final TextEditingController nameController;
  final TextEditingController skuController;
  final String unitValue;
  final List<String> unitOptions;
  final ValueChanged<String?> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: nameController,
          decoration: AddProductFieldDecorations.outline(
            hintText: 'Tên sản phẩm',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: skuController,
          decoration: AddProductFieldDecorations.outline(
            hintText: 'Mã sản phẩm/SKU',
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: unitValue,
          isExpanded: true,
          decoration: AddProductFieldDecorations.outline(
            hintText: 'Đơn vị tính',
          ).copyWith(
            suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
          items: unitOptions
              .map(
                (u) => DropdownMenuItem<String>(
                  value: u,
                  child: Text(u),
                ),
              )
              .toList(),
          onChanged: onUnitChanged,
        ),
      ],
    );
  }
}

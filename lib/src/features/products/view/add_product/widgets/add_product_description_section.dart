import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/view/add_product/add_product_field_decorations.dart';

class AddProductDescriptionSection extends StatelessWidget {
  const AddProductDescriptionSection({
    super.key,
    required this.descriptionController,
  });

  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Mô tả sản phẩm', style: labelStyle),
        const SizedBox(height: 12),
        TextField(
          controller: descriptionController,
          minLines: 3,
          maxLines: 6,
          decoration: AddProductFieldDecorations.outline(
            hintText: 'Nhập mô tả cho sản phẩm',
          ).copyWith(
            alignLabelWithHint: true,
            prefixIcon: Icon(
              Icons.edit_outlined,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      ],
    );
  }
}

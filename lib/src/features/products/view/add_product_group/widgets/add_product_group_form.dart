import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/products/view/add_product_group/add_product_group_field_decorations.dart';

class AddProductGroupForm extends StatelessWidget {
  const AddProductGroupForm({
    super.key,
    required this.nameController,
    required this.descriptionController,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: nameController,
          decoration: AddProductGroupFieldDecorations.outline(
            hintText: 'Tên nhóm hàng',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: descriptionController,
          decoration: AddProductGroupFieldDecorations.outline(
            hintText: 'Mô tả',
          ),
        ),
      ],
    );
  }
}

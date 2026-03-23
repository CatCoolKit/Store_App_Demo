import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/products/view/add_supplier/add_supplier_field_decorations.dart';

class AddSupplierForm extends StatelessWidget {
  const AddSupplierForm({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.idCardController,
    required this.companyController,
    required this.representativeController,
    required this.addressController,
    required this.emailController,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController idCardController;
  final TextEditingController companyController;
  final TextEditingController representativeController;
  final TextEditingController addressController;
  final TextEditingController emailController;

  @override
  Widget build(BuildContext context) {
    Widget gap() => const SizedBox(height: 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: nameController,
          decoration: AddSupplierFieldDecorations.outline(
            hintText: 'Tên nhà cung cấp',
            icon: Icons.person_outline_rounded,
            requiredMark: true,
          ),
        ),
        gap(),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: AddSupplierFieldDecorations.outline(
            hintText: 'Số điện thoại',
            icon: Icons.call_outlined,
          ),
        ),
        gap(),
        TextField(
          controller: idCardController,
          decoration: AddSupplierFieldDecorations.outline(
            hintText: 'Số CMND/CCCD',
            icon: Icons.badge_outlined,
          ),
        ),
        gap(),
        TextField(
          controller: companyController,
          decoration: AddSupplierFieldDecorations.outline(
            hintText: 'Công ty',
            icon: Icons.business_outlined,
          ),
        ),
        gap(),
        TextField(
          controller: representativeController,
          decoration: AddSupplierFieldDecorations.outline(
            hintText: 'Người đại diện',
            icon: Icons.person_outline_rounded,
          ),
        ),
        gap(),
        TextField(
          controller: addressController,
          decoration: AddSupplierFieldDecorations.outline(
            hintText: 'Địa chỉ',
            icon: Icons.place_outlined,
          ),
        ),
        gap(),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: AddSupplierFieldDecorations.outline(
            hintText: 'Email',
            icon: Icons.chat_bubble_outline_rounded,
          ),
        ),
      ],
    );
  }
}

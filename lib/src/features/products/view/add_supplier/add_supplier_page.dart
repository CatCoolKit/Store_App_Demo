import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/products/data/supplier_store.dart';
import 'package:store_app_demo/src/features/products/model/supplier_item.dart';
import 'package:store_app_demo/src/features/products/view/add_supplier/widgets/add_supplier_form.dart';
import 'package:store_app_demo/src/features/products/view/add_supplier/widgets/add_supplier_submit_button.dart';

class AddSupplierPage extends StatefulWidget {
  const AddSupplierPage({
    super.key,
    this.initialItem,
  });

  final SupplierItem? initialItem;

  @override
  State<AddSupplierPage> createState() => _AddSupplierPageState();
}

class _AddSupplierPageState extends State<AddSupplierPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _idCardController;
  late final TextEditingController _companyController;
  late final TextEditingController _representativeController;
  late final TextEditingController _addressController;
  late final TextEditingController _emailController;

  bool get _isEdit => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    final i = widget.initialItem;
    _nameController = TextEditingController(text: i?.name ?? '');
    _phoneController = TextEditingController(text: i?.phone ?? '');
    _idCardController = TextEditingController(text: i?.idCard ?? '');
    _companyController = TextEditingController(text: i?.company ?? '');
    _representativeController = TextEditingController(text: i?.representative ?? '');
    _addressController = TextEditingController(text: i?.address ?? '');
    _emailController = TextEditingController(text: i?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _idCardController.dispose();
    _companyController.dispose();
    _representativeController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AppToast.showWarning(context, 'Vui lòng nhập tên nhà cung cấp');
      return;
    }
    final existing = widget.initialItem;
    if (existing != null) {
      SupplierStore.update(
        SupplierItem(
          id: existing.id,
          name: name,
          phone: _phoneController.text.trim(),
          idCard: _idCardController.text.trim(),
          company: _companyController.text.trim(),
          representative: _representativeController.text.trim(),
          address: _addressController.text.trim(),
          email: _emailController.text.trim(),
        ),
      );
      AppToast.showSuccess(context, 'Đã cập nhật nhà cung cấp');
    } else {
      SupplierStore.add(
        SupplierItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          phone: _phoneController.text.trim(),
          idCard: _idCardController.text.trim(),
          company: _companyController.text.trim(),
          representative: _representativeController.text.trim(),
          address: _addressController.text.trim(),
          email: _emailController.text.trim(),
        ),
      );
      AppToast.showSuccess(context, 'Đã tạo nhà cung cấp');
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_isEdit ? 'Sửa nhà cung cấp' : 'Tạo mới nhà cung cấp'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.book_outlined),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 18),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AddSupplierForm(
                    nameController: _nameController,
                    phoneController: _phoneController,
                    idCardController: _idCardController,
                    companyController: _companyController,
                    representativeController: _representativeController,
                    addressController: _addressController,
                    emailController: _emailController,
                  ),
                  const SizedBox(height: 14),
                  AddSupplierSubmitButton(
                    label: _isEdit ? 'Cập nhật' : 'Tạo mới',
                    onPressed: _submit,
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

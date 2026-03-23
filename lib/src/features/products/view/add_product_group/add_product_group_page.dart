import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/products/data/product_group_store.dart';
import 'package:store_app_demo/src/features/products/model/product_group_item.dart';
import 'package:store_app_demo/src/features/products/view/add_product_group/widgets/add_product_group_form.dart';
import 'package:store_app_demo/src/features/products/view/add_product_group/widgets/add_product_group_submit_button.dart';

class AddProductGroupPage extends StatefulWidget {
  const AddProductGroupPage({
    super.key,
    this.initialItem,
  });

  final ProductGroupItem? initialItem;

  @override
  State<AddProductGroupPage> createState() => _AddProductGroupPageState();
}

class _AddProductGroupPageState extends State<AddProductGroupPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  bool get _isEdit => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    final i = widget.initialItem;
    _nameController = TextEditingController(text: i?.name ?? '');
    _descriptionController = TextEditingController(text: i?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AppToast.showWarning(context, 'Vui lòng nhập tên nhóm hàng');
      return;
    }
    final existing = widget.initialItem;
    if (existing != null) {
      ProductGroupStore.update(
        ProductGroupItem(
          id: existing.id,
          name: name,
          description: _descriptionController.text.trim(),
        ),
      );
      AppToast.showSuccess(context, 'Đã cập nhật nhóm hàng');
    } else {
      ProductGroupStore.add(
        ProductGroupItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          description: _descriptionController.text.trim(),
        ),
      );
      AppToast.showSuccess(context, 'Đã tạo nhóm hàng');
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
        title: Text(_isEdit ? 'Sửa nhóm hàng' : 'Tạo nhóm hàng'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AddProductGroupForm(
              nameController: _nameController,
              descriptionController: _descriptionController,
            ),
            const SizedBox(height: 36),
            AddProductGroupSubmitButton(
              label: _isEdit ? 'Cập nhật' : 'Tạo nhóm sản phẩm',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

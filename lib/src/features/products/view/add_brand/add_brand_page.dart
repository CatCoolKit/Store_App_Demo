import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/products/data/brand_store.dart';
import 'package:store_app_demo/src/features/products/model/brand_item.dart';

class AddBrandPage extends StatefulWidget {
  const AddBrandPage({
    super.key,
    this.initialItem,
  });

  final BrandItem? initialItem;

  @override
  State<AddBrandPage> createState() => _AddBrandPageState();
}

class _AddBrandPageState extends State<AddBrandPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _countryController;

  @override
  void initState() {
    super.initState();
    final i = widget.initialItem;
    _nameController = TextEditingController(text: i?.name ?? '');
    _descriptionController = TextEditingController(text: i?.description ?? '');
    _countryController = TextEditingController(text: i?.country ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  InputDecoration _dec(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AppToast.showWarning(context, 'Vui lòng nhập tên nhãn hàng');
      return;
    }
    final existing = widget.initialItem;
    if (existing != null) {
      BrandStore.update(
        BrandItem(
          id: existing.id,
          name: name,
          description: _descriptionController.text.trim(),
          country: _countryController.text.trim(),
        ),
      );
      AppToast.showSuccess(context, 'Đã cập nhật nhãn hàng');
    } else {
      BrandStore.add(
        BrandItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          description: _descriptionController.text.trim(),
          country: _countryController.text.trim(),
        ),
      );
      AppToast.showSuccess(context, 'Đã tạo nhãn hàng');
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialItem != null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(isEdit ? 'Sửa nhãn hiệu' : 'Thêm nhãn hiệu'),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: _dec('Tên nhãn hàng'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descriptionController,
              decoration: _dec('Mô tả'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _countryController,
              decoration: _dec('Quốc gia'),
            ),
            const SizedBox(height: 36),
            Center(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _submit,
                child: Text(
                  isEdit ? 'Cập nhật' : 'Tạo nhãn hàng mới',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

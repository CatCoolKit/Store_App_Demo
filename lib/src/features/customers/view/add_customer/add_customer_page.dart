import 'package:flutter/material.dart';

import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/customers/data/customer_group_store.dart';
import 'package:store_app_demo/src/features/customers/data/customer_store.dart';
import 'package:store_app_demo/src/features/customers/model/customer_group_item.dart';
import 'package:store_app_demo/src/features/customers/model/customer_item.dart';

class AddCustomerPage extends StatefulWidget {
  const AddCustomerPage({
    super.key,
    this.initialItem,
  });

  final CustomerItem? initialItem;

  @override
  State<AddCustomerPage> createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends State<AddCustomerPage> {
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _identityController;
  late final TextEditingController _addressController;
  late final TextEditingController _emailController;
  late final TextEditingController _noteController;

  DateTime? _birthDate;

  String _province = '';
  String _district = '';
  String _ward = '';

  String? _selectedGroupId;

  List<CustomerGroupItem> get _groups => CustomerGroupStore.groups.value;

  @override
  void initState() {
    super.initState();
    final count = CustomerStore.customers.value.length + 1;
    final i = widget.initialItem;
    final code = i != null ? i.id : 'KH${count.toString().padLeft(5, '0')}';

    _codeController = TextEditingController(text: code);
    _nameController = TextEditingController(text: i?.name ?? '');
    _phoneController = TextEditingController(text: i?.phone ?? '');
    _identityController =
        TextEditingController(text: i?.identityNumber ?? '');
    _birthDate = i?.birthDate;
    _province = i?.province ?? '';
    _district = i?.district ?? '';
    _ward = i?.ward ?? '';
    _addressController = TextEditingController(text: i?.address ?? '');
    _emailController = TextEditingController(text: i?.email ?? '');
    _noteController = TextEditingController(text: i?.note ?? '');

    _selectedGroupId = i?.groupId ?? (_groups.isNotEmpty ? _groups.first.id : null);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _identityController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = _birthDate ?? DateTime(now.year - 20, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 120),
      lastDate: DateTime(now.year + 1),
      initialDate: initial,
    );
    if (picked == null) return;
    setState(() {
      _birthDate = picked;
    });
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AppToast.showWarning(context, 'Vui lòng nhập tên khách hàng');
      return;
    }
    final groupId = _selectedGroupId;
    final group = _groups.where((g) => g.id == groupId).firstOrNull;
    final groupName = group?.name ?? '';

    final existing = widget.initialItem;
    final debtAmount = existing?.debtAmount ?? 0;
    final loanAmount = existing?.loanAmount ?? 0;
    final loyaltyPoints = existing?.loyaltyPoints ?? 0;

    final item = CustomerItem(
      id: _codeController.text.trim(),
      groupId: groupId ?? '',
      groupName: groupName,
      name: name,
      phone: _phoneController.text.trim(),
      debtAmount: debtAmount,
      loanAmount: loanAmount,
      loyaltyPoints: loyaltyPoints,
      identityNumber: _identityController.text.trim(),
      birthDate: _birthDate,
      province: _province,
      district: _district,
      ward: _ward,
      address: _addressController.text.trim(),
      email: _emailController.text.trim(),
      note: _noteController.text.trim(),
    );
    if (existing != null) {
      CustomerStore.update(item);
      AppToast.showSuccess(context, 'Đã cập nhật khách hàng');
    } else {
      CustomerStore.add(item);
      AppToast.showSuccess(context, 'Đã tạo khách hàng');
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groups;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.initialItem == null
              ? 'Thêm khách hàng'
              : 'Sửa thông tin khách hàng',
        ),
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
                  TextField(
                    controller: _codeController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Mã khách hàng',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.tag_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Tên khách hàng *',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: 'Số điện thoại',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _identityController,
                    decoration: InputDecoration(
                      labelText: 'Số CMND/CCCD',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickBirthDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Ngày tháng năm sinh',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.calendar_month_outlined),
                        suffixIcon: const Icon(Icons.edit_calendar),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      child: Text(
                        _birthDate == null
                            ? 'Chọn ngày'
                            : '${_birthDate!.day.toString().padLeft(2, '0')}/${_birthDate!.month.toString().padLeft(2, '0')}/${_birthDate!.year}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _province.isEmpty ? null : _province,
                    decoration: InputDecoration(
                      labelText: 'Tỉnh/thành',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.location_city_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: const <String>[
                      'Hà Nội',
                      'TP.HCM',
                      'Đà Nẵng',
                      'Cần Thơ',
                    ].map((v) {
                      return DropdownMenuItem<String>(
                        value: v,
                        child: Text(v),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _province = value ?? '';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _district.isEmpty ? null : _district,
                    decoration: InputDecoration(
                      labelText: 'Quận/huyện',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.map_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: const <String>[
                      'Quận 1',
                      'Quận 2',
                      'Huyện A',
                      'Huyện B',
                    ].map((v) {
                      return DropdownMenuItem<String>(
                        value: v,
                        child: Text(v),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _district = value ?? '';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _ward.isEmpty ? null : _ward,
                    decoration: InputDecoration(
                      labelText: 'Xã/phường',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: const <String>[
                      'Phường 1',
                      'Phường 2',
                      'Xã X',
                      'Xã Y',
                    ].map((v) {
                      return DropdownMenuItem<String>(
                        value: v,
                        child: Text(v),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _ward = value ?? '';
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: 'Địa chỉ',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.home_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.mail_outline_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedGroupId,
                    decoration: InputDecoration(
                      labelText: 'Nhóm khách hàng',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.groups_2_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: groups.map((g) {
                      return DropdownMenuItem<String>(
                        value: g.id,
                        child: Text(g.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedGroupId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    decoration: InputDecoration(
                      labelText: 'Ghi chú',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.note_outlined),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    keyboardType: TextInputType.multiline,
                    minLines: 5,
                    maxLines: 8,
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _submit,
                    child: Text(
                      widget.initialItem == null ? 'Tạo khách hàng' : 'Cập nhật',
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}


import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/products/model/supplier_item.dart';

abstract final class SupplierStore {
  static bool _autoLoadDone = false;
  static final ValueNotifier<List<SupplierItem>> suppliers =
      ValueNotifier<List<SupplierItem>>(<SupplierItem>[
    const SupplierItem(
      id: 's1',
      name: 'Cung Cap 1',
      phone: '0901234567',
      idCard: '',
      company: 'CTCP ABC',
      representative: 'Nguyễn A',
      address: 'Hà Nội',
      email: 'abc@mail.com',
    ),
    const SupplierItem(
      id: 's2',
      name: 'nha cung cap b',
      phone: '0912345678',
      idCard: '',
      company: '',
      representative: '',
      address: '',
      email: '',
    ),
    const SupplierItem(
      id: 's3',
      name: 'Nhà cung cấp Minh',
      phone: '0923456789',
      idCard: '012345678901',
      company: 'TNHH Minh',
      representative: 'Trần B',
      address: 'TP.HCM',
      email: 'minh@mail.com',
    ),
    const SupplierItem(
      id: 's4',
      name: 'Đại lý Thành',
      phone: '0934567890',
      idCard: '',
      company: 'Đại lý Thành',
      representative: '',
      address: 'Đà Nẵng',
      email: '',
    ),
    const SupplierItem(
      id: 's5',
      name: 'Kho tổng Miền Nam',
      phone: '0945678901',
      idCard: '',
      company: 'Kho Miền Nam',
      representative: 'Lê C',
      address: 'Cần Thơ',
      email: 'kho@mien.com',
    ),
  ]);

  static void add(SupplierItem item) {
    final next = List<SupplierItem>.from(suppliers.value)..insert(0, item);
    suppliers.value = next;
  }

  static void update(SupplierItem item) {
    final next = suppliers.value
        .map((s) => s.id == item.id ? item : s)
        .toList(growable: false);
    suppliers.value = next;
  }

  static void remove(String id) {
    final next = suppliers.value.where((s) => s.id != id).toList(growable: false);
    suppliers.value = next;
  }

  static bool get shouldAutoLoadOnce =>
      !_autoLoadDone && suppliers.value.isEmpty;

  static Future<void> reload() async {
    _autoLoadDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    suppliers.value = List<SupplierItem>.from(suppliers.value);
  }
}

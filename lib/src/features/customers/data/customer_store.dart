import 'package:flutter/material.dart';

import 'package:store_app_demo/src/features/customers/model/customer_item.dart';

abstract final class CustomerStore {
  static bool _autoLoadDone = false;

  static final ValueNotifier<List<CustomerItem>> customers =
      ValueNotifier<List<CustomerItem>>(<CustomerItem>[
    const CustomerItem(
      id: 'c1',
      groupId: 'cg2',
      groupName: 'Sỉ',
      name: 'Khách sỉ A',
      phone: '0901111222',
      identityNumber: '',
      birthDate: null,
      province: '',
      district: '',
      ward: '',
      address: '',
      email: '',
      note: '',
    ),
    const CustomerItem(
      id: 'c2',
      groupId: 'cg1',
      groupName: 'Lẻ',
      name: 'Khách lẻ B',
      phone: '0902222333',
      identityNumber: '',
      birthDate: null,
      province: '',
      district: '',
      ward: '',
      address: '',
      email: '',
      note: '',
    ),
    const CustomerItem(
      id: 'c3',
      groupId: 'cg3',
      groupName: 'VIP',
      name: 'Khách VIP C',
      phone: '',
      identityNumber: '',
      birthDate: null,
      province: '',
      district: '',
      ward: '',
      address: '',
      email: '',
      note: '',
    ),
  ]);

  static bool get shouldAutoLoadOnce =>
      !_autoLoadDone && customers.value.isEmpty;

  static void add(CustomerItem item) {
    final next = List<CustomerItem>.from(customers.value)..insert(0, item);
    customers.value = next;
  }

  static void update(CustomerItem item) {
    final next = customers.value.map((c) => c.id == item.id ? item : c).toList();
    customers.value = next;
  }

  static void remove(String id) {
    final next = customers.value.where((c) => c.id != id).toList(growable: false);
    customers.value = next;
  }

  static Future<void> reload() async {
    _autoLoadDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    customers.value = List<CustomerItem>.from(customers.value);
  }
}


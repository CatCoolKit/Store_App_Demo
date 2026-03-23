import 'package:flutter/material.dart';

import 'package:store_app_demo/src/features/customers/model/customer_group_item.dart';

abstract final class CustomerGroupStore {
  static bool _autoLoadDone = false;

  static final ValueNotifier<List<CustomerGroupItem>> groups =
      ValueNotifier<List<CustomerGroupItem>>(<CustomerGroupItem>[
    const CustomerGroupItem(id: 'cg1', name: 'Lẻ'),
    const CustomerGroupItem(id: 'cg2', name: 'Sỉ'),
    const CustomerGroupItem(id: 'cg3', name: 'VIP'),
  ]);

  static bool get shouldAutoLoadOnce => !_autoLoadDone && groups.value.isEmpty;

  static void add(CustomerGroupItem item) {
    final next = List<CustomerGroupItem>.from(groups.value)..insert(0, item);
    groups.value = next;
  }

  static void update(CustomerGroupItem item) {
    final next = groups.value
        .map((g) => g.id == item.id ? item : g)
        .toList(growable: false);
    groups.value = next;
  }

  static void remove(String id) {
    final next = groups.value.where((g) => g.id != id).toList(growable: false);
    groups.value = next;
  }

  static String? nameById(String id) {
    for (final g in groups.value) {
      if (g.id == id) return g.name;
    }
    return null;
  }

  static Future<void> reload() async {
    _autoLoadDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    groups.value = List<CustomerGroupItem>.from(groups.value);
  }
}


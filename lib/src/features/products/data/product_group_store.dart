import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/products/model/product_group_item.dart';

abstract final class ProductGroupStore {
  static bool _autoLoadDone = false;
  static final ValueNotifier<List<ProductGroupItem>> groups =
      ValueNotifier<List<ProductGroupItem>>(<ProductGroupItem>[
    const ProductGroupItem(
      id: 'g1',
      name: 'plzsma',
      description: '',
    ),
    const ProductGroupItem(
      id: 'g2',
      name: 'thoi trang 2020',
      description: 'Thời trang',
    ),
    const ProductGroupItem(
      id: 'g3',
      name: 'Điện tử',
      description: 'Mặt hàng điện tử',
    ),
  ]);

  static void add(ProductGroupItem item) {
    final next = List<ProductGroupItem>.from(groups.value)..insert(0, item);
    groups.value = next;
  }

  static void update(ProductGroupItem item) {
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

  static bool get shouldAutoLoadOnce => !_autoLoadDone && groups.value.isEmpty;

  static Future<void> reload() async {
    _autoLoadDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    groups.value = List<ProductGroupItem>.from(groups.value);
  }
}

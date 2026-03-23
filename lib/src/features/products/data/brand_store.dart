import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/products/model/brand_item.dart';

abstract final class BrandStore {
  static bool _autoLoadDone = false;
  static final ValueNotifier<List<BrandItem>> brands = ValueNotifier<List<BrandItem>>(
    <BrandItem>[
      const BrandItem(
        id: 'b1',
        name: 'huzi',
        description: 'quan ao',
        country: 'Việt Nam',
      ),
      const BrandItem(
        id: 'b2',
        name: 'lazabo',
        description: 'ao quan',
        country: 'Nhật Bản',
      ),
      const BrandItem(
        id: 'b3',
        name: 'kivaro',
        description: 'thời trang',
        country: 'Hàn Quốc',
      ),
    ],
  );

  static void add(BrandItem item) {
    final next = List<BrandItem>.from(brands.value)..insert(0, item);
    brands.value = next;
  }

  static void update(BrandItem item) {
    final next = brands.value
        .map((b) => b.id == item.id ? item : b)
        .toList(growable: false);
    brands.value = next;
  }

  static void remove(String id) {
    final next = brands.value.where((b) => b.id != id).toList(growable: false);
    brands.value = next;
  }

  static String? nameById(String id) {
    for (final b in brands.value) {
      if (b.id == id) return b.name;
    }
    return null;
  }

  static bool get shouldAutoLoadOnce => !_autoLoadDone && brands.value.isEmpty;

  static Future<void> reload() async {
    _autoLoadDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    brands.value = List<BrandItem>.from(brands.value);
  }
}

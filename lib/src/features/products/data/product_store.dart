import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';

abstract final class ProductStore {
  static bool _autoLoadDone = false;
  static final ValueNotifier<List<ProductItem>> products =
      ValueNotifier<List<ProductItem>>(<ProductItem>[
        const ProductItem(
          id: '5865906',
          name: 'Balo',
          sku: '5865906',
          unit: 'Cái',
          stock: 500,
          retailPrice: 170000,
          wholesalePrice: 170000,
          costPrice: 120000,
          discount: 0,
          vat: 0,
          commission: 0,
          taxRate: 0,
          vatGtgt: 0,
          tncn: 0,
          description: '',
          createdAt: '18/03/2026 09:11',
          updatedAt: '18/03/2026 09:11',
          industry: null,
          groupIds: const [],
          brandIds: const [],
          applyTax: true,
          syncBranches: false,
          initInventory: false,
          combo: false,
        ),
        const ProductItem(
          id: '5866156',
          name: 'Balo',
          sku: '5866156',
          unit: 'Cái',
          stock: 500,
          retailPrice: 185000,
          wholesalePrice: 185000,
          costPrice: 130000,
          discount: 0,
          vat: 0,
          commission: 0,
          taxRate: 0,
          vatGtgt: 0,
          tncn: 0,
          description: '',
          createdAt: '18/03/2026 09:11',
          updatedAt: '18/03/2026 09:11',
          industry: null,
          groupIds: const [],
          brandIds: const [],
          applyTax: true,
          syncBranches: false,
          initInventory: false,
          combo: false,
        ),
        const ProductItem(
          id: '5866154',
          name: 'Balo',
          sku: '5866154',
          unit: 'Cái',
          stock: 500,
          retailPrice: 285000,
          wholesalePrice: 285000,
          costPrice: 190000,
          discount: 0,
          vat: 0,
          commission: 0,
          taxRate: 0,
          vatGtgt: 0,
          tncn: 0,
          description: '',
          createdAt: '18/03/2026 09:11',
          updatedAt: '18/03/2026 09:11',
          industry: null,
          groupIds: const [],
          brandIds: const [],
          applyTax: true,
          syncBranches: false,
          initInventory: false,
          combo: false,
        ),
        const ProductItem(
          id: '5866148',
          name: 'Balo',
          sku: '5866148',
          unit: 'Cái',
          stock: 499,
          retailPrice: 265000,
          wholesalePrice: 265000,
          costPrice: 175000,
          discount: 0,
          vat: 0,
          commission: 0,
          taxRate: 0,
          vatGtgt: 0,
          tncn: 0,
          description: '',
          createdAt: '18/03/2026 09:11',
          updatedAt: '18/03/2026 09:11',
          industry: null,
          groupIds: const [],
          brandIds: const [],
          applyTax: true,
          syncBranches: false,
          initInventory: false,
          combo: false,
        ),
        const ProductItem(
          id: '5866142',
          name: 'Balo',
          sku: '5866142',
          unit: 'Cái',
          stock: 498,
          retailPrice: 205000,
          wholesalePrice: 205000,
          costPrice: 145000,
          discount: 0,
          vat: 0,
          commission: 0,
          taxRate: 0,
          vatGtgt: 0,
          tncn: 0,
          description: '',
          createdAt: '18/03/2026 09:11',
          updatedAt: '18/03/2026 09:11',
          industry: null,
          groupIds: const [],
          brandIds: const [],
          applyTax: true,
          syncBranches: false,
          initInventory: false,
          combo: false,
        ),
      ]);

  static void add(ProductItem item) {
    final next = List<ProductItem>.from(products.value)..insert(0, item);
    products.value = next;
  }

  static void update(ProductItem item) {
    final next = List<ProductItem>.from(products.value);
    final index = next.indexWhere((p) => p.id == item.id);
    if (index == -1) return;
    next[index] = item;
    products.value = next;
  }

  static bool get shouldAutoLoadOnce => !_autoLoadDone && products.value.isEmpty;

  static Future<void> reload() async {
    _autoLoadDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    products.value = List<ProductItem>.from(products.value);
  }
}

import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/orders/model/sale_order_item.dart';

abstract final class SaleOrderStore {
  static bool _autoLoadDone = false;

  static final ValueNotifier<List<SaleOrderItem>> saleOrders =
      ValueNotifier<List<SaleOrderItem>>([
    SaleOrderItem(
      id: 'SOB00013',
      customerId: 'c3',
      customerName: 'Khách VIP C',
      lines: const [
        SaleOrderLine(
          productId: '5866158',
          productName: 'Balo',
          sku: '5866158',
          unit: 'Cai',
          qty: 2,
          lineTotal: 520000,
        ),
      ],
      totalQty: 2,
      productSubtotal: 520000,
      discountValue: 0,
      discountPercentMode: true,
      vatAmount: 0,
      otherCost: 0,
      totalPay: 520000,
      paidAmount: 520000,
      paymentMethod: 'Tiền mặt',
      status: 'Hoàn thành',
      note: 'Đơn mẫu hoàn thành',
      createdAt: DateTime(2026, 3, 21, 12, 20),
    ),
    SaleOrderItem(
      id: 'SOB00012',
      customerId: 'c1',
      customerName: 'Khách sỉ A',
      lines: const [
        SaleOrderLine(
          productId: '5865906',
          productName: 'Balo',
          sku: '5865906',
          unit: 'Cai',
          qty: 3,
          lineTotal: 900000,
        ),
        SaleOrderLine(
          productId: '5866002',
          productName: 'Túi xách',
          sku: '5866002',
          unit: 'Cai',
          qty: 1,
          lineTotal: 450000,
        ),
      ],
      totalQty: 4,
      productSubtotal: 1350000,
      discountValue: 10,
      discountPercentMode: true,
      vatAmount: 50000,
      otherCost: 10000,
      totalPay: 1270000,
      paidAmount: 0,
      paymentMethod: 'Chuyển khoản',
      status: 'Chờ xác nhận',
      note: 'Đơn mẫu chờ xác nhận',
      createdAt: DateTime(2026, 3, 20, 9, 15),
    ),
    SaleOrderItem(
      id: 'SOB00011',
      customerId: 'c2',
      customerName: 'Khách lẻ B',
      lines: const [
        SaleOrderLine(
          productId: '5866148',
          productName: 'Balo',
          sku: '5866148',
          unit: 'Cai',
          qty: 1,
          lineTotal: 250000,
        ),
      ],
      totalQty: 1,
      productSubtotal: 250000,
      discountValue: 0,
      discountPercentMode: true,
      vatAmount: 0,
      otherCost: 0,
      totalPay: 250000,
      paidAmount: 0,
      paymentMethod: 'Quẹt thẻ',
      status: 'Đặt cọc',
      note: 'Đơn mẫu đặt cọc',
      createdAt: DateTime(2026, 3, 19, 16, 5),
    ),
  ]);

  static bool get shouldAutoLoadOnce =>
      !_autoLoadDone && saleOrders.value.isEmpty;

  static void add(SaleOrderItem item) {
    final next = List<SaleOrderItem>.from(saleOrders.value)..insert(0, item);
    saleOrders.value = next;
  }

  static SaleOrderItem? byId(String id) {
    for (final o in saleOrders.value) {
      if (o.id == id) return o;
    }
    return null;
  }

  static void updateStatus(String id, String status) {
    final next = saleOrders.value.map((o) {
      if (o.id != id) return o;
      return SaleOrderItem(
        id: o.id,
        customerId: o.customerId,
        customerName: o.customerName,
        lines: o.lines,
        totalQty: o.totalQty,
        productSubtotal: o.productSubtotal,
        discountValue: o.discountValue,
        discountPercentMode: o.discountPercentMode,
        vatAmount: o.vatAmount,
        otherCost: o.otherCost,
        totalPay: o.totalPay,
        paidAmount: o.paidAmount,
        paymentMethod: o.paymentMethod,
        status: status,
        note: o.note,
        createdAt: o.createdAt,
      );
    }).toList(growable: false);
    saleOrders.value = next;
  }

  static Future<void> reload() async {
    _autoLoadDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    saleOrders.value = List<SaleOrderItem>.from(saleOrders.value);
  }
}


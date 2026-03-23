import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/orders/model/inbound_order_item.dart';

abstract final class InboundOrderStore {
  static bool _autoLoadDone = false;
  static final ValueNotifier<List<InboundOrderItem>> inboundOrders =
      ValueNotifier<List<InboundOrderItem>>(<InboundOrderItem>[
    InboundOrderItem(
      id: 'AIB00013',
      supplierId: 's1',
      supplierName: 'Cung Cap 1',
      lines: const [
        InboundOrderLine(
          productId: '5866158',
          productName: 'Balo',
          sku: '5866158',
          unit: 'Cái',
          qty: 3,
          lineTotal: 15833303,
        ),
      ],
      totalQty: 3,
      productSubtotal: 15833303,
      discountValue: 5,
      discountPercentMode: true,
      vatAmount: 0,
      otherCost: 0,
      totalPay: 15833303,
      paidAmount: 15833303,
      paymentMethod: 'TM/CK',
      status: 'Hoàn thành',
      note: '',
      createdAt: DateTime(2026, 3, 21, 12, 32),
    ),
    InboundOrderItem(
      id: 'AIB00012',
      supplierId: 's3',
      supplierName: 'Nhà cung cấp Minh',
      lines: const [
        InboundOrderLine(
          productId: '5865906',
          productName: 'Balo',
          sku: '5865906',
          unit: 'Cái',
          qty: 5,
          lineTotal: 850000,
        ),
        InboundOrderLine(
          productId: '5866154',
          productName: 'Balo',
          sku: '5866154',
          unit: 'Cái',
          qty: 2,
          lineTotal: 570000,
        ),
      ],
      totalQty: 7,
      productSubtotal: 1420000,
      discountValue: 20000,
      discountPercentMode: false,
      vatAmount: 10000,
      otherCost: 5000,
      totalPay: 1415000,
      paidAmount: 500000,
      paymentMethod: 'Chuyển khoản',
      status: 'Chờ xác nhận',
      note: 'Đơn mẫu chờ xác nhận',
      createdAt: DateTime(2026, 3, 20, 9, 15),
    ),
    InboundOrderItem(
      id: 'AIB00011',
      supplierId: 's5',
      supplierName: 'Kho tổng Miền Nam',
      lines: const [
        InboundOrderLine(
          productId: '5866148',
          productName: 'Balo',
          sku: '5866148',
          unit: 'Cái',
          qty: 4,
          lineTotal: 1060000,
        ),
      ],
      totalQty: 4,
      productSubtotal: 1060000,
      discountValue: 2,
      discountPercentMode: true,
      vatAmount: 0,
      otherCost: 0,
      totalPay: 1038800,
      paidAmount: 300000,
      paymentMethod: 'Tiền mặt',
      status: 'Đặt cọc',
      note: 'Đơn mẫu đặt cọc',
      createdAt: DateTime(2026, 3, 19, 16, 5),
    ),
    InboundOrderItem(
      id: 'AIB00010',
      supplierId: 's2',
      supplierName: 'nha cung cap b',
      lines: const [
        InboundOrderLine(
          productId: '5866001',
          productName: 'Balo',
          sku: '5866001',
          unit: 'Cái',
          qty: 2,
          lineTotal: 900000,
        ),
        InboundOrderLine(
          productId: '5866002',
          productName: 'Túi xách',
          sku: '5866002',
          unit: 'Cái',
          qty: 1,
          lineTotal: 450000,
        ),
      ],
      totalQty: 3,
      productSubtotal: 1350000,
      discountValue: 0,
      discountPercentMode: true,
      vatAmount: 270000,
      otherCost: 10000,
      totalPay: 1630000,
      paidAmount: 1630000,
      paymentMethod: 'Tiền mặt',
      status: 'Hoàn thành',
      note: 'Đơn mẫu hoàn thành',
      createdAt: DateTime(2026, 3, 18, 14, 20),
    ),
    InboundOrderItem(
      id: 'AIB00009',
      supplierId: 's4',
      supplierName: 'Đại lý Thành',
      lines: const [
        InboundOrderLine(
          productId: '5866099',
          productName: 'Balo',
          sku: '5866099',
          unit: 'Cái',
          qty: 6,
          lineTotal: 1800000,
        ),
      ],
      totalQty: 6,
      productSubtotal: 1800000,
      discountValue: 5,
      discountPercentMode: true,
      vatAmount: 0,
      otherCost: 20000,
      totalPay: 1810000,
      paidAmount: 500000,
      paymentMethod: 'Chuyển khoản',
      status: 'Đặt cọc',
      note: 'Đơn mẫu đặt cọc',
      createdAt: DateTime(2026, 3, 17, 10, 5),
    ),
  ]);

  static bool get shouldAutoLoadOnce =>
      !_autoLoadDone && inboundOrders.value.isEmpty;

  static void add(InboundOrderItem item) {
    final next = List<InboundOrderItem>.from(inboundOrders.value)..insert(0, item);
    inboundOrders.value = next;
  }

  static InboundOrderItem? byId(String id) {
    for (final o in inboundOrders.value) {
      if (o.id == id) return o;
    }
    return null;
  }

  static void updateStatus(String id, String status) {
    final next = inboundOrders.value.map((o) {
      if (o.id != id) return o;
      return InboundOrderItem(
        id: o.id,
        supplierId: o.supplierId,
        supplierName: o.supplierName,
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
    inboundOrders.value = next;
  }

  static Future<void> reload() async {
    _autoLoadDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    inboundOrders.value = List<InboundOrderItem>.from(inboundOrders.value);
  }
}

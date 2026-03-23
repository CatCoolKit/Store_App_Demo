class SaleOrderLine {
  const SaleOrderLine({
    required this.productId,
    required this.productName,
    required this.sku,
    required this.unit,
    required this.qty,
    required this.lineTotal,
  });

  final String productId;
  final String productName;
  final String sku;
  final String unit;
  final int qty;
  final int lineTotal;
}

class SaleOrderItem {
  const SaleOrderItem({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.lines,
    required this.totalQty,
    required this.productSubtotal,
    required this.discountValue,
    required this.discountPercentMode,
    required this.vatAmount,
    required this.otherCost,
    required this.totalPay,
    required this.paidAmount,
    required this.paymentMethod,
    required this.status,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String customerId;
  final String customerName;
  final List<SaleOrderLine> lines;
  final int totalQty;
  final int productSubtotal;
  final double discountValue;
  final bool discountPercentMode;
  final int vatAmount;
  final int otherCost;
  final int totalPay;
  final int paidAmount;
  final String paymentMethod;
  final String status;
  final String note;
  final DateTime createdAt;
}


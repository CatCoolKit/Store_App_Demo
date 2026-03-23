import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/orders/model/sale_order_item.dart';
import 'package:store_app_demo/src/features/orders/view/sale_order_detail/sale_order_detail_page.dart';

class SaleOrderListItem extends StatelessWidget {
  const SaleOrderListItem({
    super.key,
    required this.item,
  });

  final SaleOrderItem item;

  String _money(int value) {
    final raw = value.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final reverse = raw.length - i;
      buf.write(raw[i]);
      if (reverse > 1 && reverse % 3 == 1) {
        buf.write('.');
      }
    }
    final s = buf.toString();
    return value < 0 ? '-$s đ' : '$s đ';
  }

  String _dateTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Hoàn thành':
        return Colors.green.shade700;
      case 'Chờ xác nhận':
        return Colors.orange.shade800;
      case 'Chờ đóng gói':
        return Colors.blueGrey.shade700;
      case 'Đang giao':
        return Colors.teal.shade700;
      case 'Đặt cọc':
        return AppColors.accent;
      case 'Đã hủy':
        return Colors.red.shade700;
      default:
        return AppColors.textPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SaleOrderDetailPage(orderId: item.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  item.status,
                  style: TextStyle(
                    color: _statusColor(item.status),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'KH: ${item.customerName}',
              style: TextStyle(
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'SL: ${item.totalQty} • SP: ${item.lines.length} • ${item.paymentMethod}',
              style: TextStyle(
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _dateTime(item.createdAt),
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _money(item.totalPay),
                style: TextStyle(
                  color: Colors.deepOrange.shade700,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


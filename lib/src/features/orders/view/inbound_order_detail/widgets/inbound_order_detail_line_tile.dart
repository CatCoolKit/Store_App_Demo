import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/orders/model/inbound_order_item.dart';

class InboundOrderDetailLineTile extends StatelessWidget {
  const InboundOrderDetailLineTile({
    super.key,
    required this.line,
  });

  final InboundOrderLine line;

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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.image_outlined, color: Colors.grey.shade600),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandBrown,
                  ),
                ),
                Text(
                  line.sku,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Đơn vị: ${line.unit}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Số lượng: ${line.qty}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandBrown,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Đơn giá: ${_money(line.qty == 0 ? 0 : (line.lineTotal ~/ line.qty))}',
                style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
              ),
              Text(
                'Thành tiền: ${_money(line.lineTotal)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

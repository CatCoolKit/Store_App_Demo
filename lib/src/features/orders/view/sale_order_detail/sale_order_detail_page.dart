import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/customers/data/customer_store.dart';
import 'package:store_app_demo/src/features/customers/model/customer_item.dart';
import 'package:store_app_demo/src/features/orders/data/sale_order_store.dart';
import 'package:store_app_demo/src/features/orders/model/sale_order_item.dart';
import 'package:store_app_demo/src/features/orders/view/sale_order_detail/widgets/sale_order_detail_line_tile.dart';

class SaleOrderDetailPage extends StatefulWidget {
  const SaleOrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<SaleOrderDetailPage> createState() => _SaleOrderDetailPageState();
}

class _SaleOrderDetailPageState extends State<SaleOrderDetailPage> {
  String? _pendingStatus;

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

  bool _isFinalStatus(String status) {
    return status == 'Hoàn thành' || status == 'Đã hủy';
  }

  List<String> _nextSaleStatusOptions(String current) {
    if (current == 'Đang giao') {
      return const ['Chờ xác nhận', 'Chờ đóng gói', 'Hoàn thành', 'Đã hủy'];
    }
    if (current == 'Chờ đóng gói') {
      return const ['Chờ xác nhận', 'Đang giao', 'Hoàn thành', 'Đã hủy'];
    }
    if (current == 'Chờ xác nhận') {
      return const ['Chờ đóng gói', 'Đang giao', 'Hoàn thành', 'Đã hủy'];
    }
    if (current == 'Đặt cọc') {
      return const ['Hoàn thành'];
    }
    return const [];
  }

  CustomerItem? _findCustomer(String customerId) {
    for (final c in CustomerStore.customers.value) {
      if (c.id == customerId) return c;
    }
    return null;
  }

  String _paymentStatus(SaleOrderItem o) {
    if (o.paidAmount <= 0) return 'Chưa thanh toán';
    if (o.paidAmount >= o.totalPay) return 'Đã thanh toán';
    return 'Chờ thanh toán';
  }

  Color _paymentMethodDotColor(String method) {
    switch (method) {
      case 'Tiền mặt':
        return Colors.teal.shade700;
      case 'Chuyển khoản':
        return AppColors.accent;
      case 'Quẹt thẻ':
        return Colors.deepOrange.shade700;
      case 'TM/CK':
        return AppColors.brandBrown;
      default:
        return AppColors.secondary;
    }
  }

  Future<void> _confirmCancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Xác nhận'),
          content: const Text('Bạn có chắc chắn muốn hủy đơn hàng này?'),
          actions: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.brandBrown,
                side: const BorderSide(color: AppColors.brandBrown),
              ),
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Bỏ qua'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brandBrown,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Hủy đơn'),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    SaleOrderStore.updateStatus(widget.orderId, 'Đã hủy');
    if (!mounted) return;
    AppToast.showInfo(context, 'Đơn đã được hủy');
  }

  Future<void> _confirmCancelSimple() => _confirmCancel();

  Future<void> _confirmCancelWithReturnOptions() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Xác nhận',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Divider(color: Colors.grey.shade300, height: 1),
                const SizedBox(height: 14),
                const Text(
                  'Bạn có muốn hủy đơn và xử lý trả hàng hóa theo lựa chọn không?',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brandBrown,
                      side: const BorderSide(color: AppColors.brandBrown),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => Navigator.of(ctx).pop('no_return'),
                    child: const Text(
                      'Không trả lại hàng',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brandBrown,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => Navigator.of(ctx).pop('return'),
                    child: const Text(
                      'Có trả lại hàng',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (choice == null) return;
    SaleOrderStore.updateStatus(widget.orderId, 'Đã hủy');
    if (!mounted) return;
    AppToast.showInfo(context, 'Đơn đã được hủy');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn bán hàng'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) async {
              // Demo: current.status dùng trong itemBuilder, còn action chỉ mô phỏng.

              switch (value) {
                case 'cancel':
                  await _confirmCancelSimple();
                  break;
                case 'print':
                  AppToast.showInfo(context, 'In hóa đơn (demo)');
                  break;
                case 'edit':
                  AppToast.showInfo(context, 'Sửa đơn (sau)');
                  break;
                case 'copy':
                  AppToast.showInfo(context, 'Sao chép đơn (sau)');
                  break;
                case 'return':
                  AppToast.showInfo(context, 'Trả hàng (demo)');
                  break;
                default:
                  break;
              }
            },
            itemBuilder: (_) {
              final current = SaleOrderStore.byId(widget.orderId);
              final st = current?.status ?? '';

              if (st == 'Đã hủy') {
                return [
                  PopupMenuItem<String>(
                    value: 'print',
                    child: Row(
                      children: [
                        Icon(Icons.receipt_long_rounded,
                            size: 18, color: Colors.purple.shade700),
                        const SizedBox(width: 10),
                        const Text('In hóa đơn'),
                      ],
                    ),
                  ),
                ];
              }

              if (st == 'Hoàn thành') {
                return [
                  PopupMenuItem<String>(
                    value: 'print',
                    child: Row(
                      children: [
                        Icon(Icons.receipt_long_rounded,
                            size: 18, color: Colors.purple.shade700),
                        const SizedBox(width: 10),
                        const Text('In hóa đơn'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'return',
                    child: Row(
                      children: [
                        Icon(Icons.assignment_return_rounded,
                            size: 18, color: Colors.orange.shade700),
                        const SizedBox(width: 10),
                        const Text('Trả hàng'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined,
                            size: 18, color: Colors.green.shade700),
                        const SizedBox(width: 10),
                        const Text('Sửa đơn'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'copy',
                    child: Row(
                      children: [
                        Icon(Icons.copy_rounded,
                            size: 18, color: AppColors.actionBlue),
                        const SizedBox(width: 10),
                        const Text('Sao chép đơn'),
                      ],
                    ),
                  ),
                ];
              }

              final canCancel = st == 'Chờ xác nhận' ||
                  st == 'Đặt cọc' ||
                  st == 'Đang giao' ||
                  st == 'Chờ đóng gói';

              return [
                PopupMenuItem<String>(
                  value: 'print',
                  child: Row(
                    children: [
                      Icon(Icons.receipt_long_rounded,
                          size: 18, color: Colors.purple.shade700),
                      const SizedBox(width: 10),
                      const Text('In hóa đơn'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined,
                          size: 18, color: Colors.green.shade700),
                      const SizedBox(width: 10),
                      const Text('Sửa đơn'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'copy',
                  child: Row(
                    children: [
                      Icon(Icons.copy_rounded,
                          size: 18, color: AppColors.actionBlue),
                      const SizedBox(width: 10),
                      const Text('Sao chép đơn'),
                    ],
                  ),
                ),
                if (canCancel)
                  PopupMenuItem<String>(
                    value: 'cancel',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded,
                            size: 18, color: Colors.red.shade700),
                        const SizedBox(width: 10),
                        const Text('Hủy đơn'),
                      ],
                    ),
                  ),
              ];
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<List<SaleOrderItem>>(
        valueListenable: SaleOrderStore.saleOrders,
        builder: (context, _, __) {
          final updated = SaleOrderStore.byId(widget.orderId);
          if (updated == null) return const Center(child: Text('Không tìm thấy đơn hàng'));

          final options = _nextSaleStatusOptions(updated.status);
          final canInteract = options.isNotEmpty && !_isFinalStatus(updated.status);
          if (_pendingStatus != null && !options.contains(_pendingStatus)) {
            _pendingStatus = null;
          }

          final customer = _findCustomer(updated.customerId);
          final total = updated.totalPay;
          final paid = updated.paidAmount;
          final excess = paid - total; // tiền thừa (có thể âm)
          final changeText = excess > 0 ? excess : 0;
          final debt = total - paid; // nợ (có thể âm)

          final discountText = updated.discountPercentMode
              ? '${updated.discountValue.toStringAsFixed(0)}%'
              : _money(updated.discountValue.round());

          final paymentStatus = _paymentStatus(updated);
          final methodDotColor = _paymentMethodDotColor(updated.paymentMethod);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header thông tin
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Mã đơn hàng:',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            updated.id,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Sao chép mã đơn',
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: updated.id),
                              );
                              if (!mounted) return;
                              AppToast.showInfo(context, 'Đã sao chép');
                            },
                            icon: const Icon(Icons.copy_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Trạng thái
                      _detailRow(
                        icon: Icons.circle_outlined,
                        iconColor: AppColors.primary,
                        label: 'Trạng thái',
                        value: updated.status,
                        valueColor: _statusColor(updated.status),
                        trailing: const Icon(Icons.keyboard_arrow_down_rounded),
                      ),
                      if (canInteract) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _pendingStatus,
                                hint: const Text('Chọn trạng thái mới'),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                items: options
                                    .map(
                                      (e) => DropdownMenuItem<String>(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  setState(() => _pendingStatus = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (_pendingStatus != null)
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.brandBrown,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () {
                                  final next = _pendingStatus;
                                  if (next == null) return;
                                  SaleOrderStore.updateStatus(updated.id, next);
                                  setState(() => _pendingStatus = null);
                                  AppToast.showSuccess(
                                    context,
                                    'Đã cập nhật trạng thái',
                                  );
                                },
                                child: const Icon(Icons.check_rounded),
                              ),
                          ],
                        ),
                      ],
                      _detailRow(
                        icon: Icons.credit_card_rounded,
                        iconColor: Colors.green.shade700,
                        label: 'Thanh toán:',
                        value: paymentStatus,
                        valueColor:
                            paymentStatus == 'Đã thanh toán' ? Colors.green.shade700 : Colors.orange.shade800,
                      ),
                      _detailRow(
                        icon: Icons.local_shipping_rounded,
                        iconColor: Colors.blueGrey.shade700,
                        label: 'Mã vận chuyển:',
                        value: '[Chưa có cập nhật]',
                        valueColor: Colors.grey.shade800,
                      ),
                      _detailRow(
                        icon: Icons.calendar_today_rounded,
                        iconColor: Colors.deepPurple.shade700,
                        label: 'Ngày:',
                        value: _dateTime(updated.createdAt),
                        valueColor: Colors.grey.shade700,
                      ),
                      const Divider(height: 24),

                      // Tổng tiền & thanh toán
                      const Text(
                        'Tổng tiền & thanh toán',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _kvIconRow(
                        icon: Icons.receipt_long_rounded,
                        iconColor: Colors.lightBlue.shade700,
                        label: 'Tổng cân trả:',
                        value: _money(total),
                      ),
                      _kvIconRow(
                        icon: Icons.check_circle_rounded,
                        iconColor: Colors.green.shade700,
                        label: 'Đã thanh toán:',
                        value: _money(paid),
                      ),
                      _kvIconRow(
                        icon: Icons.swap_horiz_rounded,
                        iconColor: Colors.deepOrange.shade700,
                        label: 'Tiền thừa:',
                        value: _money(changeText),
                      ),
                      _kvIconRow(
                        icon: Icons.percent_rounded,
                        iconColor: Colors.purple.shade700,
                        label: 'Chiết khấu:',
                        value: discountText,
                      ),
                      _kvIconRow(
                        icon: Icons.calculate_rounded,
                        iconColor: Colors.orange.shade700,
                        label: 'Phí VAT:',
                        value: _money(updated.vatAmount),
                      ),
                      _kvIconRow(
                        icon: Icons.money_off_rounded,
                        iconColor: Colors.red.shade700,
                        label: 'Nợ:',
                        value: _money(debt),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: methodDotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${updated.paymentMethod}: ${_money(total)}',
                            style: TextStyle(
                              color: methodDotColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _dateTime(updated.createdAt),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                // Thông tin khách hàng
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Thông tin khách hàng:',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _kvIconRow(
                        icon: Icons.people_alt_rounded,
                        iconColor: AppColors.secondary,
                        label: 'Khách hàng:',
                        value: customer?.name.isNotEmpty == true ? customer!.name : updated.customerName,
                      ),
                      _kvIconRow(
                        icon: Icons.phone_rounded,
                        iconColor: Colors.blue.shade700,
                        label: 'SĐT:',
                        value: (customer?.phone.isNotEmpty == true) ? customer!.phone : '[Không có]',
                      ),
                      _kvIconRow(
                        icon: Icons.location_on_rounded,
                        iconColor: Colors.green.shade700,
                        label: 'Địa chỉ:',
                        value: (customer?.address.isNotEmpty == true) ? customer!.address : '[Không có]',
                      ),
                      _kvIconRow(
                        icon: Icons.badge_rounded,
                        iconColor: Colors.orange.shade700,
                        label: 'Nhân viên:',
                        value: 'Gonstar',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                // Hóa đơn điện tử (demo)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: _kvIconRow(
                    icon: Icons.receipt_long_rounded,
                    iconColor: AppColors.brandBrown,
                    label: 'Hóa đơn điện tử:',
                    value: '[Không có]',
                  ),
                ),

                const SizedBox(height: 14),
                // Chi tiết sản phẩm
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: const Text(
                              'Chi tiết sản phẩm:',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            'Tổng SL: ${updated.totalQty}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tổng tiền: ${_money(updated.totalPay)}',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...updated.lines.map(
                        (line) => SaleOrderDetailLineTile(line: line),
                      ),
                      if (updated.status == 'Hoàn thành') ...[
                        const SizedBox(height: 14),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.brandBrown,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            _confirmCancelWithReturnOptions();
                          },
                          child: const Text(
                            'Hủy đơn hàng',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required Color valueColor,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(
              '$label',
              style: TextStyle(
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: valueColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kvIconRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}


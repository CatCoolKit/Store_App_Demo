import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/orders/data/inbound_order_store.dart';
import 'package:store_app_demo/src/features/orders/model/inbound_order_item.dart';
import 'package:store_app_demo/src/features/orders/view/inbound_order_detail/widgets/inbound_order_detail_line_tile.dart';

class InboundOrderDetailPage extends StatefulWidget {
  const InboundOrderDetailPage({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<InboundOrderDetailPage> createState() => _InboundOrderDetailPageState();
}

class _InboundOrderDetailPageState extends State<InboundOrderDetailPage> {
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
      case 'Đã hủy':
        return Colors.red.shade700;
      case 'Đặt cọc':
        return AppColors.accent;
      default:
        return AppColors.textPrimary;
    }
  }

  List<String> _nextStatusOptions(String current) {
    if (current == 'Chờ xác nhận') {
      return const ['Hoàn thành', 'Đã hủy'];
    }
    if (current == 'Đặt cọc') {
      return const ['Hoàn thành'];
    }
    return const [];
  }

  bool _isFinalStatus(String status) {
    return status == 'Hoàn thành' || status == 'Đã hủy';
  }

  Future<void> _confirmCancel(String orderId) async {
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
                  'Bạn có muốn hủy đơn và trả lại hàng hóa cho nhà cung cấp không?',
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
    InboundOrderStore.updateStatus(orderId, 'Đã hủy');
    AppToast.showInfo(context, 'Đơn đã được hủy');
  }

  Future<void> _confirmCancelSimple(String orderId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Xác nhận'),
          content: const Text('Bạn có chắc chắn muốn hủy đơn hàng này'),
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
              child: const Text('Đồng ý'),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    InboundOrderStore.updateStatus(orderId, 'Đã hủy');
    AppToast.showInfo(context, 'Đơn đã được hủy');
  }

  Widget _infoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    Color? valueColor,
    bool boldValue = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label$value',
              style: TextStyle(
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 17,
                fontWeight: boldValue ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = InboundOrderStore.byId(widget.orderId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn nhập hàng'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) async {
              switch (value) {
                case 'print':
                  AppToast.showInfo(context, 'Đang in hóa đơn (demo)');
                  break;
                case 'return':
                  AppToast.showInfo(context, 'Đang trả hàng (demo)');
                  break;
                case 'edit':
                  AppToast.showInfo(context, 'Sửa đơn (sau)');
                  break;
                case 'copy':
                  AppToast.showInfo(context, 'Sao chép đơn (sau)');
                  break;
                case 'cancel':
                  await _confirmCancelSimple(widget.orderId);
                  break;
              }
            },
            itemBuilder: (_) {
              if (current?.status == 'Đã hủy') {
                return const [
                  PopupMenuItem<String>(
                    value: 'print',
                    child: Row(
                      children: [
                        Icon(Icons.print_rounded),
                        SizedBox(width: 10),
                        Text('In hóa đơn'),
                      ],
                    ),
                  ),
                ];
              }

              if (current?.status == 'Hoàn thành') {
                return const [
                  PopupMenuItem<String>(
                    value: 'print',
                    child: Row(
                      children: [
                        Icon(Icons.print_rounded, color: Colors.teal),
                        SizedBox(width: 10),
                        Text('In hóa đơn'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'return',
                    child: Row(
                      children: [
                        Icon(Icons.undo_rounded, color: Colors.orange),
                        SizedBox(width: 10),
                        Text('Trả hàng'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_rounded, color: AppColors.secondary),
                        SizedBox(width: 10),
                        Text('Sửa đơn'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'copy',
                    child: Row(
                      children: [
                        Icon(Icons.copy_rounded, color: AppColors.actionBlue),
                        SizedBox(width: 10),
                        Text('Sao chép đơn'),
                      ],
                    ),
                  ),
                ];
              }

              return const [
                PopupMenuItem<String>(
                  value: 'print',
                  child: Row(
                    children: [
                      Icon(Icons.print_rounded, color: Colors.teal),
                      SizedBox(width: 10),
                      Text('In hóa đơn'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded, color: AppColors.secondary),
                      SizedBox(width: 10),
                      Text('Sửa đơn'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'copy',
                  child: Row(
                    children: [
                      Icon(Icons.copy_rounded, color: AppColors.actionBlue),
                      SizedBox(width: 10),
                      Text('Sao chép đơn'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'cancel',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                      SizedBox(width: 10),
                      Text('Hủy đơn'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: ValueListenableBuilder(
          valueListenable: InboundOrderStore.inboundOrders,
          builder: (context, orders, _) {
            InboundOrderItem? order;
            for (final o in orders) {
              if (o.id == widget.orderId) {
                order = o;
                break;
              }
            }
            if (order == null) {
              return const Center(
                child: Text(
                  'Đơn nhập hàng không tồn tại',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }
            final current = order;

            final options = _nextStatusOptions(current.status);
            final canInteract = options.isNotEmpty && !_isFinalStatus(current.status);
            if (_pendingStatus != null && !options.contains(_pendingStatus)) {
              _pendingStatus = null;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                    ),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                        children: [
                          const TextSpan(text: 'Mã đơn hàng: '),
                          TextSpan(
                            text: current.id,
                            style: const TextStyle(color: AppColors.brandBrown),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Trạng thái',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 24,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _infoRow(
                    icon: Icons.task_alt_rounded,
                    iconColor: Colors.teal,
                    label: 'Trạng thái đơn: ',
                    value: current.status,
                    valueColor: _statusColor(current.status),
                  ),
                  _infoRow(
                    icon: Icons.payments_outlined,
                    iconColor: Colors.indigo,
                    label: 'Thanh toán: ',
                    value: current.paidAmount >= current.totalPay ? 'Đã thanh toán' : 'Chưa thanh toán',
                    valueColor: current.paidAmount >= current.totalPay
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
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
                              setState(() {
                                _pendingStatus = v;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (_pendingStatus != null)
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.brandBrown,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              final next = _pendingStatus;
                              if (next == null) return;
                              InboundOrderStore.updateStatus(current.id, next);
                              setState(() => _pendingStatus = null);
                              AppToast.showSuccess(context, 'Đã cập nhật trạng thái');
                            },
                            child: const Icon(Icons.check_rounded),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    height: 1,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Thông tin đơn hàng:',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _infoRow(
                    icon: Icons.storefront_outlined,
                    iconColor: Colors.blueGrey,
                    label: 'Đại lý: ',
                    value: current.supplierName,
                  ),
                  _infoRow(
                    icon: Icons.person_outline_rounded,
                    iconColor: Colors.orange,
                    label: 'Nhân viên: ',
                    value: 'Gonstar',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 1,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tổng tiền & thanh toán',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _infoRow(
                    icon: Icons.request_quote_outlined,
                    iconColor: Colors.teal,
                    label: 'Tổng cần trả: ',
                    value: _money(current.totalPay),
                    valueColor: AppColors.brandBrown,
                  ),
                  _infoRow(
                    icon: Icons.credit_score_rounded,
                    iconColor: Colors.indigo,
                    label: 'Đã thanh toán: ',
                    value: _money(current.paidAmount),
                    valueColor: AppColors.brandBrown,
                  ),
                  _infoRow(
                    icon: Icons.discount_outlined,
                    iconColor: Colors.purple,
                    label: 'Chiết khấu: ',
                    value: current.discountPercentMode
                        ? '${current.discountValue.toStringAsFixed(current.discountValue == current.discountValue.roundToDouble() ? 0 : 1)}%'
                        : _money(current.discountValue.round()),
                    valueColor: Colors.purple.shade700,
                  ),
                  _infoRow(
                    icon: Icons.receipt_long_outlined,
                    iconColor: Colors.deepOrange,
                    label: 'Phí VAT: ',
                    value: _money(current.vatAmount),
                  ),
                  _infoRow(
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: Colors.redAccent,
                    label: 'Nợ: ',
                    value: _money((current.totalPay - current.paidAmount) < 0 ? 0 : (current.totalPay - current.paidAmount)),
                    valueColor: (current.totalPay - current.paidAmount) > 0 ? Colors.red.shade700 : AppColors.textPrimary,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${current.paymentMethod}: ${_money(current.totalPay)}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        _dateTime(current.createdAt),
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 1,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Chi tiết sản phẩm:',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        'Tổng SL: ${current.totalQty}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Tổng tiền: ${_money(current.totalPay)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandBrown,
                      ),
                    ),
                  ),
                  ...current.lines.map((line) => InboundOrderDetailLineTile(line: line)),
                  if (current.status == 'Hoàn thành') ...[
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
                        _confirmCancel(current.id);
                      },
                      child: const Text(
                        'Hủy đơn hàng',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/customers/data/customer_store.dart';
import 'package:store_app_demo/src/features/customers/model/customer_item.dart';

class CustomerItemCard extends StatelessWidget {
  const CustomerItemCard({super.key, required this.item});

  final CustomerItem item;

  Future<void> _onDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Xóa khách hàng'),
          content: Text('Bạn có chắc muốn xóa "${item.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Huỷ'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (ok == true && context.mounted) {
      CustomerStore.remove(item.id);
      AppToast.showSuccess(context, 'Đã xóa khách hàng');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
        color: Colors.white,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        title: Text(
          item.name,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text('Nợ: ${item.debtAmount}'),
            const SizedBox(height: 4),
            Text('Mã KH: ${item.id}'),
            const SizedBox(height: 4),
            Text('Vay ngoài: ${item.loanAmount}'),
            const SizedBox(height: 4),
            Text('Điểm: ${item.loyaltyPoints}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (value) async {
            if (value == 'delete') {
              await _onDelete(context);
            }
            if (value == 'edit') {
              await Navigator.of(
                context,
              ).pushNamed(RouteNames.addCustomer, arguments: item);
            }

            if (value == 'create_order') {
              AppToast.showInfo(context, 'Mở màn tạo đơn (demo)');
            } else if (value == 'buy_history') {
              AppToast.showInfo(context, 'Xem lịch sử mua hàng (demo)');
            } else if (value == 'customer_detail') {
              await Navigator.of(
                context,
              ).pushNamed(RouteNames.customerDetail, arguments: item);
            } else if (value == 'old_debt') {
              AppToast.showInfo(context, 'Tạo nợ cũ (demo)');
            } else if (value == 'loan_cash') {
              AppToast.showInfo(context, 'Cho vay / trả (demo)');
            } else if (value == 'consult') {
              AppToast.showInfo(context, 'Gợi tư vấn (demo)');
            } else if (value == 'invoice_info') {
              AppToast.showInfo(context, 'Thông tin hóa đơn (demo)');
            } else if (value == 'points_history') {
              AppToast.showInfo(context, 'Lịch sử đổi điểm (demo)');
            } else if (value == 'upload_documents') {
              AppToast.showInfo(context, 'Tải tài liệu (demo)');
            }
          },
          itemBuilder: (_) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'create_order',
              child: Row(
                children: [
                  Icon(
                    Icons.add_shopping_cart_rounded,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 10),
                  const Text('Tạo đơn'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'buy_history',
              child: Row(
                children: [
                  Icon(Icons.history_rounded, color: Colors.blueAccent),
                  const SizedBox(width: 10),
                  const Text('Lịch sử mua hàng'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'customer_detail',
              child: Row(
                children: [
                  Icon(Icons.person_outline_rounded, color: Colors.orange),
                  const SizedBox(width: 10),
                  const Text('Chi tiết khách hàng'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'old_debt',
              child: Row(
                children: [
                  Icon(Icons.scale_rounded, color: Colors.amber),
                  const SizedBox(width: 10),
                  const Text('Tạo nợ cũ'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'loan_cash',
              child: Row(
                children: [
                  Icon(Icons.swap_horiz_rounded, color: Colors.teal),
                  const SizedBox(width: 10),
                  const Text('Cho vay / trả'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'consult',
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: Colors.green.shade700,
                  ),
                  const SizedBox(width: 10),
                  const Text('Gợi tư vấn'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'invoice_info',
              child: Row(
                children: [
                  Icon(Icons.description_outlined, color: Colors.purple),
                  const SizedBox(width: 10),
                  const Text('Thông tin hóa đơn'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'points_history',
              child: Row(
                children: [
                  Icon(Icons.stars_rounded, color: Colors.orangeAccent),
                  const SizedBox(width: 10),
                  const Text('Lịch sử đổi điểm'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'upload_documents',
              child: Row(
                children: [
                  Icon(Icons.upload_file_rounded, color: Colors.purpleAccent),
                  const SizedBox(width: 10),
                  const Text('Lịch tái trị liệu'),
                ],
              ),
            ),
            const PopupMenuDivider(height: 1),
            PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_rounded, color: AppColors.secondary),
                  const SizedBox(width: 10),
                  const Text('Sửa'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                  const SizedBox(width: 10),
                  const Text('Xóa'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

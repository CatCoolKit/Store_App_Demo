import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/products/data/product_group_store.dart';
import 'package:store_app_demo/src/features/products/model/product_group_item.dart';
import 'package:store_app_demo/src/features/products/view/add_product_group/add_product_group_page.dart';

class ProductGroupListItem extends StatelessWidget {
  const ProductGroupListItem({
    super.key,
    required this.item,
  });

  final ProductGroupItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.widgets_rounded, color: AppColors.primary, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  item.description.isEmpty ? 'Không có mô tả' : item.description,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) async {
              if (value == 'edit') {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => AddProductGroupPage(initialItem: item),
                  ),
                );
              } else if (value == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) {
                    return AlertDialog(
                      title: const Text('Xóa nhóm sản phẩm'),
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
                  ProductGroupStore.remove(item.id);
                  AppToast.showSuccess(context, 'Đã xóa nhóm sản phẩm');
                }
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'edit',
                child: Text('Sửa'),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text('Xóa'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

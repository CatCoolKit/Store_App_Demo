import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class ProductAppBarMenu extends StatelessWidget {
  const ProductAppBarMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (value) {
        if (value == 'supplier') {
          Navigator.of(context).pushNamed(RouteNames.suppliers);
        } else if (value == 'brand') {
          Navigator.of(context).pushNamed(RouteNames.brands);
        } else if (value == 'category') {
          Navigator.of(context).pushNamed(RouteNames.productGroups);
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem<String>(
          value: 'supplier',
          child: Row(
            children: [
              Icon(Icons.local_shipping_rounded, color: AppColors.secondary),
              SizedBox(width: 10),
              Text('Nhà cung cấp'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'category',
          child: Row(
            children: [
              Icon(Icons.category_rounded, color: AppColors.secondary),
              SizedBox(width: 10),
              Text('Danh mục'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'brand',
          child: Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: AppColors.secondary),
              SizedBox(width: 10),
              Text('Thương hiệu'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete_sample',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              SizedBox(width: 10),
              Text('Xóa sản phẩm mẫu'),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';

class HomeFeatureItem {
  const HomeFeatureItem({
    required this.title,
    required this.icon,
    this.routeName,
  });

  final String title;
  final IconData icon;
  final String? routeName;
}

abstract final class HomeFeatureData {
  static const List<HomeFeatureItem> items = <HomeFeatureItem>[
    HomeFeatureItem(
      title: 'Nhập',
      icon: Icons.download_rounded,
      routeName: RouteNames.createInboundOrder,
    ),
    HomeFeatureItem(title: 'Đơn hàng', icon: Icons.receipt_long_rounded),
    HomeFeatureItem(
      title: 'Bán',
      icon: Icons.point_of_sale_rounded,
      routeName: RouteNames.createSaleOrder,
    ),
    HomeFeatureItem(title: 'Dịch vụ', icon: Icons.design_services_rounded),
    HomeFeatureItem(title: 'Kho', icon: Icons.inventory_2_rounded),
    HomeFeatureItem(title: 'Thu chi', icon: Icons.account_balance_wallet_rounded),
    HomeFeatureItem(title: 'Nhân viên', icon: Icons.badge_rounded),
    HomeFeatureItem(
      title: 'Khách hàng',
      icon: Icons.people_alt_rounded,
      routeName: RouteNames.customers,
    ),
    HomeFeatureItem(title: 'Nhà cung cấp', icon: Icons.local_shipping_rounded),
    HomeFeatureItem(title: 'Báo cáo', icon: Icons.bar_chart_rounded),
    HomeFeatureItem(title: 'Sổ kế toán HKD', icon: Icons.menu_book_rounded),
    HomeFeatureItem(title: 'Mở rộng', icon: Icons.widgets_rounded),
  ];
}

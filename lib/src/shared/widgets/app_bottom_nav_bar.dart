import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

enum AppBottomTab {
  home,
  orders,
  products,
  settings,
}

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentTab,
  });

  final AppBottomTab currentTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.soft.withValues(alpha: 0.35),
          ),
        ),
      ),
      child: NavigationBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        selectedIndex: currentTab.index,
        onDestinationSelected: (index) => _onSelectTab(context, index),
        indicatorColor: AppColors.soft.withValues(alpha: 0.35),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Đơn hàng',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'Sản phẩm',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Cài đặt',
          ),
        ],
      ),
    );
  }

  void _onSelectTab(BuildContext context, int index) {
    if (index == currentTab.index) return;

    switch (AppBottomTab.values[index]) {
      case AppBottomTab.home:
        Navigator.pushReplacementNamed(context, RouteNames.home);
        break;
      case AppBottomTab.orders:
        Navigator.pushReplacementNamed(context, RouteNames.orders);
        break;
      case AppBottomTab.products:
        Navigator.pushReplacementNamed(context, RouteNames.products);
        break;
      case AppBottomTab.settings:
        Navigator.pushReplacementNamed(context, RouteNames.settings);
        break;
    }
  }
}

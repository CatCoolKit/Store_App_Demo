import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/features/auth/view/login_page.dart';
import 'package:store_app_demo/src/features/home/view/create_sale_order/create_sale_order_page.dart';
import 'package:store_app_demo/src/features/home/view/create_inbound_order/create_inbound_order_page.dart';
import 'package:store_app_demo/src/features/home/view/home_page.dart';
import 'package:store_app_demo/src/features/onboarding/view/onboarding_page.dart';
import 'package:store_app_demo/src/features/orders/view/order_management_page.dart';
import 'package:store_app_demo/src/features/customers/view/add_customer/add_customer_page.dart';
import 'package:store_app_demo/src/features/customers/view/customer_management_page.dart';
import 'package:store_app_demo/src/features/customers/view/customer_detail/customer_detail_page.dart';
import 'package:store_app_demo/src/features/customers/model/customer_item.dart';
import 'package:store_app_demo/src/features/products/view/add_brand/add_brand_page.dart';
import 'package:store_app_demo/src/features/products/view/add_product/add_product_page.dart';
import 'package:store_app_demo/src/features/products/view/add_product_group/add_product_group_page.dart';
import 'package:store_app_demo/src/features/products/view/add_supplier/add_supplier_page.dart';
import 'package:store_app_demo/src/features/products/view/brand_management/brand_management_page.dart';
import 'package:store_app_demo/src/features/products/view/supplier_management/supplier_management_page.dart';
import 'package:store_app_demo/src/features/products/view/bulk_quick_product/bulk_quick_product_page.dart';
import 'package:store_app_demo/src/features/products/view/product_group_management/product_group_management_page.dart';
import 'package:store_app_demo/src/features/products/view/products_page.dart';
import 'package:store_app_demo/src/features/settings/view/settings_page.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.onboarding:
        return _buildSmoothRoute(
          page: const OnboardingPage(),
          settings: settings,
          beginOffset: const Offset(0.0, 0.03),
        );
      case RouteNames.login:
        return _buildSmoothRoute(
          page: const LoginPage(),
          settings: settings,
          beginOffset: const Offset(0.06, 0.0),
        );
      case RouteNames.home:
        return _buildSmoothRoute(
          page: const HomePage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.createInboundOrder:
        return _buildSmoothRoute(
          page: const CreateInboundOrderPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.createSaleOrder:
        return _buildSmoothRoute(
          page: const CreateSaleOrderPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.orders:
        return _buildSmoothRoute(
          page: const OrderManagementPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.products:
        return _buildSmoothRoute(
          page: const ProductsPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.addProduct:
        return _buildSmoothRoute(
          page: const AddProductPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.addProductGroup:
        return _buildSmoothRoute(
          page: const AddProductGroupPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.addSupplier:
        return _buildSmoothRoute(
          page: const AddSupplierPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.suppliers:
        return _buildSmoothRoute(
          page: const SupplierManagementPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.brands:
        return _buildSmoothRoute(
          page: const BrandManagementPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.productGroups:
        return _buildSmoothRoute(
          page: const ProductGroupManagementPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.addBrand:
        return _buildSmoothRoute(
          page: const AddBrandPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.customers:
        return _buildSmoothRoute(
          page: const CustomerManagementPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.addCustomer:
        return _buildSmoothRoute(
          page: AddCustomerPage(
            initialItem: settings.arguments is CustomerItem
                ? settings.arguments as CustomerItem
                : null,
          ),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.customerDetail:
        return _buildSmoothRoute(
          page: CustomerDetailPage(
            customer: settings.arguments is CustomerItem
                ? settings.arguments as CustomerItem
                : const CustomerItem(
                    id: '',
                    groupId: '',
                    groupName: '',
                    name: '',
                  ),
          ),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.bulkQuickProducts:
        return _buildSmoothRoute(
          page: const BulkQuickProductPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      case RouteNames.settings:
        return _buildSmoothRoute(
          page: const SettingsPage(),
          settings: settings,
          beginOffset: const Offset(0.05, 0.0),
        );
      default:
        return _buildSmoothRoute(
          page: const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
          settings: settings,
        );
    }
  }

  static PageRouteBuilder<void> _buildSmoothRoute({
    required Widget page,
    required RouteSettings settings,
    Offset beginOffset = Offset.zero,
  }) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        final slide = Tween<Offset>(
          begin: beginOffset,
          end: Offset.zero,
        ).animate(curved);

        final fade = Tween<double>(
          begin: 0.7,
          end: 1.0,
        ).animate(curved);

        return SlideTransition(
          position: slide,
          child: FadeTransition(
            opacity: fade,
            child: child,
          ),
        );
      },
    );
  }
}

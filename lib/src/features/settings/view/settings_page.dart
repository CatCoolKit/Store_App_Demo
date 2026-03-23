import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/settings/view/widgets/settings_expandable_section.dart';
import 'package:store_app_demo/src/features/settings/view/widgets/settings_logout_button.dart';
import 'package:store_app_demo/src/features/settings/view/widgets/settings_top_header.dart';
import 'package:store_app_demo/src/shared/widgets/app_bottom_nav_bar.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _expandSystem = false;
  bool _expandInvoice = false;

  static const List<SettingsSubItem> _systemItems = [
    SettingsSubItem(
      title: 'Tính năng',
      icon: Icons.settings_outlined,
      iconColor: Color(0xFF8E8E8E),
    ),
    SettingsSubItem(
      title: 'Máy in',
      icon: Icons.print_outlined,
      iconColor: Color(0xFF3F51B5),
    ),
    SettingsSubItem(
      title: 'Web',
      icon: Icons.language_rounded,
      iconColor: Color(0xFF00BCD4),
    ),
    SettingsSubItem(
      title: 'Liên kết ngân hàng',
      icon: Icons.account_balance_wallet_outlined,
      iconColor: Color(0xFF673AB7),
    ),
    SettingsSubItem(
      title: 'QR thanh toán',
      icon: Icons.qr_code_2_rounded,
      iconColor: Color(0xFF4CAF50),
    ),
    SettingsSubItem(
      title: 'Liên thông nhà thuốc',
      icon: Icons.monitor_heart_outlined,
      iconColor: Color(0xFF009688),
    ),
    SettingsSubItem(
      title: 'Tích điểm',
      icon: Icons.military_tech_outlined,
      iconColor: Color(0xFFFF9800),
    ),
    SettingsSubItem(
      title: 'Cài đặt khuyến mãi',
      icon: Icons.local_offer_outlined,
      iconColor: Color(0xFFFF9800),
    ),
    SettingsSubItem(
      title: 'Mẫu đơn',
      icon: Icons.calendar_today_outlined,
      iconColor: Color(0xFF795548),
    ),
    SettingsSubItem(
      title: 'Chính sách bảo mật & quyền riêng tư',
      icon: Icons.verified_user_outlined,
      iconColor: Color(0xFF607D8B),
    ),
  ];

  static const List<SettingsSubItem> _invoiceItems = [
    SettingsSubItem(
      title: 'Thông tin hóa đơn',
      icon: Icons.receipt_long_outlined,
      iconColor: Color(0xFF2196F3),
    ),
    SettingsSubItem(
      title: 'Hóa đơn điện tử',
      icon: Icons.description_outlined,
      iconColor: Color(0xFF2196F3),
    ),
    SettingsSubItem(
      title: 'Thuế',
      icon: Icons.currency_exchange_rounded,
      iconColor: Color(0xFFF44336),
    ),
    SettingsSubItem(
      title: 'Mẫu hóa đơn',
      icon: Icons.sticky_note_2_outlined,
      iconColor: Color(0xFF9C27B0),
    ),
    SettingsSubItem(
      title: 'Chính sách giá',
      icon: Icons.monetization_on_outlined,
      iconColor: Color(0xFF4CAF50),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (_) {},
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'delete_account',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_forever_outlined,
                      color: Colors.redAccent,
                    ),
                    SizedBox(width: 10),
                    Text('Xóa tài khoản'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFFF5F5F5),
        child: ListView(
          children: [
            const SettingsTopHeader(),
            const SizedBox(height: 8),
            SettingsExpandableSection(
              title: 'Hệ thống',
              icon: Icons.folder_open_outlined,
              expanded: _expandSystem,
              onToggle: () {
                setState(() {
                  _expandSystem = !_expandSystem;
                });
              },
              items: _systemItems,
            ),
            const Divider(height: 1),
            SettingsExpandableSection(
              title: 'Hóa đơn & giá',
              icon: Icons.local_offer_outlined,
              expanded: _expandInvoice,
              onToggle: () {
                setState(() {
                  _expandInvoice = !_expandInvoice;
                });
              },
              items: _invoiceItems,
            ),
            const Divider(height: 1),
            const SettingsLogoutButton(),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentTab: AppBottomTab.settings,
      ),
    );
  }
}

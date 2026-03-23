import 'package:flutter/material.dart';

import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/core/utils/loading_utils.dart';
import 'package:store_app_demo/src/features/customers/data/customer_group_store.dart';
import 'package:store_app_demo/src/features/customers/data/customer_store.dart';
import 'package:store_app_demo/src/features/customers/model/customer_group_item.dart';
import 'package:store_app_demo/src/features/customers/model/customer_item.dart';
import 'package:store_app_demo/src/features/customers/view/widgets/customer_group_chips.dart';
import 'package:store_app_demo/src/features/customers/view/widgets/customer_group_selector_sheet_content.dart';
import 'package:store_app_demo/src/features/customers/view/widgets/customer_item_card.dart';
import 'package:store_app_demo/src/features/customers/view/widgets/customer_search_bar.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';

class CustomerManagementPage extends StatefulWidget {
  const CustomerManagementPage({super.key});

  @override
  State<CustomerManagementPage> createState() => _CustomerManagementPageState();
}

class _CustomerManagementPageState extends State<CustomerManagementPage> {
  late final TextEditingController _searchController;
  bool _isReloading = false;
  String _query = '';
  String? _selectedGroupId;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _selectedGroupId = null;

    if (CustomerGroupStore.shouldAutoLoadOnce ||
        CustomerStore.shouldAutoLoadOnce) {
      _isReloading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _reloadWithLoading();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reloadWithLoading() async {
    if (!mounted) return;
    setState(() => _isReloading = true);
    await Future.wait(<Future<void>>[
      CustomerGroupStore.reload(),
      CustomerStore.reload(),
    ]);
    if (!mounted) return;
    setState(() => _isReloading = false);
  }

  Future<void> _onRefresh() => _reloadWithLoading();

  void _runSearch() {
    setState(() {
      _query = _searchController.text.trim().toLowerCase();
    });
  }

  List<CustomerItem> _filterCustomers(List<CustomerItem> all) {
    Iterable<CustomerItem> visible = all;

    if (_selectedGroupId != null) {
      visible = visible.where((c) => c.groupId == _selectedGroupId);
    }

    if (_query.isNotEmpty) {
      visible = visible.where((c) {
        return c.id.toLowerCase().contains(_query) ||
            c.name.toLowerCase().contains(_query) ||
            c.phone.toLowerCase().contains(_query);
      });
    }

    return visible.toList();
  }

  Future<void> _showAddGroupDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Thêm nhóm khách hàng'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Nhập tên nhóm'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(''),
              child: const Text('Huỷ'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
              child: const Text('Thêm'),
            ),
          ],
        );
      },
    );

    if (name == null || name.trim().isEmpty) return;
    CustomerGroupStore.add(
      CustomerGroupItem(
        id: 'cg${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
      ),
    );
    AppToast.showSuccess(context, 'Đã thêm nhóm khách hàng');
  }

  Future<void> _showGroupSelectorSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return CustomerGroupSelectorSheetContent(
          onAddGroup: _showAddGroupDialog,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý khách hàng'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {},
            tooltip: 'Filter (demo)',
            icon: const Icon(Icons.filter_alt_outlined),
          ),
          IconButton(
            onPressed: _showGroupSelectorSheet,
            icon: const Icon(Icons.groups_2_outlined),
            tooltip: 'Nhóm khách hàng',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              if (value == 'add') {
                Navigator.of(context).pushNamed(RouteNames.addCustomer);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'add',
                child: Row(
                  children: [
                    Icon(Icons.add_circle_rounded),
                    SizedBox(width: 10),
                    Text('Thêm khách hàng'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: CustomerSearchBar(
                    controller: _searchController,
                    onSubmittedQuery: (_) => _runSearch(),
                    onPressedSearch: _runSearch,
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  tooltip: 'Quét QR (demo)',
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<List<CustomerGroupItem>>(
              valueListenable: CustomerGroupStore.groups,
              builder: (context, groups, _) {
                return CustomerGroupChips(
                  groups: groups,
                  selectedGroupId: _selectedGroupId,
                  onSelectGroupId: (id) {
                    setState(() => _selectedGroupId = id);
                  },
                );
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: _isReloading
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: 220,
                            child: LoadingUtils.loadingView(),
                          ),
                        ],
                      )
                    : ValueListenableBuilder<List<CustomerItem>>(
                        valueListenable: CustomerStore.customers,
                        builder: (context, customers, _) {
                          final visible = _filterCustomers(customers);
                          if (visible.isEmpty) {
                            return ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(
                                  height: 220,
                                  child: Center(
                                    child: Text(
                                      'Không có khách hàng',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }

                          return ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: visible.length,
                            itemBuilder: (context, index) {
                              return CustomerItemCard(item: visible[index]);
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

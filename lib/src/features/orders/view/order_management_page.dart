import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/loading_utils.dart';
import 'package:store_app_demo/src/features/orders/data/inbound_order_store.dart';
import 'package:store_app_demo/src/features/orders/data/sale_order_store.dart';
import 'package:store_app_demo/src/features/orders/model/inbound_order_item.dart';
import 'package:store_app_demo/src/features/orders/model/sale_order_item.dart';
import 'package:store_app_demo/src/features/orders/view/widgets/order_filter_bottom_sheet.dart';
import 'package:store_app_demo/src/features/orders/view/widgets/inbound_order_list_item.dart';
import 'package:store_app_demo/src/features/orders/view/widgets/sale_order_list_item.dart';
import 'package:store_app_demo/src/features/orders/view/widgets/order_search_action_button.dart';
import 'package:store_app_demo/src/features/orders/view/widgets/order_sort_bottom_sheet.dart';
import 'package:store_app_demo/src/shared/widgets/app_bottom_nav_bar.dart';

class OrderManagementPage extends StatefulWidget {
  const OrderManagementPage({super.key});

  @override
  State<OrderManagementPage> createState() => _OrderManagementPageState();
}

class _OrderManagementPageState extends State<OrderManagementPage> {
  String? _selectedSort = 'Mã đơn hàng giảm dần';
  late final TextEditingController _searchController;
  String _query = '';
  bool _isInboundReloading = true;
  bool _isSaleReloading = true;

  static const List<String> _sortOptions = [
    'Mã đơn hàng giảm dần',
    'Mã đơn hàng tăng dần',
    'Ngày (cũ nhất trước)',
    'Ngày (mới nhất trước)',
    'Tổng tiền đơn hàng (cao đến thấp)',
    'Tổng tiền đơn hàng (thấp đến cao)',
    'Cập nhật (mới nhất)',
    'Cập nhật (cũ nhất)',
  ];

  Future<void> _showSortBottomSheet() async {
    await showOrderSortBottomSheet(
      context: context,
      selectedSort: _selectedSort,
      sortOptions: _sortOptions,
      onSortChanged: (value) {
        setState(() {
          _selectedSort = value;
        });
      },
    );
  }

  Future<void> _showFilterBottomSheet() async {
    await showOrderFilterBottomSheet(context);
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    if (InboundOrderStore.shouldAutoLoadOnce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _reloadInboundWithLoading();
      });
    } else {
      _isInboundReloading = false;
    }

    if (SaleOrderStore.shouldAutoLoadOnce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _reloadSaleWithLoading();
      });
    } else {
      _isSaleReloading = false;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runSearch() {
    setState(() {
      _query = _searchController.text;
    });
  }

  Future<void> _reloadInboundWithLoading() async {
    if (mounted) {
      setState(() {
        _isInboundReloading = true;
      });
    }
    await InboundOrderStore.reload();
    if (!mounted) return;
    setState(() {
      _isInboundReloading = false;
    });
  }

  Future<void> _onInboundRefresh() {
    return _reloadInboundWithLoading();
  }

  List<InboundOrderItem> _filterInbound(List<InboundOrderItem> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((o) {
      return o.id.toLowerCase().contains(q) ||
          o.supplierName.toLowerCase().contains(q) ||
          o.paymentMethod.toLowerCase().contains(q) ||
          o.status.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _reloadSaleWithLoading() async {
    if (mounted) {
      setState(() {
        _isSaleReloading = true;
      });
    }
    await SaleOrderStore.reload();
    if (!mounted) return;
    setState(() {
      _isSaleReloading = false;
    });
  }

  Future<void> _onSaleRefresh() {
    return _reloadSaleWithLoading();
  }

  List<SaleOrderItem> _filterSaleOrders(List<SaleOrderItem> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((o) {
      return o.id.toLowerCase().contains(q) ||
          o.customerName.toLowerCase().contains(q) ||
          o.paymentMethod.toLowerCase().contains(q) ||
          o.status.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý đơn hàng'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                if (value == 'create_order') {
                  Navigator.of(context).pushNamed(RouteNames.createInboundOrder);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem<String>(
                  value: 'create_order',
                  child: Row(
                    children: [
                      Icon(Icons.add_shopping_cart_rounded, color: AppColors.secondary),
                      SizedBox(width: 10),
                      Text('Tạo đơn hàng'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'e_invoice',
                  child: Row(
                    children: [
                      Icon(Icons.receipt_rounded, color: AppColors.secondary),
                      SizedBox(width: 10),
                      Text('Hóa đơn điện tử'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.pageGradient),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.soft.withValues(alpha: 0.5)),
                ),
                child: const TabBar(
                  labelColor: AppColors.primary,
                  indicatorColor: AppColors.secondary,
                  tabs: [
                    Tab(text: 'Nhập'),
                    Tab(text: 'Bán'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) {
                          FocusScope.of(context).unfocus();
                          _runSearch();
                        },
                        decoration: InputDecoration(
                          hintText: 'Tìm kiếm đơn hàng...',
                          prefixIcon: IconButton(
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              _runSearch();
                            },
                            icon: const Icon(Icons.search_rounded),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OrderSearchActionButton(
                      icon: Icons.swap_vert_rounded,
                      tooltip: 'Sắp xếp theo',
                      onTap: _showSortBottomSheet,
                    ),
                    const SizedBox(width: 8),
                    OrderSearchActionButton(
                      icon: Icons.filter_alt_outlined,
                      tooltip: 'Bộ lọc',
                      onTap: _showFilterBottomSheet,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: InboundOrderStore.inboundOrders,
                      builder: (context, inboundOrders, _) {
                        if (_isInboundReloading) {
                          return LoadingUtils.loadingView();
                        }
                        final visible = _filterInbound(inboundOrders);
                        return RefreshIndicator(
                          onRefresh: _onInboundRefresh,
                          child: visible.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: const [
                                    SizedBox(
                                      height: 220,
                                      child: Center(
                                        child: Text(
                                          'Chưa có đơn hàng nhập',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    16,
                                  ),
                                  itemCount: visible.length,
                                  itemBuilder: (context, index) {
                                    return InboundOrderListItem(
                                      item: visible[index],
                                    );
                                  },
                                ),
                        );
                      },
                    ),
                    ValueListenableBuilder<List<SaleOrderItem>>(
                      valueListenable: SaleOrderStore.saleOrders,
                      builder: (context, saleOrders, _) {
                        if (_isSaleReloading) {
                          return LoadingUtils.loadingView();
                        }
                        final visible = _filterSaleOrders(saleOrders);
                        return RefreshIndicator(
                          onRefresh: _onSaleRefresh,
                          child: visible.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: const [
                                    SizedBox(
                                      height: 220,
                                      child: Center(
                                        child: Text(
                                          'Chưa có đơn hàng bán',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    16,
                                  ),
                                  itemCount: visible.length,
                                  itemBuilder: (context, index) {
                                    return SaleOrderListItem(
                                      item: visible[index],
                                    );
                                  },
                                ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNavBar(
          currentTab: AppBottomTab.orders,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/loading_utils.dart';
import 'package:store_app_demo/src/features/products/data/product_store.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';
import 'package:store_app_demo/src/features/products/view/widgets/product_app_bar_menu.dart';
import 'package:store_app_demo/src/features/products/view/widgets/product_empty_state.dart';
import 'package:store_app_demo/src/features/products/view/widgets/product_list_view.dart';
import 'package:store_app_demo/src/features/products/view/widgets/product_quick_actions_fab.dart';
import 'package:store_app_demo/src/features/products/view/widgets/product_search_sort_section.dart';
import 'package:store_app_demo/src/shared/widgets/app_bottom_nav_bar.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String _sortType = 'Phổ biến';
  String _searchQuery = '';
  late final TextEditingController _searchController;
  bool _isReloading = true;

  static const List<String> _sortOptions = [
    'Phổ biến',
    'Mới nhất',
    'A-Z',
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    if (ProductStore.shouldAutoLoadOnce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _reloadWithLoading();
      });
    } else {
      _isReloading = false;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reloadWithLoading() async {
    if (mounted) {
      setState(() {
        _isReloading = true;
      });
    }
    await ProductStore.reload();
    if (!mounted) return;
    setState(() {
      _isReloading = false;
    });
  }

  Future<void> _onRefresh() {
    return _reloadWithLoading();
  }

  List<ProductItem> _filterAndSort(List<ProductItem> products) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = products.where((p) {
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) || p.sku.toLowerCase().contains(q);
    }).toList();
    if (_sortType == 'A-Z') {
      filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sản phẩm'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          const ProductAppBarMenu(),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ValueListenableBuilder(
            valueListenable: ProductStore.products,
            builder: (context, products, _) => Column(
              children: [
                ProductSearchSortSection(
                  totalCount: _filterAndSort(products).length,
                  searchController: _searchController,
                  onSearchSubmit: (v) {
                    setState(() {
                      _searchQuery = v;
                    });
                  },
                  sortType: _sortType,
                  sortOptions: _sortOptions,
                  onSortChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _sortType = value;
                    });
                  },
                ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (_isReloading) {
                        return LoadingUtils.loadingView();
                      }
                      final visible = _filterAndSort(products);
                      return RefreshIndicator(
                        onRefresh: _onRefresh,
                        child: visible.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: const [
                                  SizedBox(height: 220, child: ProductEmptyState()),
                                ],
                              )
                            : ProductListView(
                                items: visible,
                                physics: const AlwaysScrollableScrollPhysics(),
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentTab: AppBottomTab.products,
      ),
      floatingActionButton: const ProductQuickActionsFab(),
    );
  }
}

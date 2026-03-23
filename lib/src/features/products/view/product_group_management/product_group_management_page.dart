import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/loading_utils.dart';
import 'package:store_app_demo/src/features/products/data/product_group_store.dart';
import 'package:store_app_demo/src/features/products/model/product_group_item.dart';
import 'package:store_app_demo/src/features/products/view/product_group_management/widgets/product_group_list_item.dart';

class ProductGroupManagementPage extends StatefulWidget {
  const ProductGroupManagementPage({super.key});

  @override
  State<ProductGroupManagementPage> createState() =>
      _ProductGroupManagementPageState();
}

class _ProductGroupManagementPageState extends State<ProductGroupManagementPage> {
  late final TextEditingController _searchController;
  String _query = '';
  bool _isReloading = true;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    if (ProductGroupStore.shouldAutoLoadOnce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _reloadWithLoading();
      });
    } else {
      _isReloading = false;
    }
  }

  Future<void> _reloadWithLoading() async {
    if (mounted) {
      setState(() {
        _isReloading = true;
      });
    }
    await ProductGroupStore.reload();
    if (!mounted) return;
    setState(() {
      _isReloading = false;
    });
  }

  Future<void> _onRefresh() {
    return _reloadWithLoading();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProductGroupItem> _filter(List<ProductGroupItem> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((g) {
      return g.name.toLowerCase().contains(q) ||
          g.description.toLowerCase().contains(q);
    }).toList();
  }

  void _runSearch() {
    setState(() {
      _query = _searchController.text;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Quản lý nhóm sản phẩm'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed(RouteNames.addProductGroup);
            },
            icon: const Icon(Icons.add_circle_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: ValueListenableBuilder(
          valueListenable: ProductGroupStore.groups,
          builder: (context, groups, _) {
            final visible = _filter(groups);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) {
                    FocusScope.of(context).unfocus();
                    _runSearch();
                  },
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm nhóm sản phẩm',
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
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: AppColors.primary, width: 1.4),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (_isReloading) {
                        return LoadingUtils.loadingView();
                      }
                      return RefreshIndicator(
                        onRefresh: _onRefresh,
                        child: visible.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: const [
                                  SizedBox(
                                    height: 200,
                                    child: Center(
                                      child: Text(
                                        'Không có nhóm sản phẩm',
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: visible.length,
                                itemBuilder: (context, index) {
                                  return ProductGroupListItem(
                                    item: visible[index],
                                  );
                                },
                              ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

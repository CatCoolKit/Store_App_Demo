import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/loading_utils.dart';
import 'package:store_app_demo/src/features/products/data/brand_store.dart';
import 'package:store_app_demo/src/features/products/model/brand_item.dart';
import 'package:store_app_demo/src/features/products/view/brand_management/widgets/brand_list_item.dart';

class BrandManagementPage extends StatefulWidget {
  const BrandManagementPage({super.key});

  @override
  State<BrandManagementPage> createState() => _BrandManagementPageState();
}

class _BrandManagementPageState extends State<BrandManagementPage> {
  late final TextEditingController _searchController;
  String _query = '';
  bool _isReloading = true;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    if (BrandStore.shouldAutoLoadOnce) {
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
    await BrandStore.reload();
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

  List<BrandItem> _filter(List<BrandItem> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((b) {
      return b.name.toLowerCase().contains(q) ||
          b.description.toLowerCase().contains(q) ||
          b.country.toLowerCase().contains(q);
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
        title: const Text('Quản lý nhãn hàng'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed(RouteNames.addBrand);
            },
            icon: const Icon(Icons.add_circle_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
        child: ValueListenableBuilder(
          valueListenable: BrandStore.brands,
          builder: (context, brands, _) {
            final visible = _filter(brands);
            return Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) {
                    FocusScope.of(context).unfocus();
                    _runSearch();
                  },
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm nhãn hàng',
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
                                        'Không có nhãn hàng',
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
                                  return BrandListItem(item: visible[index]);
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

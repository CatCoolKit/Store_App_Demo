import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/loading_utils.dart';
import 'package:store_app_demo/src/features/products/data/supplier_store.dart';
import 'package:store_app_demo/src/features/products/model/supplier_item.dart';
import 'package:store_app_demo/src/features/products/view/supplier_management/widgets/supplier_list_item.dart';

class SupplierManagementPage extends StatefulWidget {
  const SupplierManagementPage({super.key});

  @override
  State<SupplierManagementPage> createState() => _SupplierManagementPageState();
}

class _SupplierManagementPageState extends State<SupplierManagementPage> {
  late final TextEditingController _searchController;
  String _query = '';
  bool _isReloading = true;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    if (SupplierStore.shouldAutoLoadOnce) {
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
    await SupplierStore.reload();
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

  void _runSearch() {
    setState(() {
      _query = _searchController.text;
    });
  }

  List<SupplierItem> _filter(List<SupplierItem> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((s) {
      final name = s.name.toLowerCase();
      final phone = s.phone.toLowerCase();
      return name.contains(q) || phone.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Quản lý nhà cung cấp'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed(RouteNames.addSupplier);
            },
            icon: const Icon(Icons.add_circle_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: ValueListenableBuilder(
          valueListenable: SupplierStore.suppliers,
          builder: (context, suppliers, _) {
            final visible = _filter(suppliers);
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
                    hintText: 'Tìm kiếm theo tên hoặc số điện thoại',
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
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tổng số lượng: ${visible.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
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
                                        'Không có nhà cung cấp',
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
                                  return SupplierListItem(item: visible[index]);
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

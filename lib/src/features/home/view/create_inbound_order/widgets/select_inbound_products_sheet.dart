import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/products/data/product_group_store.dart';
import 'package:store_app_demo/src/features/products/data/product_store.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';
import 'package:store_app_demo/src/features/home/view/create_inbound_order/widgets/inbound_product_line_card.dart';

class SelectInboundProductsSheet extends StatefulWidget {
  const SelectInboundProductsSheet({super.key});

  @override
  State<SelectInboundProductsSheet> createState() => _SelectInboundProductsSheetState();
}

class _SelectInboundProductsSheetState extends State<SelectInboundProductsSheet> {
  static const List<String> _sortLabels = [
    'Phổ biến',
    'Mới nhất',
    'Tên A - Z',
    'Tồn kho ↓',
    'Tồn kho ↑',
  ];

  String _sortType = _sortLabels.first;
  final TextEditingController _searchController = TextEditingController();
  String _searchApplied = '';
  String? _filterTag;
  final Set<String> _selected = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runSearch() {
    setState(() {
      _searchApplied = _searchController.text;
    });
  }

  void _sortList(List<ProductItem> list) {
    switch (_sortType) {
      case 'Mới nhất':
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case 'Tên A - Z':
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case 'Tồn kho ↓':
        list.sort((a, b) => b.stock.compareTo(a.stock));
        break;
      case 'Tồn kho ↑':
        list.sort((a, b) => a.stock.compareTo(b.stock));
        break;
      default:
        break;
    }
  }

  List<ProductItem> _prepareVisible(List<ProductItem> all) {
    final list = List<ProductItem>.from(all);
    _sortList(list);
    if (_filterTag == 'featured') {
      list.removeWhere((p) => p.retailPrice < 200000);
    } else if (_filterTag != null && _filterTag!.startsWith('g:')) {
      final gid = _filterTag!.substring(2);
      list.removeWhere((p) => !p.groupIds.contains(gid));
    }
    final q = _searchApplied.trim().toLowerCase();
    if (q.isNotEmpty) {
      list.removeWhere(
        (p) =>
            !p.name.toLowerCase().contains(q) &&
            !p.sku.toLowerCase().contains(q),
      );
    }
    return list;
  }

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final h = MediaQuery.sizeOf(context).height * 0.92;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: SizedBox(
          height: h,
          child: Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          AppToast.showInfo(context, 'Chế độ lưới (sau)');
                        },
                        icon: const Icon(Icons.grid_view_rounded),
                      ),
                      const Expanded(
                        child: Text(
                          'Chọn sản phẩm',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _sortLabels.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final label = _sortLabels[i];
                      final sel = _sortType == label;
                      return ChoiceChip(
                        label: Text(label),
                        selected: sel,
                        onSelected: (_) {
                          setState(() => _sortType = label);
                        },
                        selectedColor: AppColors.brandBrown.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: sel ? AppColors.brandBrown : AppColors.textPrimary,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: sel ? AppColors.brandBrown : Colors.grey.shade300,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) {
                      FocusScope.of(context).unfocus();
                      _runSearch();
                    },
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm sản phẩm',
                      prefixIcon: IconButton(
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          _runSearch();
                        },
                        icon: const Icon(Icons.search_rounded),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder(
                  valueListenable: ProductGroupStore.groups,
                  builder: (context, groups, _) {
                    return SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: const Text('Nổi bật'),
                              selected: _filterTag == 'featured',
                              onSelected: (v) {
                                setState(() {
                                  _filterTag = v ? 'featured' : null;
                                });
                              },
                              selectedColor: AppColors.brandBrown,
                              labelStyle: TextStyle(
                                color: _filterTag == 'featured'
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ...groups.map(
                            (g) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(g.name),
                                selected: _filterTag == 'g:${g.id}',
                                onSelected: (v) {
                                  setState(() {
                                    _filterTag = v ? 'g:${g.id}' : null;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: ProductStore.products,
                    builder: (context, products, _) {
                      final visible = _prepareVisible(products);
                      if (visible.isEmpty) {
                        return Center(
                          child: Text(
                            'Không có sản phẩm',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: Colors.grey.shade300,
                        ),
                        itemBuilder: (context, index) {
                          final p = visible[index];
                          final checked = _selected.contains(p.id);
                          return InkWell(
                            onTap: () => _toggle(p.id),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.image_outlined,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          p.sku,
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          InboundProductLineCard.formatMoney(
                                            p.retailPrice,
                                          ),
                                          style: TextStyle(
                                            color: Colors.deepOrange.shade700,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          'Tồn: ${p.stock}',
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Checkbox(
                                    value: checked,
                                    onChanged: (_) => _toggle(p.id),
                                    activeColor: AppColors.brandBrown,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.brandBrown,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            final all = ProductStore.products.value;
                            final visible = _prepareVisible(all);
                            final ordered = <String>[];
                            for (final p in visible) {
                              if (_selected.contains(p.id)) {
                                ordered.add(p.id);
                              }
                            }
                            Navigator.of(context).pop(ordered);
                          },
                          child: const Text(
                            'Tiếp tục đơn hàng',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.actionBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(context).pushNamed(RouteNames.addProduct);
                          },
                          child: const Text(
                            'Thêm mới sản phẩm',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<List<String>?> showSelectInboundProductsSheet(BuildContext context) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const SelectInboundProductsSheet(),
  );
}

import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/data/product_group_store.dart';
import 'package:store_app_demo/src/features/products/model/product_group_item.dart';

class SelectProductGroupSheet extends StatefulWidget {
  const SelectProductGroupSheet({
    super.key,
    required this.initialSelectedIds,
  });

  final List<String> initialSelectedIds;

  @override
  State<SelectProductGroupSheet> createState() => _SelectProductGroupSheetState();
}

class _SelectProductGroupSheetState extends State<SelectProductGroupSheet> {
  late Set<String> _selected;
  final TextEditingController _searchController = TextEditingController();
  String _searchApplied = '';

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initialSelectedIds);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySearch() {
    setState(() {
      _searchApplied = _searchController.text;
    });
  }

  List<ProductGroupItem> _filtered(List<ProductGroupItem> all) {
    final q = _searchApplied.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where(
          (g) =>
              g.name.toLowerCase().contains(q) ||
              g.description.toLowerCase().contains(q),
        )
        .toList();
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
    final h = MediaQuery.sizeOf(context).height * 0.88;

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
                  padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                  child: Row(
                    children: [
                      const SizedBox(width: 40),
                      const Expanded(
                        child: Text(
                          'Chọn nhóm hàng',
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) {
                            FocusScope.of(context).unfocus();
                            _applySearch();
                          },
                          decoration: InputDecoration(
                            hintText: 'Tên nhóm hàng',
                            prefixIcon: IconButton(
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                _applySearch();
                              },
                              icon: const Icon(Icons.search_rounded),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.brandBrown.withOpacity(0.12),
                          foregroundColor: AppColors.brandBrown,
                        ),
                        onPressed: () {
                          Navigator.of(context).pushNamed(RouteNames.addProductGroup);
                        },
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ValueListenableBuilder<List<ProductGroupItem>>(
                    valueListenable: ProductGroupStore.groups,
                    builder: (context, allGroups, _) {
                      final visible = _filtered(allGroups);
                      if (visible.isEmpty) {
                        return Center(
                          child: Text(
                            'Không có nhóm hàng phù hợp',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final g = visible[index];
                          final selected = _selected.contains(g.id);
                          return _GroupPickRow(
                            item: g,
                            selected: selected,
                            onTap: () => _toggle(g.id),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final all = ProductGroupStore.groups.value;
                        final ordered = <String>[];
                        for (final g in all) {
                          if (_selected.contains(g.id)) ordered.add(g.id);
                        }
                        for (final id in _selected) {
                          if (!ordered.contains(id)) ordered.add(id);
                        }
                        Navigator.of(context).pop(ordered);
                      },
                      child: const Text(
                        'Tiếp tục',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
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

class _GroupPickRow extends StatelessWidget {
  const _GroupPickRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ProductGroupItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brown = AppColors.brandBrown;
    return Material(
      color: selected ? AppColors.brandRowSelected : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? brown.withOpacity(0.35) : Colors.grey.shade300,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: selected
                    ? brown.withOpacity(0.15)
                    : Colors.grey.shade200,
                child: Icon(
                  Icons.widgets_rounded,
                  color: selected ? brown : AppColors.textPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: selected ? brown : AppColors.textPrimary,
                  ),
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_box_rounded,
                  color: brown,
                  size: 28,
                )
              else
                Icon(
                  Icons.add_rounded,
                  color: Colors.grey.shade400,
                  size: 28,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<List<String>?> showSelectProductGroupSheet(
  BuildContext context,
  List<String> initialIds,
) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => SelectProductGroupSheet(
      initialSelectedIds: initialIds,
    ),
  );
}

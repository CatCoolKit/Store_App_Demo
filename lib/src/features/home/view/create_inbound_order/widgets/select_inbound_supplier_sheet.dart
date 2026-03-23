import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/data/supplier_store.dart';
import 'package:store_app_demo/src/features/products/model/supplier_item.dart';

class SelectInboundSupplierSheet extends StatefulWidget {
  const SelectInboundSupplierSheet({
    super.key,
    this.initialSupplierId,
  });

  final String? initialSupplierId;

  @override
  State<SelectInboundSupplierSheet> createState() => _SelectInboundSupplierSheetState();
}

class _SelectInboundSupplierSheetState extends State<SelectInboundSupplierSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchApplied = '';
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSupplierId;
  }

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

  List<SupplierItem> _filter(List<SupplierItem> all) {
    final q = _searchApplied.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((s) {
      return s.name.toLowerCase().contains(q) || s.phone.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height * 0.86;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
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
                          'Chọn nhà cung cấp',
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
                            hintText: 'Tìm kiếm theo tên hoặc số điện thoại',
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
                          Navigator.of(context).pushNamed(RouteNames.addSupplier);
                        },
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ValueListenableBuilder<List<SupplierItem>>(
                    valueListenable: SupplierStore.suppliers,
                    builder: (context, suppliers, _) {
                      final visible = _filter(suppliers);
                      if (visible.isEmpty) {
                        return Center(
                          child: Text(
                            'Không có nhà cung cấp phù hợp',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = visible[index];
                          final selected = item.id == _selectedId;
                          return _SupplierPickRow(
                            item: item,
                            selected: selected,
                            onTap: () {
                              setState(() {
                                _selectedId = item.id;
                              });
                            },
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
                        SupplierItem? picked;
                        for (final s in SupplierStore.suppliers.value) {
                          if (s.id == _selectedId) {
                            picked = s;
                            break;
                          }
                        }
                        Navigator.of(context).pop(picked);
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

class _SupplierPickRow extends StatelessWidget {
  const _SupplierPickRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final SupplierItem item;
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
                backgroundColor: selected ? brown.withOpacity(0.15) : Colors.grey.shade200,
                child: Icon(
                  Icons.local_shipping_rounded,
                  color: selected ? brown : AppColors.textPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                        color: selected ? brown : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      item.phone.isEmpty ? 'Không có số điện thoại' : item.phone,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? brown : Colors.grey.shade500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<SupplierItem?> showSelectInboundSupplierSheet(
  BuildContext context, {
  String? initialSupplierId,
}) {
  return showModalBottomSheet<SupplierItem?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => SelectInboundSupplierSheet(
      initialSupplierId: initialSupplierId,
    ),
  );
}

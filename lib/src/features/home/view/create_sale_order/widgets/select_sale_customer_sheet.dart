import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/customers/data/customer_store.dart';
import 'package:store_app_demo/src/features/customers/model/customer_item.dart';

class SelectSaleCustomerSheet extends StatefulWidget {
  const SelectSaleCustomerSheet({super.key, this.initialCustomerId});

  final String? initialCustomerId;

  @override
  State<SelectSaleCustomerSheet> createState() => _SelectSaleCustomerSheetState();
}

class _SelectSaleCustomerSheetState extends State<SelectSaleCustomerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchApplied = '';
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialCustomerId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runSearch() {
    setState(() {
      _searchApplied = _searchController.text.trim().toLowerCase();
    });
  }

  List<CustomerItem> _filter(List<CustomerItem> all) {
    if (_searchApplied.isEmpty) return all;
    return all.where((c) {
      return c.name.toLowerCase().contains(_searchApplied) ||
          c.phone.toLowerCase().contains(_searchApplied);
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
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                  child: Row(
                    children: [
                      const SizedBox(width: 40),
                      const Expanded(
                        child: Text(
                          'Chọn khách hàng',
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
                            hintText: 'Tìm kiếm theo tên hoặc SĐT',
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
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 0),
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
                          Navigator.of(context).pushNamed(RouteNames.addCustomer);
                        },
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ValueListenableBuilder<List<CustomerItem>>(
                    valueListenable: CustomerStore.customers,
                    builder: (context, customers, _) {
                      final visible = _filter(customers);
                      if (visible.isEmpty) {
                        return Center(
                          child: Text(
                            'Không có khách hàng phù hợp',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        itemCount: visible.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = visible[index];
                          final selected = item.id == _selectedId;
                          return _CustomerPickRow(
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
                        CustomerItem? picked;
                        for (final c in CustomerStore.customers.value) {
                          if (c.id == _selectedId) {
                            picked = c;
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

class _CustomerPickRow extends StatelessWidget {
  const _CustomerPickRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final CustomerItem item;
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
                backgroundColor:
                    selected ? brown.withOpacity(0.15) : Colors.grey.shade200,
                child: Icon(
                  Icons.people_alt_rounded,
                  color: selected ? brown : Colors.grey.shade600,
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
                        fontSize: 16,
                        color: selected ? brown : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.phone.isEmpty
                          ? 'Không có SĐT'
                          : item.phone,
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

Future<CustomerItem?> showSelectSaleCustomerSheet(
  BuildContext context, {
  String? initialCustomerId,
}) {
  return showModalBottomSheet<CustomerItem?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => SelectSaleCustomerSheet(
      initialCustomerId: initialCustomerId,
    ),
  );
}


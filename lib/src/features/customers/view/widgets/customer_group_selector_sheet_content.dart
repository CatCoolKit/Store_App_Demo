import 'package:flutter/material.dart';

import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/core/utils/app_toast.dart';
import 'package:store_app_demo/src/features/customers/data/customer_group_store.dart';
import 'package:store_app_demo/src/features/customers/model/customer_group_item.dart';

class CustomerGroupSelectorSheetContent extends StatefulWidget {
  const CustomerGroupSelectorSheetContent({
    super.key,
    required this.onAddGroup,
  });

  final Future<void> Function() onAddGroup;

  @override
  State<CustomerGroupSelectorSheetContent> createState() =>
      _CustomerGroupSelectorSheetContentState();
}

class _CustomerGroupSelectorSheetContentState
    extends State<CustomerGroupSelectorSheetContent> {
  String _sheetQuery = '';
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runSearch() {
    setState(() {
      _sheetQuery = _searchController.text.trim().toLowerCase();
    });
  }

  Future<void> _editGroup(CustomerGroupItem group) async {
    final controller = TextEditingController(text: group.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Sửa nhóm khách hàng'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Nhập tên nhóm',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(''),
              child: const Text('Huỷ'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );

    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return;
    CustomerGroupStore.update(
      CustomerGroupItem(id: group.id, name: trimmed),
    );
    AppToast.showSuccess(context, 'Đã sửa nhóm khách hàng');
    setState(() {});
  }

  Future<void> _deleteGroup(CustomerGroupItem group) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Xóa nhóm khách hàng'),
          content: Text('Bạn có chắc muốn xóa "${group.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Huỷ'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (ok != true) return;
    CustomerGroupStore.remove(group.id);
    AppToast.showSuccess(context, 'Đã xóa nhóm khách hàng');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final groups = CustomerGroupStore.groups.value;
    final filtered = groups.where((g) {
      return _sheetQuery.isEmpty ||
          g.name.toLowerCase().contains(_sheetQuery);
    }).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Nhóm khách hàng',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      await widget.onAddGroup();
                      if (!mounted) return;
                      setState(() {});
                    },
                    icon: const Icon(Icons.add_circle_rounded),
                    tooltip: 'Thêm nhóm',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) {
                  FocusScope.of(context).unfocus();
                  _runSearch();
                },
                decoration: InputDecoration(
                  hintText: 'Tìm nhóm...',
                  prefixIcon: IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      _runSearch();
                    },
                    icon: const Icon(Icons.search_rounded),
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceAlt,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final g = filtered[index];
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: ListTile(
                      title: Text(
                        g.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert_rounded),
                        onSelected: (value) async {
                          if (value == 'edit') {
                            await _editGroup(g);
                          } else if (value == 'delete') {
                            await _deleteGroup(g);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem<String>(
                            value: 'edit',
                            child: Text('Sửa'),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Text('Xóa'),
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).maybePop();
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/data/product_group_store.dart';
import 'package:store_app_demo/src/features/products/view/add_product/add_product_field_decorations.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/select_product_group_sheet.dart';

class AddProductGroupSection extends StatelessWidget {
  const AddProductGroupSection({
    super.key,
    required this.selectedGroupIds,
    required this.onGroupsChanged,
  });

  final List<String> selectedGroupIds;
  final ValueChanged<List<String>> onGroupsChanged;

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showSelectProductGroupSheet(
      context,
      List<String>.from(selectedGroupIds),
    );
    if (picked != null && context.mounted) {
      onGroupsChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Nhóm hàng', style: labelStyle),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: ProductGroupStore.groups,
          builder: (context, groups, _) {
            final nameById = {for (final g in groups) g.id: g.name};
            return Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: AddProductFieldDecorations.outline().copyWith(
                  suffixIcon: IconButton(
                    onPressed: () => _openSheet(context),
                    icon: const Icon(Icons.arrow_drop_down_rounded),
                  ),
                ),
                child: selectedGroupIds.isEmpty
                    ? InkWell(
                        onTap: () => _openSheet(context),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              'Chọn nhóm hàng',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: selectedGroupIds.map((id) {
                          final label = nameById[id] ?? id;
                          return InputChip(
                            label: Text(label),
                            backgroundColor: AppColors.brandChipBg,
                            labelStyle: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            deleteIconColor: AppColors.brandBrown,
                            onDeleted: () {
                              final next = List<String>.from(selectedGroupIds)
                                ..remove(id);
                              onGroupsChanged(next);
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                      ),
              ),
            );
          },
        ),
      ],
    );
  }
}

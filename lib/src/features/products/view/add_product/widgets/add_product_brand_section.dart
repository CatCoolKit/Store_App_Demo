import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/data/brand_store.dart';
import 'package:store_app_demo/src/features/products/view/add_product/add_product_field_decorations.dart';
import 'package:store_app_demo/src/features/products/view/add_product/widgets/select_product_brands_sheet.dart';

class AddProductBrandSection extends StatelessWidget {
  const AddProductBrandSection({
    super.key,
    required this.selectedBrandIds,
    required this.onBrandsChanged,
  });

  final List<String> selectedBrandIds;
  final ValueChanged<List<String>> onBrandsChanged;

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showSelectProductBrandsSheet(
      context,
      List<String>.from(selectedBrandIds),
    );
    if (picked != null && context.mounted) {
      onBrandsChanged(picked);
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
        Text('Nhãn hiệu', style: labelStyle),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: BrandStore.brands,
          builder: (context, brands, _) {
            final nameById = {for (final b in brands) b.id: b.name};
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
                child: selectedBrandIds.isEmpty
                    ? InkWell(
                        onTap: () => _openSheet(context),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              'Chọn nhãn hiệu',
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
                        children: selectedBrandIds.map((id) {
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
                              final next = List<String>.from(selectedBrandIds)
                                ..remove(id);
                              onBrandsChanged(next);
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

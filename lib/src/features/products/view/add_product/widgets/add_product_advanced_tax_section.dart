import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/view/add_product/add_product_field_decorations.dart';

class AddProductAdvancedTaxSection extends StatelessWidget {
  const AddProductAdvancedTaxSection({
    super.key,
    required this.taxRateController,
    required this.vatGtgtController,
    required this.tncnController,
    required this.industryValue,
    required this.taxReductionValue,
    required this.industryOptions,
    required this.taxReductionOptions,
    required this.onIndustryChanged,
    required this.onTaxReductionChanged,
  });

  final TextEditingController taxRateController;
  final TextEditingController vatGtgtController;
  final TextEditingController tncnController;
  final String? industryValue;
  final String taxReductionValue;
  final List<String> industryOptions;
  final List<String> taxReductionOptions;
  final ValueChanged<String?> onIndustryChanged;
  final ValueChanged<String?> onTaxReductionChanged;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Thuế nâng cao (Hộ kinh doanh)', style: labelStyle),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: industryValue,
          isExpanded: true,
          decoration: AddProductFieldDecorations.outline(
            hintText: 'Chọn ngành nghề',
            labelText: 'Ngành nghề',
          ).copyWith(
            suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
          items: List.generate(industryOptions.length, (index) {
            final e = industryOptions[index];
            final isLast = index == industryOptions.length - 1;
            return DropdownMenuItem<String>(
              value: e,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: isLast
                      ? null
                      : Border(
                          bottom: BorderSide(color: Colors.grey.shade300),
                        ),
                ),
                child: Text(e),
              ),
            );
          }),
          onChanged: onIndustryChanged,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: taxRateController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                decoration: AddProductFieldDecorations.outline(
                  labelText: 'Tỉ lệ % tính thuế',
                  hintText: '0',
                  suffixText: '%',
                ),
                readOnly: true,
                showCursor: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: taxReductionValue,
                isExpanded: true,
                decoration: AddProductFieldDecorations.outline(
                  labelText: '% Giảm thuế',
                ).copyWith(
                  suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                ),
                items: taxReductionOptions
                    .map(
                      (e) => DropdownMenuItem<String>(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
                onChanged: onTaxReductionChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: vatGtgtController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                decoration: AddProductFieldDecorations.outline(
                  labelText: '% Thuế GTGT',
                  hintText: '0',
                  suffixText: '%',
                ),
                readOnly: true,
                showCursor: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: tncnController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                decoration: AddProductFieldDecorations.outline(
                  labelText: '% Thuế TNCN',
                  hintText: '0',
                  suffixText: '%',
                ),
                readOnly: true,
                showCursor: false,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/view/add_product/add_product_field_decorations.dart';

class AddProductPricingSection extends StatelessWidget {
  const AddProductPricingSection({
    super.key,
    required this.costController,
    required this.retailController,
    required this.wholesaleController,
    required this.discountController,
    required this.vatController,
    required this.commissionController,
    required this.discountPercentMode,
    required this.commissionPercentMode,
    required this.onDiscountModeChanged,
    required this.onCommissionModeChanged,
  });

  final TextEditingController costController;
  final TextEditingController retailController;
  final TextEditingController wholesaleController;
  final TextEditingController discountController;
  final TextEditingController vatController;
  final TextEditingController commissionController;
  final bool discountPercentMode;
  final bool commissionPercentMode;
  final ValueChanged<bool> onDiscountModeChanged;
  final ValueChanged<bool> onCommissionModeChanged;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        );

    Widget priceRow() {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: costController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              decoration: AddProductFieldDecorations.outline(
                labelText: 'Giá nhập',
                hintText: '0',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: retailController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              decoration: AddProductFieldDecorations.outline(
                labelText: 'Giá bán lẻ',
                hintText: '0',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: wholesaleController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              decoration: AddProductFieldDecorations.outline(
                labelText: 'Giá buôn',
                hintText: '0',
              ),
            ),
          ),
        ],
      );
    }

    Widget discountBlock() {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: discountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              decoration: AddProductFieldDecorations.outline(
                labelText: 'Chiết khấu',
                hintText: '0',
              ),
            ),
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(value: true, label: Text('%')),
                ButtonSegment<bool>(value: false, label: Text('đ')),
              ],
              selected: {discountPercentMode},
              onSelectionChanged: (Set<bool> next) {
                if (next.isEmpty) return;
                onDiscountModeChanged(next.first);
              },
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                foregroundColor: WidgetStateProperty.resolveWith((s) {
                  if (s.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return AppColors.textPrimary;
                }),
                backgroundColor: WidgetStateProperty.resolveWith((s) {
                  if (s.contains(WidgetState.selected)) {
                    return AppColors.primary;
                  }
                  return Colors.white;
                }),
              ),
            ),
          ),
        ],
      );
    }

    Widget commissionBlock() {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: commissionController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              decoration: AddProductFieldDecorations.outline(
                labelText: 'Hoa hồng',
                hintText: '0',
              ),
            ),
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(value: true, label: Text('%')),
                ButtonSegment<bool>(value: false, label: Text('đ')),
              ],
              selected: {commissionPercentMode},
              onSelectionChanged: (Set<bool> next) {
                if (next.isEmpty) return;
                onCommissionModeChanged(next.first);
              },
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                foregroundColor: WidgetStateProperty.resolveWith((s) {
                  if (s.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return AppColors.textPrimary;
                }),
                backgroundColor: WidgetStateProperty.resolveWith((s) {
                  if (s.contains(WidgetState.selected)) {
                    return AppColors.primary;
                  }
                  return Colors.white;
                }),
              ),
            ),
          ),
        ],
      );
    }

    Widget vatField() {
      return TextField(
        controller: vatController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
        ],
        decoration: AddProductFieldDecorations.outline(
          labelText: 'VAT',
          hintText: '0',
          suffixText: '%',
        ),
      );
    }

    Widget discountRows() {
      return LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 420;
          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                discountBlock(),
                const SizedBox(height: 12),
                vatField(),
                const SizedBox(height: 12),
                commissionBlock(),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: discountBlock()),
                  const SizedBox(width: 8),
                  Expanded(child: vatField()),
                ],
              ),
              const SizedBox(height: 12),
              commissionBlock(),
            ],
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Giá sản phẩm (VNĐ)', style: labelStyle),
        const SizedBox(height: 12),
        priceRow(),
        const SizedBox(height: 12),
        discountRows(),
      ],
    );
  }
}

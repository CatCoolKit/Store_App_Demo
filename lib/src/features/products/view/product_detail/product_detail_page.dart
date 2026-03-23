import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
import 'package:store_app_demo/src/features/products/data/brand_store.dart';
import 'package:store_app_demo/src/features/products/data/product_group_store.dart';
import 'package:store_app_demo/src/features/products/data/product_store.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';
import 'package:store_app_demo/src/features/products/view/add_product/add_product_page.dart';
import 'package:store_app_demo/src/features/products/view/product_detail/widgets/product_detail_info_row.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    super.key,
    required this.item,
  });

  final ProductItem item;

  String _money(int value) {
    final raw = value.toString();
    final buf = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final reverse = raw.length - i;
      buf.write(raw[i]);
      if (reverse > 1 && reverse % 3 == 1) {
        buf.write('.');
      }
    }
    return '${buf.toString()} đ';
  }

  Widget _sectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 120,
          height: 3,
          color: Colors.grey.shade700,
        ),
      ],
    );
  }

  ProductItem _resolveLive(ProductItem fallback) {
    for (final p in ProductStore.products.value) {
      if (p.id == fallback.id) return p;
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Chi tiết sản phẩm'),
        actions: [
          IconButton(
            onPressed: () {
              final live = _resolveLive(item);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddProductPage(initialItem: live),
                ),
              );
            },
            icon: const Icon(Icons.edit_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: AnimatedBuilder(
          animation: Listenable.merge([
            ProductStore.products,
            BrandStore.brands,
            ProductGroupStore.groups,
          ]),
          builder: (context, _) {
            var live = item;
            for (final p in ProductStore.products.value) {
              if (p.id == item.id) {
                live = p;
                break;
              }
            }
            final desc = live.description.trim().isEmpty ? 'Không có mô tả' : live.description.trim();
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    live.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'SKU',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 18,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        live.sku,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'Đơn vị tính',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 18,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        live.unit,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('Giá'),
                  const SizedBox(height: 10),
                  ProductDetailInfoRow(label: 'Giá nhập', value: _money(live.costPrice)),
                  ProductDetailInfoRow(
                    label: 'Giá bán',
                    value: '${_money(live.wholesalePrice)} - ${_money(live.retailPrice)}',
                  ),
                  ProductDetailInfoRow(
                    label: 'Chiết khấu bán hàng',
                    value: '${live.discount.toStringAsFixed(0)}%',
                  ),
                  ProductDetailInfoRow(
                    label: 'Giá vốn trung bình',
                    value: _money(live.costPrice > 0 ? live.costPrice : live.retailPrice),
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('Chi tiết'),
                  const SizedBox(height: 10),
                  ProductDetailInfoRow(label: 'Kho', value: '${live.stock}'),
                  ProductDetailInfoRow(label: 'Tạo lúc', value: live.createdAt),
                  ProductDetailInfoRow(label: 'Cập nhật', value: live.updatedAt),
                  const SizedBox(height: 16),
                  _sectionTitle('Nhãn hiệu'),
                  const SizedBox(height: 10),
                  live.brandIds.isEmpty
                      ? Text(
                          'Không có nhãn hiệu',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 16,
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: live.brandIds.map((id) {
                            final n = BrandStore.nameById(id) ?? id;
                            return Chip(
                              label: Text(
                                n,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              backgroundColor: AppColors.brandChipBg,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            );
                          }).toList(),
                        ),
                  const SizedBox(height: 16),
                  _sectionTitle('Nhóm hàng'),
                  const SizedBox(height: 10),
                  live.groupIds.isEmpty
                      ? Text(
                          'Không có nhóm hàng',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 16,
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: live.groupIds.map((id) {
                            final n = ProductGroupStore.nameById(id) ?? id;
                            return Chip(
                              label: Text(
                                n,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              backgroundColor: AppColors.brandChipBg,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            );
                          }).toList(),
                        ),
                  const SizedBox(height: 16),
                  _sectionTitle('Mô tả'),
                  const SizedBox(height: 10),
                  Text(
                    desc,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('Ảnh'),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Không có hình ảnh',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:store_app_demo/src/features/products/model/product_item.dart';
import 'package:store_app_demo/src/features/products/view/widgets/product_list_item.dart';

class ProductListView extends StatelessWidget {
  const ProductListView({
    super.key,
    required this.items,
    this.physics,
  });

  final List<ProductItem> items;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: physics,
      itemCount: items.length,
      itemBuilder: (context, index) {
        return ProductListItem(item: items[index]);
      },
    );
  }
}

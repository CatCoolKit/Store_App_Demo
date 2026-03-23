import 'package:flutter/material.dart';

class ProductSearchSortSection extends StatelessWidget {
  const ProductSearchSortSection({
    super.key,
    required this.totalCount,
    required this.searchController,
    required this.onSearchSubmit,
    required this.sortType,
    required this.sortOptions,
    required this.onSortChanged,
  });

  final int totalCount;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchSubmit;
  final String sortType;
  final List<String> sortOptions;
  final ValueChanged<String?> onSortChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: searchController,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) {
            FocusScope.of(context).unfocus();
            onSearchSubmit(searchController.text);
          },
          decoration: InputDecoration(
            hintText: 'Tìm kiếm sản phẩm...',
            prefixIcon: IconButton(
              onPressed: () {
                FocusScope.of(context).unfocus();
                onSearchSubmit(searchController.text);
              },
              icon: const Icon(Icons.search_rounded),
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              'Tổng số lượng: $totalCount',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: sortType,
                  icon: const Icon(Icons.expand_more_rounded),
                  items: sortOptions
                      .map(
                        (item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: onSortChanged,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

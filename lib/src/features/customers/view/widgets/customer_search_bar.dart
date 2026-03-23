import 'package:flutter/material.dart';

class CustomerSearchBar extends StatelessWidget {
  const CustomerSearchBar({
    super.key,
    required this.controller,
    required this.onSubmittedQuery,
    required this.onPressedSearch,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmittedQuery;
  final VoidCallback onPressedSearch;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) {
        FocusScope.of(context).unfocus();
        onSubmittedQuery(controller.text.trim());
      },
      decoration: InputDecoration(
        hintText: 'Mã KH, tên hoặc số điện thoại',
        filled: true,
        fillColor: Colors.white,
        prefixIcon: IconButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            onPressedSearch();
          },
          icon: const Icon(Icons.search_rounded),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}


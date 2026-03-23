import 'package:flutter/material.dart';

import 'package:store_app_demo/src/features/customers/model/customer_group_item.dart';

class CustomerGroupChips extends StatelessWidget {
  const CustomerGroupChips({
    super.key,
    required this.groups,
    required this.selectedGroupId,
    required this.onSelectGroupId,
  });

  final List<CustomerGroupItem> groups;
  final String? selectedGroupId;
  final ValueChanged<String?> onSelectGroupId;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: selectedGroupId == null,
                label: const Text('Tất cả'),
                onSelected: (_) => onSelectGroupId(null),
              ),
            ),
            for (final g in groups)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: selectedGroupId == g.id,
                  label: Text(g.name),
                  onSelected: (selected) {
                    if (!selected) return;
                    onSelectGroupId(g.id);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

Future<void> showOrderSortBottomSheet({
  required BuildContext context,
  required String? selectedSort,
  required List<String> sortOptions,
  required ValueChanged<String?> onSortChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (context) {
      String? tempSelected = selectedSort;

      return StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.75,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  SizedBox(
                    height: 52,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                        const Center(
                          child: Text(
                            'Sắp xếp theo',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (tempSelected != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                setSheetState(() {
                                  tempSelected = null;
                                });
                                onSortChanged(null);
                              },
                              icon: const Icon(Icons.restart_alt_rounded, size: 18),
                              label: const Text('Đặt lại'),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      itemCount: sortOptions.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final option = sortOptions[index];
                        return RadioListTile<String>(
                          value: option,
                          groupValue: tempSelected,
                          activeColor: AppColors.secondary,
                          title: Text(option),
                          selected: option == tempSelected,
                          onChanged: (value) {
                            setSheetState(() {
                              tempSelected = value;
                            });
                            onSortChanged(value);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

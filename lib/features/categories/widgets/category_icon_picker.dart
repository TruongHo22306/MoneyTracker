import 'package:flutter/material.dart';

import '../../../core/utils/category_icon_helper.dart';

class CategoryIconPicker extends StatelessWidget {
  final String selectedIconKey;
  final ValueChanged<String> onChanged;

  const CategoryIconPicker({
    super.key,
    required this.selectedIconKey,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: CategoryIconHelper.supportedIconKeys.map((iconKey) {
        final isSelected = iconKey == selectedIconKey;

        return ChoiceChip(
          selected: isSelected,
          avatar: Icon(CategoryIconHelper.getIconByKey(iconKey), size: 18),
          label: Text(CategoryIconHelper.getIconLabel(iconKey)),
          onSelected: (_) {
            onChanged(iconKey);
          },
        );
      }).toList(),
    );
  }
}

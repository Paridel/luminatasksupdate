import 'package:flutter/material.dart';

class CategoryChip extends StatelessWidget {

  final Map<String, dynamic> category;
  final bool selected;
  final Function(bool) onSelected;

  const CategoryChip({
    super.key,
    required this.category,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: FilterChip(
        label: Text(category['name']),
        selected: selected,
        onSelected: onSelected,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Color.fromARGB(255, 249, 4, 4), width: 0.8),
        ),
        backgroundColor: Color(category['color']).withOpacity(0.2),
        labelStyle: TextStyle(
          color: selected ? Theme.of(context).colorScheme.onPrimary : null,
        ),
        selectedColor: Color(category['color']),
      ),
    );
  }
}

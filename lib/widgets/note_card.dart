import 'package:flutter/material.dart';

class NoteCard extends StatelessWidget {

  final Map<String, dynamic> note;
  final Map<String, dynamic> category;
  final VoidCallback onTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      borderOnForeground: true,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color.fromARGB(255, 0, 33, 84), width: 0.8),
      ),
      color: Colors.white,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ListTile(
        title: Text(
          note['title'],
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        subtitle: Text(
          note['description'] ?? '',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Color(category['color']).withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            category['name'],
            style: TextStyle(color: Color(category['color']), fontSize: 12),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

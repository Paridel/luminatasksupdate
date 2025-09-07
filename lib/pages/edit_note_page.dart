import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class EditNotePage extends StatefulWidget {
  final Map<String, dynamic> note;
  final List<Map<String, dynamic>> categories;
  final VoidCallback onNoteUpdated;
  final VoidCallback onNoteDeleted;

  const EditNotePage({
    super.key,
    required this.note,
    required this.categories,
    required this.onNoteUpdated,
    required this.onNoteDeleted,
  });

  @override
  State<EditNotePage> createState() => _EditNotePageState();
}

class _EditNotePageState extends State<EditNotePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late int? _selectedCategoryId;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note['title']);
    _descriptionController = TextEditingController(
      text: widget.note['description'] ?? '',
    );
    _selectedCategoryId = widget.note['categoryId'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Color.fromARGB(255, 255, 164, 15)),
        title: const Text(
          'Modifier la note',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 255, 164, 15),
          ),
        ),
        backgroundColor: Color.fromARGB(255, 0, 32, 85),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            color: Color.fromARGB(255, 255, 164, 15),
            onPressed: _deleteNote,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            color: Color.fromARGB(255, 255, 164, 15),
            onPressed: _updateNote,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'Catégorie',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                value: _selectedCategoryId,
                items:
                    widget.categories.map((category) {
                      return DropdownMenuItem<int>(
                        value: category['id'],
                        child: Text(category['name']),
                      );
                    }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategoryId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Veuillez sélectionner une catégorie';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Titre',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un titre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        side: const BorderSide(
                          color: Color.fromARGB(255, 255, 180, 9),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'Annuler',
                        style: TextStyle(color: Color.fromARGB(255, 0, 33, 84)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _updateNote,
                      icon: const Icon(
                        Icons.add,
                        color: Color.fromARGB(255, 255, 180, 9),
                      ),
                      label: const Text(
                        'Enregistrer',
                        style: TextStyle(
                          color: Color.fromARGB(255, 255, 180, 9),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 0, 33, 84),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateNote() async {
    if (_formKey.currentState!.validate()) {
      await _dbHelper.updateNote({
        'id': widget.note['id'],
        'title': _titleController.text,
        'description': _descriptionController.text,
        'categoryId': _selectedCategoryId,
      });

      widget.onNoteUpdated();
      Navigator.pop(context);
    }
  }

  void _deleteNote() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirmation'),
            content: const Text(
              'Êtes-vous sûr de vouloir supprimer cette note ?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Supprimer'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      await _dbHelper.deleteNote(widget.note['id']);
      widget.onNoteDeleted();
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

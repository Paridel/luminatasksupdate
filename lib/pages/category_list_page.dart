import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _categories = [];

  final List<Color> availableColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final categories = await _dbHelper.getCategories();
    setState(() {
      _categories = categories;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Color.fromARGB(255, 255, 164, 15)),
        title: const Text(
          'Catégories',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 255, 164, 15),
          ),
        ),
        backgroundColor: Color.fromARGB(255, 0, 32, 85),
      ),
      body:

          _categories.isEmpty
              ? const Center(child: Text('Aucune catégorie'))
              : ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return Card(
                    margin: const EdgeInsets.all(6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(
                        color: Color.fromARGB(255, 0, 33, 84),
                        width: 0.8,
                      ),
                    ),
                    color: Colors.white,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Color(category['color']),
                        child: Text(
                          category['name'][0],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(category['name']),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            color: Color.fromARGB(255, 0, 33, 84),
                            onPressed: () => _editCategory(category),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            color: Color.fromARGB(255, 255, 180, 9),
                            onPressed: () => _deleteCategory(category['id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCategory,
        backgroundColor: Color.fromARGB(255, 255, 164, 15),
        child: const Icon(Icons.add, color: Color.fromARGB(255, 0, 33, 84)),
      ),
    );
  }

  void _addCategory() {
    final nameController = TextEditingController();
    Color selectedColor = availableColors.first;

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text('Nouvelle catégorie'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nom',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<Color>(
                      value: selectedColor,
                      items:
                          availableColors.map((color) {
                            return DropdownMenuItem<Color>(
                              value: color,
                              child: Container(
                                width: 20,
                                height: 20,
                                color: color,
                              ),
                            );
                          }).toList(),
                      onChanged: (color) {
                        setState(() {
                          selectedColor = color!;
                        });
                      },
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                  TextButton(
                    onPressed: () async {
                      if (nameController.text.isNotEmpty) {
                        await _dbHelper.insertCategory({
                          'name': nameController.text,
                          'color': selectedColor.value,
                        });
                        _loadCategories();
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Ajouter'),
                  ),
                ],
              );
            },
          ),
    );
  }

  void _editCategory(Map<String, dynamic> category) {
    final nameController = TextEditingController(text: category['name']);
    Color categoryColor = Color(category['color']);

    // Trouver la couleur correspondante dans la liste disponible
    Color selectedColor = availableColors.firstWhere(
      (color) => color.value == categoryColor.value,
      orElse: () => availableColors.first, // Fallback si aucune correspondance
    );

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text('Modifier la catégorie'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nom',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<Color>(
                      value: selectedColor,
                      items:
                          availableColors.map((color) {
                            return DropdownMenuItem<Color>(
                              value: color,
                              child: Container(
                                width: 20,
                                height: 20,
                                color: color,
                              ),
                            );
                          }).toList(),
                      onChanged: (color) {
                        setState(() {
                          selectedColor = color!;
                        });
                      },
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                  TextButton(
                    onPressed: () async {
                      if (nameController.text.isNotEmpty) {
                        await _dbHelper.updateCategory({
                          'id': category['id'],
                          'name': nameController.text,
                          'color': selectedColor.value,
                        });
                        _loadCategories();
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Modifier'),
                  ),
                ],
              );
            },
          ),
    );
  }

  void _deleteCategory(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirmation'),
            content: const Text(
              'Êtes-vous sûr de vouloir supprimer cette catégorie ?',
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
      await _dbHelper.deleteCategory(id);
      _loadCategories();
    }
  }
}

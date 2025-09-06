import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../pages/add_note_page.dart';
import '../pages/category_list_page.dart';
import '../pages/settings_page.dart';
import '../pages/login_page.dart';
import '../pages/edit_note_page.dart';
import '../widgets/note_card.dart';

class HomePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _notes = [];
  List<Map<String, dynamic>> _categories = [];
  int? _selectedCategoryId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadCategories();
    await _loadNotes();
  }

  Future<void> _loadCategories() async {
    final categories = await _dbHelper.getCategories();
    setState(() {
      _categories = categories;
    });
  }

  Future<void> _loadNotes() async {
    final notes = await _dbHelper.getNotes(
      widget.user['id'],
      categoryId: _selectedCategoryId,
      search: _searchQuery.isNotEmpty ? _searchQuery : null,
    );
    setState(() {
      _notes = notes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: Color.fromARGB(255, 0, 32, 85),
        title: const Text(
          'Lumina Tasks',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 255, 164, 15),
          ),
        ),
        leading: Builder(
          builder: (context) {
            return Image.asset(
              'assets/images/leading.png',
              fit: BoxFit.contain,
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            color: Colors.white,
            tooltip: 'Catégories',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoryListPage(),
                ),
              ).then((_) => _loadCategories());
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            color: Colors.white,
            tooltip: 'Paramètres',
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsPage(user: widget.user),
                ),
              );
              if (result == true) {
                _loadNotes();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            color: Color.fromARGB(255,  255, 164, 15),
            tooltip: 'Déconnexion',
            onPressed: () {
              _logout();
            },
          ),

        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher une note...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
                _loadNotes();
              },
            ),
          ),

          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              children: [

                Padding(
                  padding: const EdgeInsets.only(right: 4.0),
                  child: FilterChip(
                    side: BorderSide.none,
                    label: const Text('Toutes', style: TextStyle(fontSize: 14),),
                    selected: _selectedCategoryId == null,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategoryId = null;
                      });
                      _loadNotes();
                    },
                    backgroundColor: Colors.grey.withOpacity(0.2),
                    selectedColor: Colors.grey,
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  ),
                ),

                ..._categories
                    .map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 4.0),
                        child: FilterChip(
                          side: BorderSide.none,
                          label: Text(
                            category['name'],
                            style: TextStyle(
                              fontSize: 14,
                              color:
                                  _selectedCategoryId == category['id']
                                      ? Theme.of(context).colorScheme.onPrimary
                                      : null,
                            ),
                          ),
                          selected: _selectedCategoryId == category['id'],
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategoryId =
                                  selected ? category['id'] : null;
                            });
                            _loadNotes();
                          },
                          backgroundColor: Color(
                            category['color'],
                          ).withOpacity(0.2),
                          selectedColor: Color(category['color']),
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        ),
                      ),
                    )
                    .toList(),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child:
                _notes.isEmpty
                    ? const Center(
                      child: Text(
                        'Aucune note disponible !',
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 33, 84),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                    : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (context, index) {
                        final note = _notes[index];
                        final category = _categories.firstWhere(
                          (cat) => cat['id'] == note['categoryId'],
                          orElse:
                              () => {
                                'name': 'Inconnue',
                                'color': Colors.grey.value,
                              },
                        );

                        return NoteCard(
                          note: note,
                          category: category,
                          onTap: () {
                            _showNoteDetails(note);
                          },
                        );
                      },
                    ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (_categories.isEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CategoryListPage()),
            ).then((_) => _loadCategories());
          } else {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddNotePage(categories: _categories),
              ),
            );
            if (result == true) {
              _loadNotes();
            }
          }
        },
        backgroundColor: Color.fromARGB(255, 255, 164, 15),
        child: const Icon(Icons.add, color: Color.fromARGB(255, 0, 33, 84)),
      ),
    );
  }

  void _showNoteDetails(Map<String, dynamic> note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => EditNotePage(
              note: note,
              categories: _categories,
              onNoteUpdated: () {
                _loadNotes();
              },
              onNoteDeleted: () {
                _loadNotes();
              },
            ),
      ),
    );
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('userId');
    await prefs.remove('userFirstName');
    await prefs.remove('userLastName');
    await prefs.remove('userEmail');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }
}

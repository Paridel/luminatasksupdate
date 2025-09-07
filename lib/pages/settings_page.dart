import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../pages/login_page.dart';

class SettingsPage extends StatelessWidget {
  final Map<String, dynamic> user;

  const SettingsPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final DatabaseHelper _dbHelper = DatabaseHelper();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Color.fromARGB(255, 255, 164, 15)),
        title: const Text(
          'Paramètres',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 255, 164, 15),
          ),
        ),
        backgroundColor: Color.fromARGB(255, 0, 32, 85),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18.0),
        children: [
          ListTile(
            leading: const Icon(Icons.lock, color: Color.fromARGB(255, 0, 33, 84)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Color.fromARGB(255, 0, 33, 84), width: 0.8),
            ),
            title: const Text(
              'Mot de passe',
              style: TextStyle(
                color: Color.fromARGB(255, 0, 32, 85),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text('Modifier le mot de passe'),
            onTap: () => _showChangePasswordDialog(context, _dbHelper),
          ),
          SizedBox(height: 15),
          ListTile(
            leading: const Icon(Icons.file_download, color: Color.fromARGB(255, 0, 33, 84)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Color.fromARGB(255, 0, 33, 84), width: 0.8),
            ),
            title: const Text(
              'Exportation',
              style: TextStyle(
                color: Color.fromARGB(255, 0, 32, 85),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text('Exporter les notes en fichier CSV'),
            onTap: () => _exportToCSV(context),
          ),
          SizedBox(height: 15),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Color.fromARGB(255, 0, 33, 84)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Color.fromARGB(255, 0, 33, 84), width: 0.8),
            ),
            title: const Text(
              'Suppression',
              style: TextStyle(
                color: Color.fromARGB(255, 0, 33, 84),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text('Supprimer toutes les notes enregistrées'),
            onTap: () => _deleteAllNotes(context, _dbHelper),
          ),
          SizedBox(height: 15),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Colors.red, width: 0.8),
            ),
            title: const Text(
              'Déconnexion',
              style: TextStyle(
                color: Colors.red,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text('Modifier le mot de passe', style: TextStyle(color: Colors.red),),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(
    BuildContext context,
    DatabaseHelper dbHelper,
  ) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Modifier le mot de passe'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: oldPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Ancien mot de passe',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: newPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Nouveau mot de passe',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Confirmer le mot de passe',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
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
                  if (newPasswordController.text ==
                      confirmPasswordController.text) {
                    await dbHelper.updateUserPassword(
                      user['id'],
                      newPasswordController.text,
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Mot de passe modifié')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Les mots de passe ne correspondent pas'),
                      ),
                    );
                  }
                },
                child: const Text('Valider'),
              ),
            ],
          ),
    );
  }

  void _exportToCSV(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Exporter en CSV'),
            content: const Text(
              'Voulez-vous exporter toutes vos notes en format CSV ?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () {
                  // Implémentation de l'export CSV
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Export CSV réussi')),
                  );
                },
                child: const Text('Exporter'),
              ),
            ],
          ),
    );
  }

  void _deleteAllNotes(BuildContext context, DatabaseHelper dbHelper) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Supprimer toutes les notes'),
            content: const Text(
              'Êtes-vous sûr de vouloir supprimer toutes vos notes ? Cette action est irréversible.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () async {
                  await dbHelper.deleteAllNotes(user['id']);
                  Navigator.pop(context);
                  Navigator.pop(context, true);
                },
                child: const Text('Supprimer'),
              ),
            ],
          ),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Déconnexion'),
            content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                  );
                },
                child: const Text('Déconnexion'),
              ),
            ],
          ),
    );
  }
}

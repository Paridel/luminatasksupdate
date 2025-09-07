import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../pages/login_page.dart';
import '../pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper().initDatabase();

  // Vérifier si l'utilisateur est déjà connecté
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  final userData = {
    'id': prefs.getInt('userId'),
    'firstName': prefs.getString('userFirstName'),
    'lastName': prefs.getString('userLastName'),
    'email': prefs.getString('userEmail'),
  };

  runApp(MyApp(
    isLoggedIn: isLoggedIn,
    user: isLoggedIn ? userData : null,
  ));
}

class MyApp extends StatelessWidget {

  final bool isLoggedIn;
  final Map<String, dynamic>? user;

  const MyApp({super.key, required this.isLoggedIn, this.user});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lumina Tasks',
      theme: ThemeData(
        fontFamily: 'MyCustomFont',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color.fromARGB(255, 0, 32, 85),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color.fromARGB(255, 0, 32, 85),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: isLoggedIn && user != null
          ? HomePage(user: user!)
          : const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
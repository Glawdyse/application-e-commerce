import 'dart:math';

import 'package:essay/utilisateur/widgets/ConfidentialitePage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../widgets/CategoriesWidget.dart';
import '../widgets/ItemsWidget.dart';
import '../widgets/HomeAppBar.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<dynamic> items = []; // Produits récupérés depuis le backend

  @override
  void initState() {
    super.initState();
    fetchData(); // Récupération au chargement
  }

  Future<void> fetchData() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8080/api/items/'),
      );
      if (response.statusCode == 200) {
        setState(() {
          items = json.decode(response.body);
        });
      } else {
        print('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(), // ✅ Drawer violet
      body: SafeArea(
        child: ListView(
          children: [
            const HomeAppBar(), // AppBar stylisée
            Container(
              padding: const EdgeInsets.only(top: 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const CategoriesWidget(),
                  Container(
                    alignment: Alignment.centerLeft,
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: const Text(
                      "Nos produits",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ),
                  ItemsWidget(), // Affiche les produits
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  String username = "Utilisateur";
  String email = "Chargement...";
  Color avatarColor = Colors.purple;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    String savedUsername = prefs.getString("username") ?? "Utilisateur";

    setState(() {
      username = savedUsername;
      avatarColor = Colors.primaries[Random().nextInt(Colors.primaries.length)];
    });

    // Tu peux aussi appeler ton API pour récupérer l’email si besoin
    try {
      final response = await http.get(
        Uri.parse("http://127.0.0.1:8080/api/get_user/$savedUsername/"),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          email = data["email"] ?? "Non défini";
        });
      }
    } catch (e) {
      setState(() {
        email = "Erreur de connexion";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.deepPurple.shade50,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.purple],
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: avatarColor,
                child: Text(
                  username.isNotEmpty ? username[0].toUpperCase() : "?",
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              accountName: Text(username),
              accountEmail: Text(email),
            ),
            ListTile(
              leading: const Icon(Icons.location_on, color: Colors.deepPurple),
              title: const Text("Localisation"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.assignment, color: Colors.deepPurple),
              title: const Text("Compléter formulaire"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip, color: Colors.deepPurple),
              title: const Text("Règles et confidentialité"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ConfidentialitePage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info, color: Colors.deepPurple),
              title: const Text("À propos"),
              onTap: () {
                Navigator.of(context).pop();
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("À propos de TEUKshop"),
                    content: const Text("Application v1.0.0"),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.deepPurple),
              title: const Text("Déconnexion"),
              onTap: () {
                Navigator.pop(context); // ferme le Drawer
                Navigator.pop(context); // revient à la page précédente
              },
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Image.asset("assets/logo.png", height: 50),
            ),
          ],
        ),
      ),
    );
  }
}

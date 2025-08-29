import 'dart:convert';
import 'dart:math';
import 'package:essay/utilisateur/widgets/NotificationsPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../actions/AddProductForm.dart';

class HomeAppBar extends StatefulWidget {
  const HomeAppBar({super.key});

  @override
  State<HomeAppBar> createState() => _HomeAppBarState();
}

class _HomeAppBarState extends State<HomeAppBar> {
  final TextEditingController _searchController = TextEditingController();
  bool _loading = false;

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

    await _fetchUserData(savedUsername);
  }

  Future<void> _fetchUserData(String username) async {
    try {
      final response = await http.get(
        Uri.parse("http://127.0.0.1:8080/api/get_user/$username/"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          email = data["email"] ?? "Non défini";
        });
      } else {
        setState(() {
          email = "Erreur serveur (${response.statusCode})";
        });
      }
    } catch (e) {
      setState(() {
        email = "Erreur de connexion";
      });
    }
  }

  /// Fonction recherche
  Future<void> _onSearch() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer un terme de recherche")),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final url = Uri.parse("http://127.0.0.1:8080/api/products/?search=$query");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SearchResultsPage(results: data),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur serveur: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Erreur: $e")),
      );
    }

    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
        preferredSize: const Size.fromHeight(100), // 👈 hauteur personnalisée
    child: AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      title: SizedBox(
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            /// Logo texte
            const Text(
              "TEUKshop",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            /// Champ recherche (responsive avec Flexible)
            Flexible(
              flex: 2,
              child: Container(
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple.shade300, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: "Rechercher...",
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onSubmitted: (_) => _onSearch(),
                      ),
                    ),
                    InkWell(
                      onTap: _onSearch,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.purple, Colors.deepPurple],
                          ),
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: _loading
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(Icons.search_rounded,
                            size: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// Bouton ajouter produit
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddProductForm()),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.deepPurple, Colors.purple],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(
                  Icons.add_box_rounded,
                  size: 24,
                  color: Colors.white,
                ),
              ),
            ),

            /// Notifications
            IconButton(
              icon: const Icon(Icons.notifications, color: Colors.deepPurple),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NotificationsPage()),
                );
              },
            ),
          ],
        ),
      ),
    ),
    );
  }
}

/// 👉 Page résultats recherche
class SearchResultsPage extends StatelessWidget {
  final List<dynamic> results;

  const SearchResultsPage({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Résultats de recherche")),
      body: results.isEmpty
          ? const Center(child: Text("Aucun produit trouvé"))
          : ListView.builder(
        itemCount: results.length,
        itemBuilder: (context, index) {
          final product = results[index];
          return ListTile(
            leading: const Icon(Icons.shopping_bag),
            title: Text(product["name"] ?? "Sans nom"),
            subtitle: Text(product["price"].toString()),
          );
        },
      ),
    );
  }
}

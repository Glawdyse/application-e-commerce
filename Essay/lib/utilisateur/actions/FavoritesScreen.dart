import 'dart:convert';
import 'package:essay/utilisateur/actions/ListProduitsScreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Product>> _favoriteProductsFuture;

  @override
  void initState() {
    super.initState();
    _favoriteProductsFuture = _fetchFavoriteProducts();
  }

  Future<List<Product>> _fetchFavoriteProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString('username') ?? '';
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8080/api/favorites/$username/'),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Échec de chargement des produits favoris');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "🛍️ Mes produits favoris",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
      ),
      body: FutureBuilder<List<Product>>(
        future: _favoriteProductsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}"));
          } else if (!(snapshot.hasData) || snapshot.data == null || snapshot.data!.isEmpty)
          {
            return const Center(child: Text("Aucun produit favori."));
          } else {
            return GridView.count(
              childAspectRatio: 0.68,
              crossAxisCount: 2,
              shrinkWrap: true,
              children: snapshot.data!.map((product) {
                return _buildProductItem(context, product);
              }).toList(),
            );
          }
        },
      ),
    );
  }

  Widget _buildProductItem(BuildContext context, Product product) {
    double originalPrice = double.tryParse(product.price) ?? 0.0;
    double increasedPrice = originalPrice * 1.10;

    return Container(
      padding: const EdgeInsets.only(left: 15, right: 15, top: 10),
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ligne avec le nom d'utilisateur et l'icône de cœur
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.purple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  product.username ?? "Utilisateur",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.favorite,
                  color: Colors.red, // Toujours rouge car ce sont des favoris
                ),
                onPressed: () async {
                  // Retirer des favoris
                  await _toggleFavorite(context, product.name, false);
                  if (mounted) {
                    setState(() {
                      _favoriteProductsFuture = _fetchFavoriteProducts(); // Rafraîchir la liste
                    });
                  }
                },
              ),
            ],
          ),
          // Image du produit
          InkWell(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.all(10),
              height: 120,
              width: double.infinity,
              child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                  ? Image.network(
                product.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.image, size: 120);
                },
              )
                  : const Icon(Icons.image, size: 120),
            ),
          ),
          // Nom du produit
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          // Description
          Text(
            product.description != null
                ? (product.description!.length > 30
                ? "${product.description!.substring(0, 30)}..."
                : product.description!)
                : "Aucune description",
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 4),
          // Localisation
          Text(
            "Localisation: ${product.location ?? 'Non spécifiée'}",
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          // Prix
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${increasedPrice.toStringAsFixed(2)} FCFA",
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(
                Icons.shopping_cart_checkout,
                color: Colors.white,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<Product> _toggleFavorite(BuildContext context, String name, bool isFavorite) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString('username') ?? '';
      final response = await http.patch(
        Uri.parse('http://127.0.0.1:8080/api/products/$name/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'is_favorite': isFavorite,
          'username': username,
        }),
      );
      if (response.statusCode == 200) {
        return Product.fromJson(json.decode(response.body));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Échec de la mise à jour: ${response.statusCode}")),
        );
        throw Exception('Échec de la mise à jour');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
      throw Exception('Erreur: $e');
    }
  }
}

class Product {
  final int id;
  final String name;
  final String price;
  final String? imageUrl;
  final String dateAdded;
  final String? username;
  final String? description;
  final String? location;
  final bool isFavorite;

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    required this.dateAdded,
    this.username,
    required this.description,
    required this.location,
    this.isFavorite = false, // valeur par défaut
  }); // Valeur par défaut si non fournie
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? 'Nom inconnu',
      price: json['price']?.toString() ?? '0',
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString(),
      dateAdded: json['date_added']?.toString() ?? 'Date inconnue',
      username: json['username']?.toString(),
      description: json['description']?.toString() ?? 'Aucune description',
      location: json['location']?.toString() ?? 'non renseignee',
      isFavorite: (json['is_favorite'] as bool?) ?? false, // toujours bool
    );
  }
}
// list_produits.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ListProduitsScreen extends StatefulWidget {
  const ListProduitsScreen({super.key});

  @override
  State<ListProduitsScreen> createState() => _ListProduitsScreenState();
}

class _ListProduitsScreenState extends State<ListProduitsScreen> {
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _fetchProducts();
  }

  Future<List<Product>> _fetchProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');
    final response = await http.get(
      Uri.parse('http://127.0.0.1:8080/api/products/?username=$username'),
    );
    print(username);
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Échec de chargement des produits');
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
            "🛍️ Mes Produits",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: Colors.white,
            ),
          ),
        ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}"));
          } else if (!(snapshot.hasData) || snapshot.data == null || snapshot.data!.isEmpty)
          {
            return const Center(child: Text("Aucun produit trouvé."));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final product = snapshot.data![index];
                return ListTile(
                  leading: product.imageUrl != null
                      ? Image.network(product.imageUrl!)
                      : const Icon(Icons.image),
                  title: Text(product.name),
                  subtitle: Text(
                    "Ajouté le: ${product.dateAdded}\nPrix: ${product.price} FCFA",
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteProduct(product.id),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  Future<void> _deleteProduct(int productId) async {
    final response = await http.delete(
      Uri.parse('http://127.0.0.1:8080/api/products/$productId/'),
    );
    if (response.statusCode == 204) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produit supprimé avec succès!")),
      );
      setState(() {
        _productsFuture = _fetchProducts(); // Rafraîchir la liste
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Échec de la suppression.")),
      );
    }
  }
}

// Modèle Product (à adapter selon votre API)
class Product {
  final int id;
  final String name;
  final String price;
  final String? imageUrl;
  final String dateAdded;

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    required this.dateAdded,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      price: json['price'].toString(),
      imageUrl: json['image_url'],
      dateAdded: json['date_added'], // Assurez-vous que votre API renvoie ce champ
    );
  }
}

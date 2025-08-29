import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ItemsWidget extends StatefulWidget {
  const ItemsWidget({super.key});
  @override
  State<ItemsWidget> createState() => _ItemsWidgetState();
}

class _ItemsWidgetState extends State<ItemsWidget> {
  late Future<List<Product>> _productsFuture;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    refreshProducts();
  }

  void refreshProducts() {
    setState(() {
      _productsFuture = _fetchProducts();
    });
  }

  Future<void> _toggleFavorite(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString("username");
    if (username == null) {
      print("⚠ Aucun username trouvé en local");
      return;
    }
    final response = await http.post(
      Uri.parse("http://127.0.0.1:8080/api/products/${product.id}/favorite/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username}),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      print("✅ Favoris mis à jour : ${data['status']}");
      if (mounted) {
        setState(() {
          product.isFavorite = !product.isFavorite;
        });
      }
    } else {
      print("❌ Erreur favoris ${response.statusCode}: ${response.body}");
    }
  }

  Future<List<Product>> _fetchProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var username = prefs.getString('username');
      print("👤 Utilisateur connecté: $username");

      final response = await http.get(
        Uri.parse('http://127.0.0.1:8080/api/products/'),
      );
      print("📡 Status produits: ${response.statusCode}");

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Échec de chargement des produits: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des produits: $e');
    }
  }

  Future<void> _requestPurchase(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    final buyer = prefs.getString("username");

    if (buyer == null) {
      print("⚠ Aucun utilisateur connecté.");
      return;
    }

    final response = await http.post(
      Uri.parse("http://127.0.0.1:8080/api/notifications/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "sender": buyer, // acheteur
        "receiver": product.username, // vendeur
        "message": "$buyer veut acheter le produit ${product.name}",
        "related_product": product.id,
        "status": "pending",
      }),
    );

    if (response.statusCode == 201) {
      var data = jsonDecode(response.body);
      String buyer = data["sender"];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sender', buyer);
      print("✅ Notification envoyée au vendeur ${product.username}");
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const WaitingValidationScreen(),
          ),
        );
      }
    } else {
      print("❌ Erreur envoi notif ${response.statusCode}: ${response.body}");
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Erreur: ${snapshot.error}"));
        } else if (!(snapshot.hasData) || snapshot.data == null || snapshot.data!.isEmpty) {
          return const Center(child: Text("Aucun produit trouvé."));
        } else {
          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: MediaQuery.of(context).size.width > 600 ? 0.70 : 0.78,
              crossAxisSpacing: MediaQuery.of(context).size.width * 0.02,
              mainAxisSpacing: MediaQuery.of(context).size.width * 0.02,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.02),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              return _buildProductItem(context, snapshot.data![index]);
            },
          );
        }
      },
    );
  }

  Widget _buildProductItem(BuildContext context, Product product) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    double originalPrice = double.tryParse(product.price) ?? 0.0;
    double increasedPrice = originalPrice * 1.10;

    double fontSizeTitle = screenWidth * 0.04;
    double fontSizeSubtitle = screenWidth * 0.03;
    double fontSizePrice = screenWidth * 0.045;
    double iconSize = screenWidth * 0.05;
    double imageHeight = screenHeight * 0.15;
    double containerPadding = screenWidth * 0.03;
    double containerMargin = screenWidth * 0.02;
    double borderRadius = screenWidth * 0.05;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxWidth < 180;
        final double priceBadgeFont = isCompact ? fontSizePrice * 0.7 : fontSizePrice;
        final double nameRowIcon = isCompact ? iconSize * 0.85 : iconSize;

        return Container(
          padding: EdgeInsets.only(
            left: containerPadding,
            right: containerPadding,
            top: containerPadding * 0.7,
          ),
          margin: EdgeInsets.symmetric(
            vertical: containerMargin,
            horizontal: containerMargin,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.deepPurple, width: 2),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ligne utilisateur + favoris
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(screenWidth * 0.01),
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(borderRadius),
                        ),
                        child: Text(
                          product.username?.isNotEmpty ?? false
                              ? product.username!
                              : "Utilisateur",
                          style: TextStyle(
                            fontSize: fontSizeSubtitle * 0.9,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          iconSize: iconSize * 0.8,
                          icon: Icon(
                            product.isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: Colors.red,
                          ),
                          onPressed: () => _toggleFavorite(product),
                        ),
                        SizedBox(width: screenWidth * 0.01),
                        Text(
                          "-10%",
                          style: TextStyle(
                            fontSize: fontSizeSubtitle * 0.9,
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Image
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailScreen(product: product),
                      ),
                    );
                  },
                  child: Container(
                    margin: EdgeInsets.all(screenWidth * 0.02),
                    height: imageHeight,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(borderRadius * 0.8),
                            child: (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                                ? Image.network(
                              product.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(Icons.image, size: imageHeight * 0.8);
                              },
                            )
                                : Icon(Icons.image, size: imageHeight * 0.8),
                          ),
                        ),
                        if (isCompact)
                          Positioned(
                            right: screenWidth * 0.02,
                            bottom: screenWidth * 0.02,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.02,
                                vertical: screenWidth * 0.01,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.55),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "${increasedPrice.toStringAsFixed(2)} FCFA",
                                style: TextStyle(
                                  fontSize: priceBadgeFont,
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Nom produit + panier (compact)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: TextStyle(
                          fontSize: fontSizeTitle,
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCompact)
                      Icon(
                        Icons.shopping_cart_checkout,
                        color: Colors.green,
                        size: nameRowIcon,
                      ),
                  ],
                ),

                SizedBox(height: screenHeight * 0.005),

                // Description
                Text(
                  product.description != null
                      ? (product.description!.length > 30
                      ? "${product.description!.substring(0, 30)}..."
                      : product.description!)
                      : "Aucune description",
                  style: TextStyle(
                    fontSize: fontSizeSubtitle,
                    color: Colors.deepPurple,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: screenHeight * 0.005),

                // Localisation
                Text(
                  "Localisation: ${product.location ?? 'Non spécifiée'}",
                  style: TextStyle(
                    fontSize: fontSizeSubtitle,
                    color: Colors.deepPurple,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: screenHeight * 0.01),

                // Prix + Panier
                if (!isCompact)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${increasedPrice.toStringAsFixed(2)} FCFA",
                          style: TextStyle(
                            fontSize: fontSizePrice,
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_checkout, color: Colors.green),
                        onPressed: () => _requestPurchase(product),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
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
  bool isFavorite;

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    required this.dateAdded,
    this.username,
    required this.description,
    required this.location,
    this.isFavorite = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? 'Nom inconnu',
      price: json['price']?.toString() ?? '0',
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString(),
      dateAdded: json['date_added']?.toString() ?? 'Date inconnue',
      username: json['username']?.toString() ?? json['user']?['username']?.toString(),
      description: json['description']?.toString() ?? 'Aucune description',
      location: json['location']?.toString() ?? 'non renseignée',
      isFavorite: json['is_favorite'] == true,
    );
  }
}

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    final dateAdded = DateTime.tryParse(product.dateAdded);
    final year = dateAdded != null ? dateAdded.year.toString() : 'Inconnue';
    double originalPrice = double.tryParse(product.price) ?? 0.0;
    double increasedPrice = originalPrice * 1.10;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.name,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(width * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Center(
              child: Container(
                height: height * 0.3,
                width: double.infinity,
                margin: EdgeInsets.only(bottom: height * 0.02),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(width * 0.03),
                ),
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(width * 0.03),
                  child: Image.network(
                    product.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.image, size: width * 0.3);
                    },
                  ),
                )
                    : Icon(Icons.image, size: width * 0.3),
              ),
            ),
            // Nom
            Text(
              product.name,
              style: TextStyle(
                fontSize: width * 0.06,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurpleAccent,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: height * 0.01),
            // Utilisateur
            Text(
              'Publié par : ${product.username?.isNotEmpty ?? false ? product.username : "Utilisateur"}',
              style: TextStyle(
                fontSize: width * 0.04,
                color: Colors.black54,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: height * 0.01),
            // Année
            Text(
              'Année : $year',
              style: TextStyle(
                fontSize: width * 0.04,
                color: Colors.black54,
              ),
            ),
            SizedBox(height: height * 0.01),
            // Description
            Text(
              'Description : ${product.description ?? "Aucune description"}',
              style: TextStyle(
                fontSize: width * 0.04,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: height * 0.01),
            // Localisation
            Text(
              'Localisation : ${product.location ?? "Non spécifiée"}',
              style: TextStyle(
                fontSize: width * 0.04,
                color: Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: height * 0.06),
            // Prix
            Text(
              'Prix : ${increasedPrice.toStringAsFixed(2)} FCFA',
              style: TextStyle(
                fontSize: width * 0.06,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WaitingValidationScreen extends StatelessWidget {
  const WaitingValidationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Validation en cours"),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.deepPurple),
            SizedBox(height: 20),
            Text(
              "⏳ En attente de validation du vendeur...",
              style: TextStyle(fontSize: 18, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:convert';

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
    this.description,
    this.location,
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
      location: json['location']?.toString() ?? 'non renseignee',
      isFavorite: json['is_favorite'] == true,
    );
  }
}
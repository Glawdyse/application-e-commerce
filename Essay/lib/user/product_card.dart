import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final double price;

  ProductCard(this.title, this.imagePath, this.price);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Image.asset(imagePath, height: 100, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(title),
          ),
          Text('\$${price.toStringAsFixed(2)}'),
          ElevatedButton(
            onPressed: () {
              // Navigate to product detail page or handle purchase
            },
            child: Text('Buy'),
          ),
        ],
      ),
    );
  }
}

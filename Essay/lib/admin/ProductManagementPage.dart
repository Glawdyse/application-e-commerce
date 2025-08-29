import 'package:flutter/material.dart';

class ProductManagementPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Produits'),
      ),
      body: const Center(
        child: Text('Page de gestion des produits'),
      ),
    );
  }
}
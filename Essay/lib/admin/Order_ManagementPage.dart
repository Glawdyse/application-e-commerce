import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class OrderManagementPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Commandes'),
      ),
      body: const Center(
        child: Text('Page de gestion des commandes'),
      ),
    );
  }
}
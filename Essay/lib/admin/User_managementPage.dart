import 'package:flutter/material.dart';

class UserManagementPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Utilisateurs'),
      ),
      body: const Center(
        child: Text('Page de gestion des utilisateurs'),
      ),
    );
  }
}
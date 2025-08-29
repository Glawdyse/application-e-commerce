import 'package:flutter/material.dart';
import 'package:essay/utilisateur/actions/FavoritesScreen.dart';
import 'package:essay/utilisateur/actions/ListProduitsScreen.dart';
import 'package:essay/utilisateur/pages/home.dart'; // ta page d'accueil
import 'package:essay/utilisateur/actions/ShoppingScreen.dart';

class BottomNavigationWrapper extends StatefulWidget {
  const BottomNavigationWrapper({Key? key}) : super(key: key);

  @override
  State<BottomNavigationWrapper> createState() => _BottomNavigationWrapperState();
}

class _BottomNavigationWrapperState extends State<BottomNavigationWrapper> {
  int selectedIndex = 0;

  final List<Widget> _pages = [
    Home(),          // Page d'accueil
    const ListProduitsScreen(),// Produits
    const ShoppingScreen(), // Panier
    const FavoritesScreen(),   // Favoris
  ];

  void _onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: _pages[selectedIndex],
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(
          vertical: screenWidth * 0.025,
          horizontal: screenWidth * 0.05,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(icon: Icons.home, label: "Home", index: 0, screenWidth: screenWidth),
            _buildNavItem(icon: Icons.list, label: "Produits", index: 1, screenWidth: screenWidth),
            _buildNavItem(icon: Icons.shopping_bag, label: "Panier", index: 2, screenWidth: screenWidth),
            _buildNavItem(icon: Icons.favorite, label: "Favoris", index: 3, screenWidth: screenWidth),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required double screenWidth,
  }) {
    bool isActive = selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenWidth * 0.02,
        ),
        decoration: BoxDecoration(
          color: isActive ? Colors.purple : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: screenWidth * 0.06,
              color: isActive ? Colors.white : Colors.purple,
            ),
            if (isActive) ...[
              SizedBox(width: screenWidth * 0.015),
              Text(
                label,
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}

import 'package:essay/utilisateur/widgets/downbar.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';

class CategoriesWidget extends StatefulWidget {
  const CategoriesWidget({super.key});

  @override
  State<CategoriesWidget> createState() => _CategoriesWidgetState();
}

class _CategoriesWidgetState extends State<CategoriesWidget> {
  final List<String> welcomeImages = [
    "assets/images/welcome1.jpg",
    "assets/images/welcome2.jpg",
  ];

  final List<Map<String, dynamic>> categories = [
    {"name": "Électronique", "image": "assets/images/electronics.jpg"},
    {"name": "Mode", "image": "assets/images/fashion.jpg"},
    {"name": "Maison et Jardin", "image": "assets/images/home_garden.jpg"},
    {"name": "Beauté et Santé", "image": "assets/images/beauty_health.jpg"},
    {"name": "Sport et Loisirs", "image": "assets/images/sports_leasure.jpg"},
    {"name": "Alimentation", "image": "assets/images/food.jpg"},
    {"name": "Bébé et Enfant", "image": "assets/images/baby_kid.jpg"},
    {"name": "Automobile", "image": "assets/images/automobile.jpg"},
    {"name": "Livres et Médias", "image": "assets/images/books_media.jpg"},
    {"name": "Produits Artisanaux", "image": "assets/images/artisanal.jpg"},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Premier conteneur: Bienvenue dans TEUKshop avec images qui scrollent automatiquement
          SizedBox(
            height: 200,
            width: MediaQuery.of(context).size.width,
            child: Stack(
              children: [
                CarouselSlider(
                  options: CarouselOptions(
                    height: 200.0,
                    autoPlay: true,
                    enlargeCenterPage: true,
                    autoPlayInterval: const Duration(seconds: 5),
                    autoPlayAnimationDuration: const Duration(milliseconds: 800),
                    autoPlayCurve: Curves.fastOutSlowIn,
                    pauseAutoPlayOnTouch: true,
                    viewportFraction: 1.0,
                  ),
                  items: welcomeImages.map((imagePath) {
                    return Builder(
                      builder: (BuildContext context) {
                        return Container(
                          width: MediaQuery.of(context).size.width,
                          margin: const EdgeInsets.symmetric(horizontal: 5.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            image: DecorationImage(
                              image: AssetImage(imagePath),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                Center(
                  child: Text(
                    "Bienvenue dans TEUKshop",
                    style: GoogleFonts.pacifico(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Texte "Categories"
          Padding(
            padding: const EdgeInsets.only(left: 15),
            child: Text(
              "Categories",
              style: GoogleFonts.roboto(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Liste des catégories sous forme de conteneurs sur une seule ligne
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                return buildCategoryItem(index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCategoryItem(int index) {
    return GestureDetector(
      onTap: () {
        // Action à effectuer lors du clic sur une catégorie
      },
      child: Container(
        width: 120,
        height: 50,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.red, // Toutes les catégories ont un fond rouge
          borderRadius: BorderRadius.circular(25),
          image: DecorationImage(
            image: AssetImage(categories[index]["image"]),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken),
          ),
        ),
        child: Center(
          child: Text(
            categories[index]["name"],
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

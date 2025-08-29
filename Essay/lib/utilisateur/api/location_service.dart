import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

Future<void> initUserData() async {
  // 1. Récupérer username dans SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  String? username = prefs.getString("username");

  if (username == null) {
    debugPrint("⚠️ Aucun username trouvé");
    return;
  }

  // 2. Demander la permission de localisation
  LocationPermission permission = await Geolocator.requestPermission();
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    debugPrint("⚠️ Permission localisation refusée");
    return;
  }

  // 3. Obtenir la position actuelle
  Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high);

  double latitude = position.latitude;
  double longitude = position.longitude;

  // 4. Envoyer au backend Django
  final url = Uri.parse("http://127.0.0.1:8080/api/save_user_data/"); // localhost Android emulator
  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "username": username,
      "latitude": latitude,
      "longitude": longitude,
    }),
  );

  if (response.statusCode == 200) {
    debugPrint("✅ Données envoyées avec succès : ${response.body}");
  } else {
    debugPrint("❌ Erreur backend : ${response.statusCode} ${response.body}");
  }
}

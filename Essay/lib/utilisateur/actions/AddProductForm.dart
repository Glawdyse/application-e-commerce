import 'package:essay/utilisateur/pages/home.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddProductForm extends StatefulWidget {
  const AddProductForm({super.key});

  @override
  State<AddProductForm> createState() => _AddProductFormState();
}

class _AddProductFormState extends State<AddProductForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController imageUrlController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  XFile? _imageFile;

  Future<void> _pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
        });
        print("Image selected: ${pickedFile.path}");
      } else {
        print("No image selected.");
      }
    } catch (e) {
      print("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking image: $e")),
      );
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      print("Form is valid. Submitting...");
      final prefs = await SharedPreferences.getInstance();
      var username = prefs.getString('username');
      print("Current username: $username");

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://127.0.0.1:8080/api/products/'),
      );

      request.fields['username'] = username!;
      request.fields['name'] = nameController.text;
      request.fields['price'] = priceController.text;
      request.fields['description'] = descriptionController.text;
      request.fields['location'] = locationController.text;

      try {
        if (_imageFile != null) {
          print("Adding image file to request: ${_imageFile!.path}");
          final imageBytes = await _imageFile!.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes(
              'image',
              imageBytes,
              filename: _imageFile!.name,
              contentType: MediaType('image', 'jpeg'),
            ),
          );
        } else if (imageUrlController.text.isNotEmpty) {
          print("Adding image URL to request: ${imageUrlController.text}");
          request.fields['image_url'] = imageUrlController.text;
        }

        print("Sending request...");
        var streamedResponse = await request.send();

        // Transformer en http.Response pour avoir body
        var response = await http.Response.fromStream(streamedResponse);
        print("Response status: ${response.statusCode}");
        print("Response body: ${response.body}");

        if (response.statusCode == 201) {
          print("✅ Product added successfully");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Produit posté avec succès")),
          );
          // Appeler le callback pour rafraîchir ItemsWidget

          // Pour naviguer vers un widget depuis n'importe où dans votre code
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Home(), // Remplacez par votre classe de widget
            ),
          );


        } else {
          print("❌ Failed to add product");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur: ${response.body}")),
          );
        }
      } catch (e) {
        print("Error submitting form: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error submitting form: $e")),
        );
      }
    } else {
      print("Form is not valid");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Remplir toutes les cases")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Poster un produit'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nom du produit'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Veuillez entrer le nom du produit'
                    : null,
              ),
              TextFormField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Prix'),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty
                    ? 'Veuillez entrer le prix'
                    : null,
              ),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Veuillez entrer la description'
                    : null,
              ),
              TextFormField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Ville, Quartier',
                  hintText: 'Entrez votre ville et votre quartier (séparés par une virgule)',
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Veuillez entrer votre localisation'
                    : null,
              ),
              TextFormField(
                controller: imageUrlController,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _pickImage,
                child: const Text('Choisir la photo du produit'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Poster'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

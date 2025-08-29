import 'package:essay/admin/admin_dashboardPage.dart';
import 'package:essay/screens/Accueil.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'package:essay/screens/signUp_view.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: SignUpView(),
    );
  }
}

class LoginCard extends StatefulWidget {
  @override
  _LoginCardState createState() => _LoginCardState();
}

class _LoginCardState extends State<LoginCard> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();


  Future<void> _login() async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/api/login/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': _emailController.text,
        'password': _passwordController.text,
      }),
    );

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      String token = data['token'];

      // Stockez le token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      print('Login successful and token stored');
    } else {
      print('Login failed');
    }
  }

  Future<void> fetchProtectedData() async {
    // Récupérez le token
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final response = await http.get(
      Uri.parse('http://10.0.2.2:8000/api/protected-endpoint/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      print('Data received: $data');
    } else {
      print('Failed to load data');
    }
  }



  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Container(
        width: 300,
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.purple],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
              padding: EdgeInsets.all(20),
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    'BIENVENUE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'SALUT A TOI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'mot de passe',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: Text(
                'Connexion',
                style: TextStyle(fontSize: 16),
              ),
            ),
            SizedBox(height: 10),
            TextButton(
              onPressed: () {},
              child: Text(
                'pas de compte? Creer un compte',
                style: TextStyle(color: Colors.deepPurple),
              ),
            ),
            Image.network(
              'https://www.bing.com/images/search?view=detailV2&ccid=2iM95UPR&id=9A11A32B55A330FC124065A020677FA4EAAF1F80&thid=OIP.2iM95UPRCaBQWzjln5AvpgHaE8&mediaurl=https%3A%2F%2Fmiviaje.com%2Fwp-content%2Fuploads%2F2019%2F02%2Fcampo-lavanda-brihuega.jpg&cdnurl=https%3A%2F%2Fth.bing.com%2Fth%2Fid%2FR.da233de543d109a0505b38e59f902fa6%3Frik%3DgB%252bv6qR%252fZyCgZQ%26pid%3DImgRaw%26r%3D0&exph=668&expw=1000&q=image+violette&simid=608026190412213193&form=IRPRST&ck=9A491A5B40105065E98193F229B66144&selectedindex=3&itb=0&cw=1375&ch=664&ajaxhist=0&ajaxserp=0&cit=ccid_HNb3WYzt*cp_5EAD3DD9CC75EB1B606C326F1B2F40E1*mid_B47205AF5FFF1709BD36409107C37658675AD297*simid_608015452991547560*thid_OIP.HNb3WYztJmTNRZNQrRClIAHaER&vt=2',
              height: 50,
            ),
          ],
        ),
      ),
    );
  }
}

class SignUpCard extends StatefulWidget {
  @override
  _SignUpCardState createState() => _SignUpCardState();
}

class _SignUpCardState extends State<SignUpCard> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> _signUp() async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000//api/login/'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'nom': _nameController.text,
        'age': _ageController.text,
        'email': _emailController.text,
        'mot de passe': _passwordController.text,
      }),
    );

    if (response.statusCode == 201) {
      // Handle successful sign up
      print('Sign up successful');
    } else {
      // Handle sign up failure
      print('Sign up failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Container(
        width: 300,
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.purple],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
              padding: EdgeInsets.all(20),
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    'Creer un compte',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'YESSSSS! Rejoins nous.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nom',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _ageController,
              decoration: InputDecoration(
                labelText: 'Age',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: Text(
                'charger photo de CNI',
                style: TextStyle(fontSize: 16),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _signUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: Text(
                'Creer compte',
                style: TextStyle(fontSize: 16),
              ),
            ),
            Image.network(
              'https://th.bing.com/th/id/R.1cd6f7598ced2664cd459350ad10a520?rik=l9JaZ1h2wweRQA&pid=ImgRaw&r=0',
              height: 50,
            ),
          ],
        ),
      ),
    );
  }
}

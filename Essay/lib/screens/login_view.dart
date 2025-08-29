import 'dart:convert';
import 'package:essay/%20controllers/simple_ui_controller.dart';
import 'package:essay/utilisateur/widgets/downbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lottie/lottie.dart';
import 'package:get/get.dart';
import '../dashboard/Home_dash.dart';
import '../screens/signUp_view.dart';
import '../utilisateur/pages/home.dart';
import '../utilisateur/usersession.dart';
import '../constants.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      try {
        final response = await http.post(
          Uri.parse('http://127.0.0.1:8080/api/login/'),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(<String, String>{
            'email': emailController.text,
            'password': passwordController.text,
          }),
        ).timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          String accessToken = data['access'];
          String refreshToken = data['refresh'];
          String role = data['role'];
          String username = data['username'];
          print('Login successful, access token: $accessToken');
          print('Login successful, refresh token: $refreshToken');

          // Stockez les tokens
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('access_token', accessToken);
          await prefs.setString('refresh_token', refreshToken);
          await prefs.setString('user_role', role);
          await prefs.setString('username', username);


          // Utilisez le token pour récupérer le nom d'utilisateur
          final usernameResponse = await http.get(
            Uri.parse('http://127.0.0.1:8080/api/user/username/?email=${emailController.text}'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',

            },
          );
          print('Username Response Status: ${usernameResponse.statusCode}');
          print('Username Response Body: ${usernameResponse.body}');
          if (usernameResponse.statusCode == 200) {
            var userData = jsonDecode(usernameResponse.body);
            String username = userData['username'];

            // Stockez les informations de l'utilisateur dans le singleton
            UserSession().setSession(accessToken, username);

            if (kDebugMode) {
              print('Login successful, access token: $accessToken');
              print('Username: $username');
            }

            if (role == 'admin') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const HomePage(),
                ),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const BottomNavigationWrapper(),
                ),
              );
            }
          } else {
            if (kDebugMode) {
              print('Failed to fetch username: ${usernameResponse.body}');
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur lors de la récupération du nom d\'utilisateur: ${usernameResponse.body}')),
            );
          }
        } else {
          if (kDebugMode) {
            print('Login failed: ${response.body}');
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur de connexion : ${response.body}')),
          );
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error during login: $e');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur réseau : Impossible de se connecter au serveur')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    SimpleUIController simpleUIController = Get.find<SimpleUIController>();
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 600) {
              return _buildLargeScreen(size, simpleUIController);
            } else {
              return _buildSmallScreen(size, simpleUIController);
            }
          },
        ),
      ),
    );
  }

  Widget _buildLargeScreen(Size size, SimpleUIController simpleUIController) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: RotatedBox(
            quarterTurns: 3,
            child: Lottie.asset(
              'assets/coin.json',
              height: size.height * 0.3,
              width: double.infinity,
              fit: BoxFit.fill,
            ),
          ),
        ),
        SizedBox(width: size.width * 0.06),
        Expanded(
          flex: 5,
          child: _buildMainBody(size, simpleUIController),
        ),
      ],
    );
  }

  Widget _buildSmallScreen(Size size, SimpleUIController simpleUIController) {
    return Center(
      child: _buildMainBody(size, simpleUIController),
    );
  }

  Widget _buildMainBody(Size size, SimpleUIController simpleUIController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: size.width > 600 ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        if (size.width <= 600)
          Lottie.asset(
            'assets/wave.json',
            height: size.height * 0.2,
            width: size.width,
            fit: BoxFit.fill,
          ),
        SizedBox(height: size.height * 0.03),
        Padding(
          padding: const EdgeInsets.only(left: 20.0),
          child: Text(
            'Connexion',
            style: kLoginTitleStyle(size),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 20.0),
          child: Text(
            'Bon retour chez nous',
            style: kLoginSubtitleStyle(size),
          ),
        ),
        SizedBox(height: size.height * 0.03),
        Padding(
          padding: const EdgeInsets.only(left: 20.0, right: 20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.email_rounded),
                    hintText: 'Email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer votre email';
                    }
                    return null;
                  },
                ),
                SizedBox(height: size.height * 0.02),
                Obx(
                      () => TextFormField(
                    controller: passwordController,
                    obscureText: simpleUIController.isObscure.value,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_open),
                      suffixIcon: IconButton(
                        icon: Icon(
                          simpleUIController.isObscure.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          simpleUIController.isObscureActive();
                        },
                      ),
                      hintText: 'Mot de passe',
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre mot de passe';
                      } else if (value.length < 6) {
                        return 'Le mot de passe doit contenir au moins 6 caractères';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(Colors.deepPurpleAccent),
                      shape: MaterialStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    onPressed: _login,
                    child: const Text(
                      'Connexion',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                SizedBox(height: size.height * 0.03),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (ctx) => const SignUpView()),
                    );
                    emailController.clear();
                    passwordController.clear();
                  },
                  child: Text(
                    'Pas de compte? Créer un compte',
                    style: TextStyle(color: Colors.deepPurple),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

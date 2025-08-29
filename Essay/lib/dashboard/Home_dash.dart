import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:essay/dashboard/layout/app_layout.dart';
import 'package:essay/dashboard/models/card_details.dart';
import 'package:essay/dashboard/models/enums/card_type.dart';
import 'package:essay/dashboard/responsive.dart';
import 'package:essay/dashboard/sections/expense_income_chart.dart';
import 'package:essay/dashboard/sections/latest_transactions.dart';
import 'package:essay/dashboard/sections/statics_by_category.dart';
import 'package:essay/dashboard/sections/upgrade_pro_section.dart';
import 'package:essay/dashboard/sections/your_cards_section.dart';
import 'package:essay/dashboard/styles/styles.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int activeTab = 0;
  String accessToken = '';

  @override
  void initState() {
    super.initState();
    _loadAccessToken();
  }

  Future<void> _loadAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      accessToken = prefs.getString('access_token') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AppLayout(
          content: Row(
            children: [
              // Main Panel
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    Expanded(
                      flex: 2,
                      child: ExpenseIncomeCharts(accessToken: accessToken),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: Styles.defaultPadding,
                        ),
                        child: const UpgradeProSection(),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: LatestTransactions(accessToken: accessToken),
                    ),
                  ],
                ),
              ),
              // Right Panel
              Visibility(
                visible: Responsive.isDesktop(context),
                child: Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.only(left: Styles.defaultPadding),
                    child: Column(
                      children: [
                        CardsSection(
                          cardDetails: [
                            CardDetails("431421432", CardType.mastercard),
                            CardDetails("423142231", CardType.mastercard),
                          ],
                        ),
                        Expanded(
                          child: StaticsByCategory(accessToken: accessToken),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ), accessToken: accessToken,
        ),
      ),
    );
  }
}

class UserManagementPage extends StatefulWidget {
  final String accessToken;

  const UserManagementPage({Key? key, required this.accessToken}) : super(key: key);

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  List<User> users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.0.53:8080/api/users/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          users = data.map((item) => User.fromJson(item)).toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching users: $e');
    }
  }

  Future<void> addUser(User user) async {
    try {
      final response = await http.post(
        Uri.parse('http://10.0.0.53:8080/api/users/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
        body: jsonEncode(user.toJson()),
      );

      if (response.statusCode == 201) {
        fetchUsers(); // Rafraîchir la liste des utilisateurs
      } else {
        throw Exception('Failed to add user');
      }
    } catch (e) {
      print('Error adding user: $e');
    }
  }

  Future<void> updateUser(User user) async {
    try {
      final response = await http.put(
        Uri.parse('http://10.0.0.53:8080/api/users/${user.id}/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
        body: jsonEncode(user.toJson()),
      );

      if (response.statusCode == 200) {
        fetchUsers(); // Rafraîchir la liste des utilisateurs
      } else {
        throw Exception('Failed to update user');
      }
    } catch (e) {
      print('Error updating user: $e');
    }
  }

  Future<void> blockUser(int userId) async {
    try {
      final response = await http.patch(
        Uri.parse('http://10.0.0.53:8080/api/users/$userId/block/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        fetchUsers(); // Rafraîchir la liste des utilisateurs
      } else {
        throw Exception('Failed to block user');
      }
    } catch (e) {
      print('Error blocking user: $e');
    }
  }

  Future<void> deleteUser(int userId) async {
    try {
      final response = await http.delete(
        Uri.parse('http://10.0.0.53:8080/api/users/$userId/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 204) {
        fetchUsers(); // Rafraîchir la liste des utilisateurs
      } else {
        throw Exception('Failed to delete user');
      }
    } catch (e) {
      print('Error deleting user: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return ListTile(
            title: Text(user.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email: ${user.email}'),
                Text('Products Posted: ${user.productsPosted}'),
                Text('Products Sold: ${user.productsSold}'),
                Text('Products Bought: ${user.productsBought}'),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    // Ajouter la logique pour modifier l'utilisateur
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.block),
                  onPressed: () {
                    blockUser(user.id);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    deleteUser(user.id);
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Ajouter la logique pour ajouter un nouvel utilisateur
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class User {
  final int id;
  final String name;
  final String email;
  final int productsPosted;
  final int productsSold;
  final int productsBought;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.productsPosted,
    required this.productsSold,
    required this.productsBought,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      productsPosted: json['products_posted'],
      productsSold: json['products_sold'],
      productsBought: json['products_bought'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'products_posted': productsPosted,
      'products_sold': productsSold,
      'products_bought': productsBought,
    };
  }
}

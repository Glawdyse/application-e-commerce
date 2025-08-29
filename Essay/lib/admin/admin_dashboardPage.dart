import 'package:essay/admin/Delivery_ManagementPage.dart';
import 'package:essay/admin/Order_ManagementPage.dart';
import 'package:essay/admin/ProductManagementPage.dart';
import 'package:essay/admin/Transaction_ManagementPage.dart';
import 'package:essay/admin/User_managementPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AdminDashboardPage extends StatefulWidget {
  final String accessToken;
  final String email;
  final String password;

  const AdminDashboardPage({
    Key? key, required this.accessToken, required this.email, required this.password,

  }) : super(key: key);

  @override
  _AdminDashboardPageState createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  Map<String, dynamic> dashboardData = {};
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.0.53:8080/api/admin/dashboard/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        setState(() {
          dashboardData = json.decode(response.body);
          isLoading = false;
        });
      } else if (response.statusCode == 401) {
        bool refreshed = await _refreshToken();
        if (refreshed) {
          await fetchDashboardData();
        } else {
          setState(() {
            errorMessage = 'Session expirée, veuillez vous reconnecter';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Failed to load dashboard data: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching dashboard data: $e';
        isLoading = false;
      });
    }
  }

  Future<bool> _refreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refresh_token');

    if (refreshToken == null) {
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('http://10.0.0.53:8080/api/token/refresh/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'refresh': refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        String newAccessToken = data['access'];
        await prefs.setString('access_token', newAccessToken);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(child: Text(errorMessage))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${widget.email}'),
            Text('Nombre d\'utilisateurs: ${dashboardData['num_utilisateurs'] ?? "N/A"}'),
            Text('Nombre de produits: ${dashboardData['num_produits'] ?? "N/A"}'),
            Text('Nombre de commandes: ${dashboardData['num_commandes'] ?? "N/A"}'),
            Text('Nombre de transactions: ${dashboardData['num_transactions'] ?? "N/A"}'),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UserManagementPage()),
                );
              },
              child: const Text('Gérer les Utilisateurs'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProductManagementPage()),
                );
              },
              child: const Text('Gérer les Produits'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => OrderManagementPage()),
                );
              },
              child: const Text('Gérer les Commandes'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TransactionManagementPage()),
                );
              },
              child: const Text('Gérer les Transactions'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => DeliveryManagementPage()),
                );
              },
              child: const Text('Gérer les Livraisons'),
            ),
          ],
        ),
      ),
    );
  }
}

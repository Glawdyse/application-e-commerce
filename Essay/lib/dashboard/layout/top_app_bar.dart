import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TopAppBar extends StatefulWidget {
  final String accessToken;

  const TopAppBar({Key? key, required this.accessToken}) : super(key: key);

  @override
  State<TopAppBar> createState() => _TopAppBarState();
}

class _TopAppBarState extends State<TopAppBar> {
  String username = "Loading...";

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.0.53:8080/api/user/profile/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          username = data['username'] ?? "Unknown User";
        });
      } else if (response.statusCode == 401) {
        bool refreshed = await _refreshToken();
        if (refreshed) {
          await fetchUserData();
        } else {
          setState(() {
            username = "Session expired, please log in again";
          });
        }
      } else {
        setState(() {
          username = "Failed to load user data";
        });
      }
    } catch (e) {
      setState(() {
        username = "Error fetching user data: $e";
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
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Row(
        children: [
          Visibility(
            visible: MediaQuery.of(context).size.width > 600,
            child: const Padding(
              padding: EdgeInsets.only(right: 30.0),
              child: Text(
                "Dashboard",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 26,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: Colors.white,
              ),
              child: const TextField(
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  hintText: "Faire une recherche...",
                  icon: Icon(Icons.search),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _nameAndAdminIcon(context, username),
          ),
        ],
      ),
    );
  }

  Widget _nameAndAdminIcon(BuildContext context, String username) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          username,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 6.0),
          child: Icon(
            Icons.chevron_right,
            size: 14,
          ),
        ),
        Visibility(
          visible: MediaQuery.of(context).size.width > 600,
          child: const Padding(
            padding: EdgeInsets.only(left: 8.0),
            child: Icon(
              Icons.admin_panel_settings, // Icône d'administrateur
              size: 30,
            ),
          ),
        ),
      ],
    );
  }
}

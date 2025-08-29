import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'PaymentPage.dart';

/// -------------------------------
/// PAGE DES NOTIFICATIONS (VENDEUR)
/// -------------------------------
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<dynamic> notifications = [];

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString("username");

    final response = await http.get(
      Uri.parse("http://127.0.0.1:8080/api/all-notifications/"),
    );

    if (response.statusCode == 200) {
      List<dynamic> allNotifs = json.decode(response.body);

      setState(() {
        if (username != null) {
          notifications = allNotifs
              .where((notif) => notif["receiver"] == username)
              .toList();
        } else {
          notifications = allNotifs;
        }
      });
    } else {
      print('❌ Erreur lors de la récupération des notifications: ${response.statusCode}');
    }
  }

  Future<void> _updateNotificationStatus(
      int notifId, String status, String receiver, int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final seller = prefs.getString("username");
    if (seller == null) return;

    // Update de la notification
    await http.put(
      Uri.parse("http://127.0.0.1:8080/api/notifications/$notifId/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": status}),
    );

    // Envoi d’une nouvelle notification à l’acheteur
    String message = (status == "accepted")
        ? "Votre demande a été acceptée 🎉, vous pouvez payer maintenant."
        : "Votre demande d’achat a été refusée ❌.";

    await http.post(
      Uri.parse("http://127.0.0.1:8080/api/notifications/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "sender": seller,
        "receiver": receiver,
        "message": message,
        "related_product": productId,
        "status": status,
      }),
    );

    fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Notifications (Vendeur)"),
      ),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(notif["message"]),
              subtitle: Text(
                  "De: ${notif["sender"]} | À: ${notif["receiver"]} | Statut: ${notif["status"]}"),
              onTap: () async {
                if (notif["status"] == "accepted") {
                  // Ouvre la page de paiement
                  final prefs = await SharedPreferences.getInstance();
                  final seller = prefs.getString("username") ?? "";

                  // Crée le paiement via ton backend
                  final response = await http.post(
                    Uri.parse("http://127.0.0.1:8080/api/create-monetbil-payment/"),
                    headers: {"Content-Type": "application/json"},
                    body: jsonEncode({
                      "product_id": notif["related_product"],
                      "amount": 1000, // ou dynamique
                      "buyer": notif["sender"],
                    }),
                  );

                  if (response.statusCode == 200) {
                    final data = jsonDecode(response.body);
                    final widgetUrl = data["widget_url"];

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentPage(paymentUrl: widgetUrl),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Erreur lors de la création du paiement.")),
                    );
                  }
                }
              },
              trailing: notif["status"] == "pending"
                  ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () {
                      _updateNotificationStatus(
                        int.parse(notif["id"].toString()),
                        "accepted",
                        notif["sender"],
                        int.parse(notif["related_product"].toString()),
                      );
                    },
                    child: const Text("Accepter", style: TextStyle(color: Colors.green)),
                  ),
                  TextButton(
                    onPressed: () {
                      _updateNotificationStatus(
                        int.parse(notif["id"].toString()),
                        "rejected",
                        notif["sender"],
                        int.parse(notif["related_product"].toString()),
                      );
                    },
                    child: const Text("Refuser", style: TextStyle(color: Colors.red)),
                  ),
                ],
              )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// ---------------------------------
/// PAGE DES NOTIFICATIONS (ACHETEUR)
/// ---------------------------------
class BuyerNotificationsPage extends StatefulWidget {
  const BuyerNotificationsPage({super.key});

  @override
  State<BuyerNotificationsPage> createState() => _BuyerNotificationsPageState();
}

class _BuyerNotificationsPageState extends State<BuyerNotificationsPage> {
  List<dynamic> notifications = [];

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString("username");

    final response = await http.get(
      Uri.parse("http://127.0.0.1:8080/api/all-notifications/"),
    );

    if (response.statusCode == 200) {
      List<dynamic> allNotifs = json.decode(response.body);

      setState(() {
        if (username != null) {
          notifications = allNotifs
              .where((notif) => notif["receiver"] == username)
              .toList();
        } else {
          notifications = allNotifs;
        }
      });
    } else {
      print('❌ Erreur lors de la récupération des notifications: ${response.statusCode}');
    }
  }

  Future<void> _sendPaymentConfirmation(
      int notifId, int productId, String seller) async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString("username");
    if (username == null) return;

    await http.put(
      Uri.parse("http://127.0.0.1:8080/api/notifications/$notifId/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "paid"}),
    );

    await http.post(
      Uri.parse("http://127.0.0.1:8080/api/notifications/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "sender": username,
        "receiver": seller,
        "message":
        "L’acheteur a payé ✅. Veuillez livrer le produit #$productId.",
        "related_product": productId,
        "status": "delivery_pending",
      }),
    );

    fetchNotifications();
  }

  Future<void> _confirmReception(
      int notifId, int productId, String admin) async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString("username");
    if (username == null) return;

    await http.put(
      Uri.parse("http://127.0.0.1:8080/api/notifications/$notifId/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "received"}),
    );

    await http.post(
      Uri.parse("http://127.0.0.1:8080/api/notifications/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "sender": username,
        "receiver": admin,
        "message":
        "⚠️ L’acheteur a confirmé la réception du produit #$productId. Veuillez payer le vendeur.",
        "related_product": productId,
        "status": "release_payment",
      }),
    );

    fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Notifications (Acheteur)"),
      ),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];

          Widget? action;
          if (notif["status"] == "accepted") {
            action = ElevatedButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final username = prefs.getString("username");
                if (username == null) return;

                // Crée le paiement via backend
                final response = await http.post(
                  Uri.parse("http://127.0.0.1:8080/api/create-monetbil-payment/"),
                  headers: {"Content-Type": "application/json"},
                  body: jsonEncode({
                    "product_id": notif["related_product"],
                    "amount": 1000,
                    "buyer": username,
                  }),
                );

                if (response.statusCode == 200) {
                  final data = jsonDecode(response.body);
                  final widgetUrl = data["widget_url"];

                  // Ouvre PaymentPage
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentPage(paymentUrl: widgetUrl),
                    ),
                  );

                  // Update notification
                  _sendPaymentConfirmation(
                    int.parse(notif["id"].toString()),
                    int.parse(notif["related_product"].toString()),
                    notif["sender"],
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Erreur lors de la création du paiement.")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("Payer"),
            );
          } else if (notif["status"] == "delivery_done") {
            action = ElevatedButton(
              onPressed: () {
                _confirmReception(
                  int.parse(notif["id"].toString()),
                  int.parse(notif["related_product"].toString()),
                  "admin",
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text("Valider réception"),
            );
          }

          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(notif["message"]),
              subtitle: Text(
                  "De: ${notif["sender"]} | À: ${notif["receiver"]} | Statut: ${notif["status"]}"),
              trailing: action,
            ),
          );
        },
      ),
    );
  }
}

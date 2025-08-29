import 'package:essay/dashboard/models/enums/transaction_type.dart';
import 'package:essay/dashboard/models/expense.dart';
import 'package:essay/dashboard/models/transaction.dart';
import 'package:essay/dashboard/styles/styles.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Assurez-vous que ces imports sont corrects et que les fichiers existent


class MockData {
  static Future<List<BarChartGroupData>> getBarChartItems(Color color, {double width = 20}) async {
    // Récupérer les données depuis le backend
    final response = await http.get(Uri.parse('http://10.0.0.53:8080/api/admin/dashboard/'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data.map<BarChartGroupData>((item) {
        return makeGroupData(item['x'], item['y1'].toDouble(), color, width);
      }).toList();
    } else {
      // Retourner une liste vide ou gérer l'erreur
      return [];
    }
  }

  static BarChartGroupData makeGroupData(int x, double y1, Color barColor, double width) {
    return BarChartGroupData(
      barsSpace: 1,
      x: x,
      barRods: [
        BarChartRodData(
          toY: y1,
          color: barColor,
          width: width,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
      ],
    );
  }

  static Future<List<Transaction>> getTransactions() async {
    // Récupérer les transactions depuis le backend
    final response = await http.get(Uri.parse('http://10.0.0.53:8080/api/admin/dashboard/'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data.isNotEmpty) {
        return data.map<Transaction>((item) {
          return Transaction(
            item['id'].toString(),
            item['description'],
            DateTime.parse(item['date']),
            item['amount'].toDouble(),
            item['type'] == 'outgoing' ? TransactionType.outgoing : TransactionType.incoming,
            item['image_url'],
          );
        }).toList();
      } else {
        // Retourner une liste vide ou un message indiquant qu'il n'y a pas de transactions
        return [];
      }
    } else {
      // Gérer l'erreur
      throw Exception('Failed to load transactions');
    }
  }

  static Future<List<Expense>> getOtherExpenses() async {
    // Récupérer les dépenses depuis le backend
    final response = await http.get(Uri.parse('http://10.0.0.53:8080/api/admin/dashboard/'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data.map<Expense>((item) {
        return Expense(
          color: _getColorFromString(item['color']),
          expenseName: item['expenseName'],
          expensePercentage: item['expensePercentage'],
        );
      }).toList();
    } else {
      // Gérer l'erreur
      throw Exception('Failed to load expenses');
    }
  }

  static Color _getColorFromString(String color) {
    // Convertir la chaîne de caractères en couleur
    // Cela dépend de la façon dont vous stockez les couleurs dans votre backend
    // Exemple simple, vous devrez adapter cela selon vos besoins
    switch (color) {
      case 'blue':
        return Styles.defaultBlueColor;
      case 'red':
        return Styles.defaultRedColor;
      case 'yellow':
        return Styles.defaultYellowColor;
      default:
        return Colors.black;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:essay/dashboard/styles/styles.dart';
import 'package:essay/dashboard/widgets/bar_chart_with_title.dart';

class ExpenseIncomeCharts extends StatefulWidget {
  final String accessToken;

  const ExpenseIncomeCharts({Key? key, required this.accessToken}) : super(key: key);

  @override
  State<ExpenseIncomeCharts> createState() => _ExpenseIncomeChartsState();
}

class _ExpenseIncomeChartsState extends State<ExpenseIncomeCharts> {
  int salesCount = 0;
  int productsCount = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final salesResponse = await http.get(
        Uri.parse('http://10.0.0.53:8080/api/sales/count/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      final productsResponse = await http.get(
        Uri.parse('http://10.0.0.53:8080/api/products/count/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (salesResponse.statusCode == 200 && productsResponse.statusCode == 200) {
        setState(() {
          salesCount = json.decode(salesResponse.body)['count'];
          productsCount = json.decode(productsResponse.body)['count'];
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      // Gérer les erreurs ici, par exemple, afficher un message d'erreur
      print('Error fetching data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Row(
      children: [
        Flexible(
          child: BarChartWithTitle(
            title: "Ventes",
            amount: salesCount.toDouble(),
            barColor: Styles.defaultBlueColor,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: BarChartWithTitle(
            title: "Produits",
            amount: productsCount.toDouble(),
            barColor: Styles.defaultRedColor,
          ),
        ),
      ],
    );
  }
}

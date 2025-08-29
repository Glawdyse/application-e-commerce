import 'package:essay/dashboard/models/expense.dart' as model;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'package:essay/dashboard/styles/styles.dart';
import 'package:essay/dashboard/widgets/category_box.dart';
import 'package:essay/dashboard/widgets/expense_widget.dart';

class PieData {
  final double value;
  final Color color;

  PieData({required this.value, required this.color});
}

class Expense {
  final int color;
  final String expenseName;
  final double expensePercentage;

  Expense({
    required this.color,
    required this.expenseName,
    required this.expensePercentage,
  });
}

class StaticsByCategory extends StatefulWidget {
  final String accessToken;

  const StaticsByCategory({super.key, required this.accessToken});

  @override
  State<StaticsByCategory> createState() => _StaticsByCategoryState();
}
class _StaticsByCategoryState extends State<StaticsByCategory> {
  int touchedIndex = -1;
  List<model.Expense> otherExpenses = [
  ]; // Utilisez l'alias pour spécifier la classe correcte
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCategoryData();
  }

  Future<void> fetchCategoryData() async {
    try {
      // Simuler la récupération des données depuis le backend
      final response = await http.get(
        Uri.parse('http://10.0.0.53:8080/api/categories/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          otherExpenses = data.map((item) =>
              model.Expense(
                color: _getColorFromString(item['color']),
                expenseName: item['category_name'],
                expensePercentage: item['percentage'].toDouble(),
              )).toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load category data');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching category data: $e');
    }
  }

  Color _getColorFromString(String color) {
    switch (color.toLowerCase()) {
      case 'blue':
        return Colors.blue;
      case 'red':
        return Colors.red;
      case 'yellow':
        return Colors.yellow;
      case 'green':
        return Colors.green;
      case 'purple':
        return Colors.purple;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: EdgeInsets.only(top: Styles.defaultPadding),
      child: CategoryBox(
        suffix: Container(),
        title: "Statistics by Category",
        children: [
          Expanded(
            child: _pieChart(
              otherExpenses
                  .map((e) =>
                  PieData(
                      value: e.expensePercentage, color: Color(e.color as int)))
                  .toList(),
            ),
          ),
          Expanded(
            child: _otherExpenses(otherExpenses),
          ),
        ],
      ),
    );
  }

  Widget _otherExpenses(List<model.Expense> otherExpenses) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: Styles.defaultLightWhiteColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListView(
        padding: const EdgeInsets.all(2),
        children: otherExpenses
            .map((model.Expense e) => ExpenseWidget(expense: e))
            .toList(),
      ),
    );
  }

  Widget _pieChart(List<PieData> data) {
    return SizedBox(
      height: 180,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Text(
              touchedIndex == -1
                  ? "100%"
                  : "${data[touchedIndex].value.toStringAsFixed(0)}%",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          PieChart(
            PieChartData(
              sections: data
                  .map(
                    (e) =>
                    PieChartSectionData(
                      color: e.color, // Utilisez directement e.color
                      value: e.value,
                      radius: touchedIndex == data.indexOf(e) ? 35.0 : 25.0,
                      title: '',
                    ),
              )
                  .toList(),
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex =
                        pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(
                show: false,
              ),
              sectionsSpace: 0,
              centerSpaceRadius: 50,
            ),
          ),
        ],
      ),
    );
  }
}


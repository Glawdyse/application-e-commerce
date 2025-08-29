import 'package:essay/dashboard/widgets/category_box.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart' as intl;

class Transaction {
  final String id;
  final String description;
  final DateTime date;
  final double amount;
  final String type;

  Transaction({
    required this.id,
    required this.description,
    required this.date,
    required this.amount,
    required this.type,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      description: json['description'],
      date: DateTime.parse(json['date']),
      amount: json['amount'].toDouble(),
      type: json['type'],
    );
  }
}

class LatestTransactions extends StatefulWidget {
  final String accessToken;

  const LatestTransactions({Key? key, required this.accessToken}) : super(key: key);

  @override
  State<LatestTransactions> createState() => _LatestTransactionsState();
}

class _LatestTransactionsState extends State<LatestTransactions> {
  List<Transaction> transactions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTransactions();
  }

  Future<void> fetchTransactions() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.0.53:8080/api/transactions/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer ${widget.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          transactions = data.map((item) => Transaction.fromJson(item)).toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load transactions');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching transactions: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Afficher uniquement les 4 dernières transactions
    final latestTransactions = transactions.length > 4
        ? transactions.sublist(transactions.length - 4)
        : transactions;

    return CategoryBox(
      title: "Latest Transactions",
      suffix: TextButton(
        child: Text(
          "See all",
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),
        onPressed: () {
          // Naviguer vers une page qui affiche toutes les transactions
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AllTransactionsPage(
                transactions: transactions,
              ),
            ),
          );
        },
      ),
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: latestTransactions.length,
            itemBuilder: (context, index) {
              var transaction = latestTransactions[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundImage: NetworkImage(
                              'https://via.placeholder.com/150',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              transaction.description,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        intl.DateFormat.MMMd().add_jm().format(transaction.date),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "ID: ${transaction.id}",
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          "\$${transaction.amount}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: transaction.type == 'incoming'
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class AllTransactionsPage extends StatelessWidget {
  final List<Transaction> transactions;

  const AllTransactionsPage({Key? key, required this.transactions}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Transactions'),
      ),
      body: ListView.builder(
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          var transaction = transactions[index];
          return ListTile(
            title: Text(transaction.description),
            subtitle: Text(intl.DateFormat.MMMd().add_jm().format(transaction.date)),
            trailing: Text("\$${transaction.amount}"),
          );
        },
      ),
    );
  }
}

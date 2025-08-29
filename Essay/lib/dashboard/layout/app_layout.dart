import 'package:essay/dashboard/layout/navigation_panel.dart';
import 'package:essay/dashboard/layout/top_app_bar.dart';
import 'package:essay/dashboard/responsive.dart';
import 'package:flutter/material.dart';

class AppLayout extends StatelessWidget {
  final Widget content;
  final String accessToken; // Ajoutez un paramètre pour le token d'accès

  const AppLayout({
    Key? key,
    required this.content,
    required this.accessToken, // Passez le token d'accès
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Responsive(
        mobile: Column(
          children: [
            TopAppBar(accessToken: accessToken), // Passez le token d'accès
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: content,
              ),
            ),
            NavigationPanel(
              axis: Axis.horizontal,
              accessToken: accessToken, // Passez le token d'accès
            ),
          ],
        ),
        desktop: Row(
          children: [
            NavigationPanel(
              axis: Axis.vertical,
              accessToken: accessToken, // Passez le token d'accès
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.only(right: 10.0, bottom: 20.0),
                child: Column(
                  children: [
                    SizedBox(
                      height: kToolbarHeight,
                      child: TopAppBar(accessToken: accessToken), // Passez le token d'accès
                    ),
                    Expanded(child: content),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

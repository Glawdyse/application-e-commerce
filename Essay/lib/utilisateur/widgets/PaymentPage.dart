import 'dart:io' show Platform, Process;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

/// Fonction utilitaire : ouvre l’URL selon la plateforme
Future<void> openPaymentUrl(BuildContext context, String url) async {
  try {
    final uri = Uri.parse(url);

    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', uri.toString()]);
    } else if (Platform.isLinux) {
      await Process.start('xdg-open', [uri.toString()]);
    } else if (Platform.isMacOS) {
      await Process.start('open', [uri.toString()]);
    } else {
      // 📱 Mobile ou autre → url_launcher
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Impossible d’ouvrir le paiement ❌")),
        );
      }
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    }
  }
}

class PaymentPage extends StatefulWidget {
  final String paymentUrl;

  const PaymentPage({super.key, required this.paymentUrl});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  WebViewController? _controller;

  @override
  void initState() {
    super.initState();

    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      // ⚡ Config WebView pour Android/iOS
      if (Platform.isAndroid) {
       /* WebViewPlatform.instance = AndroidWebView();*/
        WebViewPlatform.instance = WebKitWebViewPlatform();
      } else if (Platform.isIOS) {
        WebViewPlatform.instance = WebKitWebViewPlatform();
      }

      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (url) {
              debugPrint("✅ Page chargée : $url");
              if (url.contains("success")) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Paiement réussi 🎉")),
                );
              } else if (url.contains("cancel")) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Paiement annulé ❌")),
                );
              }
            },
          ),
        )
        ..loadRequest(Uri.parse(widget.paymentUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // ✅ Cas Web : bouton qui ouvre un nouvel onglet
      return Scaffold(
        appBar: AppBar(
          title: const Text("Paiement Monetbil"),
          backgroundColor: Colors.deepPurple,
        ),
        body: Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.open_in_browser),
            label: const Text("Ouvrir le paiement (Web)"),
            onPressed: () {
              launchUrl(
                Uri.parse(widget.paymentUrl),
                mode: LaunchMode.externalApplication,
              );
            },
          ),
        ),
      );
    } else if (Platform.isAndroid || Platform.isIOS) {
      // ✅ Cas Mobile : affichage direct dans WebView
      return Scaffold(
        appBar: AppBar(
          title: const Text("Paiement Monetbil"),
          backgroundColor: Colors.deepPurple,
        ),
        body: _controller == null
            ? const Center(child: CircularProgressIndicator())
            : WebViewWidget(controller: _controller!),
      );
    } else {
      // ✅ Cas Desktop : ouvre dans le navigateur par défaut
      return Scaffold(
        appBar: AppBar(
          title: const Text("Paiement Monetbil"),
          backgroundColor: Colors.deepPurple,
        ),
        body: Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.open_in_browser),
            label: const Text("Ouvrir le paiement (Desktop)"),
            onPressed: () async {
              await openPaymentUrl(context, widget.paymentUrl);
            },
          ),
        ),
      );
    }
  }
}

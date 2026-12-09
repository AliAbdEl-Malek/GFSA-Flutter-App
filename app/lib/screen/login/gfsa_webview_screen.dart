import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:logix_app/Constants.dart';

class GfsaWebViewScreen extends StatefulWidget {
  const GfsaWebViewScreen({super.key});

  @override
  State<GfsaWebViewScreen> createState() => _GfsaWebViewScreenState();
}

class _GfsaWebViewScreenState extends State<GfsaWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String _title = '';

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>?;
    final url = args?['url'] ?? 'https://www.gfsa.gov.sa';
    _title = args?['title'] ?? 'GFSA';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        backgroundColor: kColorsPrimary,
        foregroundColor: kColorsBackground,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Center(
              child: CircularProgressIndicator(
                color: kColorsPrimary,
              ),
            ),
        ],
      ),
    );
  }
}

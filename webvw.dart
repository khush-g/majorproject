import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Webvw extends StatelessWidget {
  final String url;

  Webvw({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final controller = WebViewController()
      ..loadRequest(Uri.parse(url));

    return Scaffold(
      appBar: AppBar(title: Text("Web View")),
      body: WebViewWidget(
        controller: controller,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../main.dart';

/// Displays Privacy Policy or Support in a WebView.
///
/// The page is loaded exclusively from a local HTML asset bundled inside the
/// APK, so it ALWAYS renders — fully offline, with no network request at all.
/// This guarantees Google Play reviewers (and users without internet) can
/// always read the Privacy Policy and Support pages, and it can never fail
/// with a "web page could not be loaded" error.
///
/// Text is forced to black on a white background regardless of the device's
/// dark-mode setting (injected CSS).
class WebScreen extends StatefulWidget {
  final String title;

  /// Path to the local Flutter asset to show (e.g. "assets/privacy_policy.html").
  final String localAsset;

  const WebScreen({
    super.key,
    required this.title,
    required this.localAsset,
  });

  @override
  State<WebScreen> createState() => _WebScreenState();
}

class _WebScreenState extends State<WebScreen> {
  late final WebViewController _controller;
  bool _loaded = false;

  static const String _forceLightCss = r'''
    (function(){
      var s=document.createElement('style');
      s.textContent='html,body{background:#ffffff!important;color:#000000!important;}'
        +'*{color:#000000!important;-webkit-text-fill-color:#000000!important;}'
        +'a{color:#0a58ca!important;}';
      document.head.appendChild(s);
    })();
  ''';

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) async {
          await _controller.runJavaScript(_forceLightCss);
          if (mounted) setState(() => _loaded = true);
        },
        // Keep navigation inside the bundled asset only. Any external link
        // (e.g. mailto or the live site) is prevented from replacing the
        // offline page, so it can never break into an error screen.
        onNavigationRequest: (request) {
          if (request.url.startsWith('file://') ||
              request.url.contains(widget.localAsset)) {
            return NavigationDecision.navigate;
          }
          return NavigationDecision.prevent;
        },
      ))
      ..loadFlutterAsset(widget.localAsset);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black),
          onPressed: () async {
            Navigator.of(context).pop();
            await applyImmersiveMode();
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (!_loaded)
            const Center(
              child: CircularProgressIndicator(color: Colors.black38),
            ),
        ],
      ),
    );
  }
}

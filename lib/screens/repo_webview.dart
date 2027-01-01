import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme/app_theme.dart';
import '../widgets/line_icon.dart';

/// Shows a GitHub page inside the app.
class RepoWebview extends StatefulWidget {
  const RepoWebview({super.key, required this.url});

  final String url;

  @override
  State<RepoWebview> createState() => _RepoWebviewState();
}

class _RepoWebviewState extends State<RepoWebview> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (mounted) setState(() => _progress = value);
          },
          onWebResourceError: (error) {
            if (mounted && (error.isForMainFrame ?? false)) {
              setState(() => _failed = true);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  void _retry() {
    setState(() {
      _failed = false;
      _progress = 0;
    });
    _controller.loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.paper,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Back to profile',
          onPressed: () => Navigator.maybePop(context),
          icon: LineIcon(LineIcons.back, size: 22, color: c.ink),
        ),
        title: Text(
          Uri.parse(widget.url).pathSegments.lastOrNull ?? 'GitHub',
          style: textStyle(17, 24, c.ink, weight: FontWeight.w500),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: _progress < 100 && !_failed
              ? LinearProgressIndicator(
                  value: _progress / 100,
                  minHeight: 2,
                  color: c.ink,
                  backgroundColor: c.line,
                  semanticsLabel: 'Loading page',
                )
              : const SizedBox(height: 2),
        ),
      ),
      body: _failed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "This page didn't load. Check your connection.",
                      textAlign: TextAlign.center,
                      style: textStyle(16, 24, c.muted),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _retry,
                      child: Text(
                        'Try again',
                        style: textStyle(
                          16,
                          24,
                          c.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : WebViewWidget(controller: _controller),
    );
  }
}

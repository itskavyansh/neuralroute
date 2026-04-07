import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class GlobeScreen extends StatefulWidget {
  const GlobeScreen({super.key});

  @override
  State<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends State<GlobeScreen> {
  WebViewController? _controller;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _initWebView();
    }
  }

  Future<void> _initWebView() async {
    try {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF060614))
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) => setState(() => _isLoading = true),
            onPageFinished: (_) => setState(() => _isLoading = false),
            onWebResourceError: (err) {
              // Only surface fatal errors (code != -1 is usually fine)
              if (err.errorCode != -1) {
                debugPrint('WebView error: ${err.description}');
              }
            },
          ),
        )
        // Allow mixed content & local storage (needed for Firebase SDK)
        ..addJavaScriptChannel(
          'FlutterBridge',
          onMessageReceived: (msg) {
            debugPrint('Globe → Flutter: ${msg.message}');
          },
        );

      // Load the globe HTML from bundled Flutter assets
      // This works on both Android and iOS
      await controller.loadFlutterAsset('web/globe/globe.html');

      if (mounted) {
        setState(() => _controller = controller);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    }
  }

  /// Call window.reroute() in the globe from Flutter
  Future<void> reroute(String shipmentId, List<Map<String, double>> path) async {
    if (_controller == null || kIsWeb) return;
    final pathJson = path
        .map((p) => '{"lat":${p['lat']},"lng":${p['lng']}}')
        .join(',');
    await _controller!.runJavaScript(
      'window.reroute && window.reroute("$shipmentId", [$pathJson]);',
    );
  }

  @override
  Widget build(BuildContext context) {
    // ── WEB ── use the platform-view iframe registered in main.dart
    if (kIsWeb) {
      return const HtmlElementView(viewType: 'globe-view');
    }

    // ── ERROR ──
    if (_errorMessage != null) {
      return _buildError(_errorMessage!);
    }

    // ── MOBILE / DESKTOP ──
    return Stack(
      children: [
        // WebView
        if (_controller != null)
          WebViewWidget(controller: _controller!)
        else
          Container(color: const Color(0xFF060614)),

        // Loading shimmer
        if (_isLoading || _controller == null)
          Container(
            color: const Color(0xFF060614),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Pulsing globe icon
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.7, end: 1.0),
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeInOut,
                    builder: (_, val, child) =>
                        Opacity(opacity: val, child: child),
                    child: Icon(
                      Icons.public,
                      size: 72,
                      color: Color(0xFF3a6fcc).withValues(alpha: 0.8),
                    ),
                    onEnd: () => setState(() {}),
                  ),
                  const SizedBox(height: 20),
                  const SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4a8fff)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Loading Globe...',
                    style: TextStyle(
                      color: Color(0xFF7faadd),
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Fetching deck.gl & world atlas',
                    style: TextStyle(
                      color: Color(0xFF445577).withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildError(String msg) {
    return Container(
      color: const Color(0xFF060614),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Color(0xFF994444), size: 52),
              const SizedBox(height: 16),
              const Text(
                'Globe Failed to Load',
                style: TextStyle(color: Color(0xFFcc6666), fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                msg,
                style: const TextStyle(color: Color(0xFF556688), fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a3a6a),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  setState(() { _errorMessage = null; _isLoading = true; });
                  _initWebView();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
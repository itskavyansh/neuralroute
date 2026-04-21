@JS()
library globe_screen;

import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:js/js.dart';

import '../services/automode_service.dart';
import '../models/automode_config.dart';
import '../models/automode_result.dart';
import '../widgets/auto_mode_sheet.dart';

// Conditional imports — dart:ui_web / dart:html only exist on web.
import 'globe_view_registry_stub.dart'
    if (dart.library.ui_web) 'globe_view_registry_web.dart';
import 'globe_html_overlay_stub.dart'
    if (dart.library.html) 'globe_html_overlay_web.dart';

@JS('highlightFlaggedShipments')
external void highlightFlaggedShipments(List<String> ids);

class GlobeScreen extends StatefulWidget {
  const GlobeScreen({super.key});

  @override
  State<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends State<GlobeScreen> {
  WebViewController? _controller;
  bool _isLoading = true;
  String? _errorMessage;

  AutoModeConfig? _currentConfig;
  StreamSubscription<AutoModeConfig>? _configSub;
  StreamSubscription<QuerySnapshot>? _shipmentSub;
  StreamSubscription<DocumentSnapshot>? _resultSub;
  StreamSubscription<dynamic>? _htmlBtnSub;

  final AutoModeService _autoModeService = AutoModeService();
  Set<String> processedReroutedIds = {};
  String? lastSimulationId;

  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      // Register HtmlElementView factory (pointer-events: none on the element).
      registerGlobeViewFactory();
      setState(() => _isLoading = false);

      // Listen for clicks on the HTML overlay button in index.html.
      _htmlBtnSub = listenAutoModeClicked(_openAutoModeSheet);
    } else {
      _initWebView();
    }

    // Listen for config changes to sync Firestore state → DOM button appearance.
    _configSub = _autoModeService.listenConfig().listen((config) {
      if (mounted) {
        setState(() => _currentConfig = config);
        if (kIsWeb) {
          updateAutoModeButton(isEnabled: config.isEnabled);
        }
      }
    });

    _shipmentSub = FirebaseFirestore.instance
        .collection('shipments')
        .where('status', isEqualTo: 'REROUTED')
        .snapshots()
        .listen((snapshot) {
      if (!mounted) return;
      for (final doc in snapshot.docs) {
        if (!processedReroutedIds.contains(doc.id)) {
          processedReroutedIds.add(doc.id);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('1 shipment auto-rerouted successfully'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }, onError: (e) {
      debugPrint('Firestore shipments listen error: $e');
    });

    _resultSub = FirebaseFirestore.instance
        .collection('system')
        .doc('automode_result')
        .snapshots()
        .listen((docSnapshot) {
      if (!mounted) return;
      if (docSnapshot.exists && docSnapshot.data() != null) {
        final data = docSnapshot.data()! as Map<String, dynamic>;
        final hashStr = data.toString();
        if (lastSimulationId != hashStr) {
          lastSimulationId = hashStr;
          final result = AutoModeResult.fromJson(data);
          _showSimulationResult(result);
        }
      }
    }, onError: (e) {
      debugPrint('Firestore tracking result listen error: $e');
    });
  }

  @override
  void dispose() {
    _htmlBtnSub?.cancel();
    _configSub?.cancel();
    _shipmentSub?.cancel();
    _resultSub?.cancel();
    super.dispose();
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
              if (err.errorCode != -1) {
                debugPrint('WebView error: ${err.description}');
              }
            },
          ),
        )
        ..addJavaScriptChannel(
          'FlutterBridge',
          onMessageReceived: (msg) {
            debugPrint('Globe → Flutter: ${msg.message}');
          },
        );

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

  Future<void> reroute(String shipmentId, List<Map<String, double>> path) async {
    if (_controller == null || kIsWeb) return;
    final pathJson = path
        .map((p) => '{"lat":${p['lat']},"lng":${p['lng']}}')
        .join(',');
    await _controller!.runJavaScript(
      'window.reroute && window.reroute("$shipmentId", [$pathJson]);',
    );
  }

  void _triggerHighlight(List<String> ids) {
    if (kIsWeb) {
      highlightFlaggedShipments(ids);
    } else if (_controller != null) {
      _controller!.runJavaScript(
        'window.highlightFlaggedShipments && window.highlightFlaggedShipments(${jsonEncode(ids)});',
      );
    }
  }

  void _showSimulationResult(AutoModeResult result) {
    final costFormatted = result.extraCost >= 1000
        ? '${(result.extraCost / 1000).toInt()},${(result.extraCost % 1000).toInt().toString().padLeft(3, '0')}'
        : result.extraCost.toInt().toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2D),
        title: const Text(
          'Auto Mode Summary',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${result.reroutedCount} shipments auto-rerouted\n'
          '${result.flaggedCount} flagged for review\n'
          'Avg delay saved: ${result.avgDelaySaved.toInt()} hrs\n'
          'Extra cost: \$$costFormatted',
          style: const TextStyle(color: Color(0xFFE0E0E0), fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK', style: TextStyle(color: Color(0xFF4a8fff))),
          ),
        ],
      ),
    );

    if (result.flaggedShipmentIds.isNotEmpty) {
      _triggerHighlight(result.flaggedShipmentIds);
    }
  }

  Future<void> _openAutoModeSheet() async {
    debugPrint('Auto Mode Clicked');
    if (_currentConfig == null) return;

    // Hide HTML overlay button so it doesn't block sheet interactions.
    if (kIsWeb) hideAutoModeButton();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AutoModeSheet(initialConfig: _currentConfig!),
    );

    // Restore button after sheet is dismissed.
    if (kIsWeb) showAutoModeButton();
  }

  @override
  Widget build(BuildContext context) {
    Widget globeWidget;

    if (kIsWeb) {
      // HtmlElementView renders the globe.
      // The HTML overlay button in index.html handles taps — bypasses WebGL blocking.
      globeWidget = const HtmlElementView(viewType: 'globe-view');
    } else if (_errorMessage != null) {
      globeWidget = _buildError(_errorMessage!);
    } else {
      globeWidget = Stack(
        children: [
          if (_controller != null)
            WebViewWidget(controller: _controller!)
          else
            Container(color: const Color(0xFF060614)),
          if (_isLoading || _controller == null) _buildLoadingShimmer(),
        ],
      );
    }

    if (kIsWeb) {
      // On web the button lives in the DOM (index.html) — no Flutter overlay needed.
      return globeWidget;
    }

    // On native, render the Flutter Auto Mode button in a Stack above WebView.
    return Stack(
      children: [
        globeWidget,
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildNativeAutoModeButton(),
            ),
          ),
        ),
      ],
    );
  }

  /// Flutter button — only used on native (Android/iOS).
  /// On web the button is the HTML element in index.html.
  Widget _buildNativeAutoModeButton() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('system')
          .doc('automode_config')
          .snapshots(),
      builder: (context, snapshot) {
        bool isEnabled = false;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          isEnabled = data?['isEnabled'] ?? false;
        }

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _openAutoModeSheet,
            borderRadius: BorderRadius.circular(30),
            splashColor: Colors.white24,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: isEnabled
                    ? const Color(0xFF2E8B57)
                    : const Color(0xFF404050),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: (isEnabled
                            ? const Color(0xFF2E8B57)
                            : Colors.black)
                        .withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.settings, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    isEnabled ? 'AUTO MODE ON' : 'AUTO MODE OFF',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingShimmer() {
    return Container(
      color: const Color(0xFF060614),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.7, end: 1.0),
              duration: const Duration(seconds: 1),
              curve: Curves.easeInOut,
              builder: (_, val, child) => Opacity(opacity: val, child: child),
              child: Icon(
                Icons.public,
                size: 72,
                color: const Color(0xFF3a6fcc).withValues(alpha: 0.8),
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
                color: const Color(0xFF445577).withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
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
              const Icon(Icons.error_outline,
                  color: Color(0xFF994444), size: 52),
              const SizedBox(height: 16),
              const Text(
                'Globe Failed to Load',
                style: TextStyle(
                    color: Color(0xFFcc6666),
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                msg,
                style:
                    const TextStyle(color: Color(0xFF556688), fontSize: 12),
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
                  setState(() {
                    _errorMessage = null;
                    _isLoading = true;
                  });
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
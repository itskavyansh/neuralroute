import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class GlobeScreen extends StatelessWidget {
  const GlobeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return Container(
        color: const Color(0xFF050510),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.public, size: 64, color: Color(0xFF3a5a9f)),
              SizedBox(height: 16),
              Text(
                '3D Globe is available on Web only',
                style: TextStyle(color: Color(0xFF7faadd), fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'Run with: flutter run -d chrome',
                style: TextStyle(color: Color(0xFF556688), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return const HtmlElementView(viewType: 'globe-view');
  }
}
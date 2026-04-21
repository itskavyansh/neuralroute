// I am replacing the dummy dashboard_screen.dart content with a proxy export/usage to make sure navigation works
import 'package:flutter/material.dart';
import 'impact_dashboard_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ImpactDashboardScreen();
  }
}
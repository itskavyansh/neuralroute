import 'package:flutter/material.dart';
import 'globe_screen.dart';
import 'copilot_screen.dart';
import 'dashboard_screen.dart';
import 'shipment_list_screen.dart';
import 'package:neuralroute_app/screens/copilot_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Removed const from the list initialization to avoid constructor errors if any screen is not const.
  final List<Widget> _screens = [
    const GlobeScreen(),
    const CopilotScreen(),
    const DashboardScreen(),
    const ShipmentListScreen(), 
  ];

  @override
  Widget build(BuildContext context) {
    print("HomeScreen rebuild triggered, currentIndex: \$_currentIndex");
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('NeuralRoute'),
      ),
      body: IndexedStack(
        // Use IndexedStack to preserve state between tabs, or just use _screens[_currentIndex]
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        // CRITICAL FIX: When items >= 4, Flutter defaults to "shifting" which hides tabs unless themed properly.
        // Forcing type to fixed ensures all 4 tabs are visible.
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.public),
            label: 'Globe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy),
            label: 'Co-Pilot',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'Shipments', // 🚀 NEW TAB
          ),
        ],
      ),
    );
  }
}
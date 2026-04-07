import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'web_globe_register_stub.dart'
    if (dart.library.html) 'web_globe_register_web.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register the globe-view platform view factory (no-op on non-web)
  registerGlobeView();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
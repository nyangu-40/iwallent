import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'landing_page.dart';
import 'login/login_controller.dart';
import 'registration/registration_controller.dart';

void main() async {
  // 1. Mandatory for all async main functions
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Wrap in a try-catch to see errors in the console
  try {
    await Firebase.initializeApp();
    print("Firebase Initialized Successfully");
  } catch (e) {
    print("Firebase Initialization Error: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'iWallet',
      // Starts with the Landing Page
      home: const LandingPage(),
      routes: {
        '/login': (context) => const LoginController(),
        '/register': (context) => const RegistrationController(),
      },
    );
  }
}

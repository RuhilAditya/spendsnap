/// # Splash Screen
/// 
/// Initial screen shown when app launches.
/// Determines whether to show Auth screen or Home screen based on login state.
/// 
/// **Functionality:**
/// - Displays SpendSnap logo with gradient background
/// - Waits 2 seconds for visual branding
/// - Checks Firebase authentication status
/// - Routes to appropriate screen:
///   - AuthScreen if user not logged in
///   - HomeScreen if user logged in
/// 
/// **User Experience:**
/// - First impression with branded logo
/// - Smooth transition to next screen
/// - Firebase initialization already complete (in main.dart)
/// - No user interaction needed
/// 
/// **Flow:**
/// App Start -> SplashScreen (2s) -> Auth or Home

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../auth/auth_screen.dart';
import '../home/home_screen.dart';
import '../../widgets/app_logo.dart';

/// Initial splash screen shown on app launch.
/// Checks authentication and routes to appropriate screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState
    extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(
      const Duration(seconds: 2),
          () {
        final user = FirebaseAuth
            .instance.currentUser;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => user == null
                ? const AuthScreen()
                : const HomeScreen(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF7C3AED), // Purple
              Color(0xFF4F46E5), // Indigo
              Color(0xFF6366F1), // Light Indigo
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Center(
          child: const SpendSnapLogo(
            size: 112,
            showLabel: true,
          ),
        ),
      ),
    );
  }
}
/// # Authentication Screen
/// 
/// Login and registration interface.
/// Handles user authentication via email/password or Google Sign-In.
/// 
/// **Features:**
/// - Toggle between Login and Sign Up modes
/// - Email and password text fields
/// - Firebase Authentication integration
/// - Google Sign-In option
/// - Loading indicator during auth
/// - Error message display
/// 
/// **Authentication Methods:**
/// 1. Email/Password: Traditional auth
/// 2. Google Sign-In: OAuth using Google account
/// 
/// **Validation:**
/// - Basic input validation
/// - Firebase error handling
/// - User feedback via SnackBar
/// 
/// **Navigation:**
/// - On success: Navigate to HomeScreen
/// - On failure: Show error message, stay on screen
/// 
/// **User Flow:**
/// - New user: Click "Sign Up" -> Create account -> Home
/// - Existing user: Click "Login" -> Enter credentials -> Home

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../home/home_screen.dart';
import '../../widgets/app_logo.dart';

/// Authentication screen for login and registration.
/// Supports email/password and Google Sign-In.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() =>
      _AuthScreenState();
}

class _AuthScreenState
    extends State<AuthScreen> {
  final emailController =
  TextEditingController();

  final passwordController =
  TextEditingController();

  bool isLogin = true;
  bool loading = false;

  /// Finalizes the login process by navigating to the HomeScreen.
  /// Uses pushReplacement to prevent the user from going back to the AuthScreen.
  Future<void> _completeLogin() async {
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
    );
  }

  /// Handles traditional Email/Password authentication.
  /// Determines whether to sign in or create a new user based on 'isLogin' state.
  Future<void> submit() async {
    try {
      setState(() {
        loading = true;
      });

      if (isLogin) {
        // Authenticate existing user with Firebase
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(
          email:
          emailController.text
              .trim(),
          password:
          passwordController
              .text
              .trim(),
        );
      } else {
        // Create a new account in Firebase Auth
        await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email:
          emailController.text
              .trim(),
          password:
          passwordController
              .text
              .trim(),
        );
      }

      await _completeLogin();
    } on FirebaseAuthException catch (e) {
      // Provide user-friendly error feedback from Firebase
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
          Text(e.message ??
              "Auth Error"),
        ),
      );
    }

    setState(() {
      loading = false;
    });
  }

  /// Implements Google Sign-In using OAuth 2.0.
  /// Requires 'google_sign_in' package and proper configuration in Firebase Console.
  Future<void> continueWithGoogle() async {
    try {
      setState(() {
        loading = true;
      });

      // 1. Trigger the Google Sign-In flow (shows account picker)
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return; // User cancelled the sign-in
      }

      // 2. Obtain auth details from the Google user
      final googleAuth = await googleUser.authentication;
      
      // 3. Create a Firebase credential using the tokens from Google
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Use the credential to sign in to Firebase
      await FirebaseAuth.instance.signInWithCredential(credential);
      await _completeLogin();
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Google sign-in failed")),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Google sign-in failed")),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding:
          const EdgeInsets.all(
              24),
          child: Column(
            children: [
              const SpendSnapLogo(size: 94, showLabel: true),

              const SizedBox(
                  height: 30),

              TextField(
                controller:
                emailController,
                decoration:
                const InputDecoration(
                  labelText:
                  "Email",
                  border:
                  OutlineInputBorder(),
                ),
              ),

              const SizedBox(
                  height: 15),

              TextField(
                controller:
                passwordController,
                obscureText: true,
                decoration:
                const InputDecoration(
                  labelText:
                  "Password",
                  border:
                  OutlineInputBorder(),
                ),
              ),

              const SizedBox(
                  height: 20),

              SizedBox(
                width:
                double.infinity,
                child:
                ElevatedButton(
                  onPressed:
                  loading
                      ? null
                      : submit,
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.green,
                    padding:
                    const EdgeInsets.all(
                        14),
                  ),
                  child: loading
                      ? const CircularProgressIndicator(
                    color: Colors
                        .white,
                  )
                      : Text(
                    isLogin
                        ? "Login"
                        : "Sign Up",
                  ),
                ),
              ),

              TextButton(
                onPressed: () {
                  setState(() {
                    isLogin =
                    !isLogin;
                  });
                },
                child: Text(
                  isLogin
                      ? "Create account"
                      : "Already have account?",
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: loading ? null : continueWithGoogle,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7C3AED),
                    side: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                    padding: const EdgeInsets.all(14),
                  ),
                  icon: const Icon(Icons.account_circle_outlined),
                  label: const Text("Continue with Google"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
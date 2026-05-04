import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../home/home_screen.dart';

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

  Future<void> submit() async {
    try {
      setState(() {
        loading = true;
      });

      if (isLogin) {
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

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
          const HomeScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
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
              const Icon(
                Icons.account_balance_wallet,
                size: 80,
                color: Colors.green,
              ),

              const SizedBox(
                  height: 15),

              const Text(
                "SpendSnap",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight:
                  FontWeight.bold,
                  color:
                  Colors.green,
                ),
              ),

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
            ],
          ),
        ),
      ),
    );
  }
}
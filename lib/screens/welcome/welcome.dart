import 'package:sorty/screens/welcome/sign_in.dart';
import 'package:sorty/screens/welcome/sign_up.dart';
import 'package:flutter/material.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool isSignUpForm = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(gradient: Figma.heroGradient, borderRadius: BorderRadius.circular(20)),
                  child: const Icon(Icons.checkroom, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 16),
                Semantics(header: true, child: Text('Welcome to Sorty', style: Figma.heading(30, weight: FontWeight.w700))),
                const SizedBox(height: 4),
                Text('by DreamStill', style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700)),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 4))],
                  ),
                  child: isSignUpForm ? const SignUpForm() : const SignInForm(),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => setState(() => isSignUpForm = !isSignUpForm),
                  child: Text(
                    isSignUpForm ? 'Already have an account? Sign In' : 'Need an account? Sign Up',
                    style: Figma.body(15, color: Figma.lavenderDark, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

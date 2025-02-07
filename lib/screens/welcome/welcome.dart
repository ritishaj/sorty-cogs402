import 'package:sorty/screens/welcome/sign_in.dart';
import 'package:sorty/screens/welcome/sign_up.dart';
import 'package:sorty/shared/styled_text.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
      backgroundColor: const Color.fromRGBO(243, 189, 126, 1),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Text('Welcome to Sorty',
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      color: const Color.fromRGBO(55, 27, 52, 1),
                      fontWeight: FontWeight.bold,
                    )),
                const SizedBox(height: 40),
                if (isSignUpForm) _buildAuthForm(isSignUp: true),
                if (!isSignUpForm) _buildAuthForm(isSignUp: false),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => setState(() => isSignUpForm = !isSignUpForm),
                  child: Text(
                    isSignUpForm
                        ? 'Already have an account? Sign In'
                        : 'Need an account? Sign Up',
                    style: GoogleFonts.poppins(
                        color: const Color.fromRGBO(55, 27, 52, 1),
                        fontWeight: FontWeight.w500),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthForm({required bool isSignUp}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: const Color.fromRGBO(55, 27, 52, 1), width: 2),
      ),
      child: Column(
        children: [
          isSignUp ? const SignUpForm() : const SignInForm(),
        ],
      ),
    );
  }
}

import 'package:sorty/screens/welcome/sign_in.dart';
import 'package:sorty/screens/welcome/sign_up.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/theme/app_colors.dart';

const Color dreamstillOrange = Color(0xFFD4762C);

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
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: dreamstillOrange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.eco, color: dreamstillOrange, size: 32),
                ),
                const SizedBox(height: 16),
                Text('Welcome to Sorty', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text('by Dreamstill', style: GoogleFonts.poppins(fontSize: 14, color: dreamstillOrange, fontWeight: FontWeight.w500)),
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
                    style: GoogleFonts.poppins(color: dreamstillOrange, fontWeight: FontWeight.w500, fontSize: 14),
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

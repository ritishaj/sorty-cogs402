import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/theme/app_colors.dart';

const Color dreamstillOrange = Color(0xFFD4762C);

class SignInForm extends StatefulWidget {
  const SignInForm({super.key});
  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorFeedback;
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Text('Welcome Back', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 24),
          _buildField(_emailController, 'Email', Icons.email_outlined, false,
              (v) => v == null || v.isEmpty ? 'Please enter your email' : null),
          const SizedBox(height: 14),
          _buildField(_passwordController, 'Password', Icons.lock_outline, true,
              (v) => v == null || v.isEmpty ? 'Please enter your password' : null),
          const SizedBox(height: 20),
          if (_errorFeedback != null)
            Container(
              width: double.infinity, padding: const EdgeInsets.all(10), margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Text(_errorFeedback!, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.error), textAlign: TextAlign.center),
            ),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _signIn,
              style: ElevatedButton.styleFrom(backgroundColor: dreamstillOrange, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text('Sign In', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String hint, IconData icon, bool obscure, String? Function(String?) validator) {
    return TextFormField(
      controller: ctrl, obscureText: obscure && !_showPassword, validator: validator,
      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint, hintStyle: GoogleFonts.poppins(color: AppColors.textTertiary),
        prefixIcon: Icon(icon, color: AppColors.textTertiary, size: 20),
        suffixIcon: !obscure
            ? null
            : IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textTertiary, size: 20),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
        filled: true, fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: dreamstillOrange, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorFeedback = null);
    try {
      final user = await AuthService.signIn(_emailController.text.trim(), _passwordController.text.trim());
      if (user != null) {
        if (context.mounted) Navigator.pop(context);
      } else {
        setState(() => _errorFeedback = 'Incorrect login credentials.');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _errorFeedback = AuthService.signInErrorMessage(e.code));
    } catch (_) {
      if (mounted) setState(() => _errorFeedback = AuthService.signInErrorMessage('unknown'));
    }
  }
}

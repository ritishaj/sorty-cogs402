import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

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
          Text('Welcome Back', style: Figma.heading(26, weight: FontWeight.w700)),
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
              decoration: BoxDecoration(color: const Color(0xFFFCE8E6), borderRadius: BorderRadius.circular(12)),
              child: Text(_errorFeedback!, style: Figma.body(14, color: const Color(0xFFB3261E), weight: FontWeight.w600), textAlign: TextAlign.center),
            ),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _signIn,
              style: ElevatedButton.styleFrom(backgroundColor: Figma.lavenderDark, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text('Sign In', style: Figma.body(17, color: Colors.white, weight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String hint, IconData icon, bool obscure, String? Function(String?) validator) {
    return TextFormField(
      controller: ctrl, obscureText: obscure && !_showPassword, validator: validator,
      style: Figma.body(16, color: Figma.ink),
      decoration: softInput(
        hint,
        icon: icon,
        suffix: !obscure
            ? null
            : IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Figma.inkSoft, size: 20),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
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

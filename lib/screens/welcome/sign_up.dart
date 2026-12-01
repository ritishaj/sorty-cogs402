import 'package:flutter/material.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});
  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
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
          Text('Create Account', style: Figma.heading(26, weight: FontWeight.w700)),
          const SizedBox(height: 24),
          _buildField(_emailController, 'Email', Icons.email_outlined, false,
              (v) => v == null || v.isEmpty ? 'Please enter your email' : null),
          const SizedBox(height: 14),
          _buildField(_passwordController, 'Password', Icons.lock_outline, true, (v) {
            if (v == null || v.isEmpty) return 'Please create a password';
            if (v.length < 8) return 'Password must be at least 8 characters';
            return null;
          }),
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
              onPressed: _signUp,
              style: ElevatedButton.styleFrom(backgroundColor: Figma.lavenderDark, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text('Sign Up', style: Figma.body(17, color: Colors.white, weight: FontWeight.w700)),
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

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorFeedback = null);
    try {
      await AuthService.signUp(_emailController.text.trim(), _passwordController.text.trim());
      if (context.mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      setState(() => _errorFeedback = e.toString().contains(']') ? e.toString().split(']')[1] : e.toString());
    }
  }
}

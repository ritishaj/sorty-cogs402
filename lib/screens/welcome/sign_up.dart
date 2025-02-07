import 'package:flutter/material.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/shared/styled_button.dart';
import 'package:sorty/shared/styled_text.dart';
import 'package:sorty/screens/profile_setup.dart';
import 'package:google_fonts/google_fonts.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _errorFeedback;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Text('Create Account',
              style: GoogleFonts.poppins(
                fontSize: 24,
                color: const Color.fromRGBO(55, 27, 52, 1),
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: 24),
          _buildInputField(
            controller: _emailController,
            label: 'Email',
            validator: (value) =>
                value?.isEmpty ?? true ? 'Please enter your email' : null,
          ),
          const SizedBox(height: 16),
          _buildInputField(
            controller: _passwordController,
            label: 'Password',
            obscureText: true,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Please create a password';
              if (value!.length < 8)
                return 'Password must be at least 8 characters';
              return null;
            },
          ),
          const SizedBox(height: 24),
          if (_errorFeedback != null)
            Center(
              child: Text(
                _errorFeedback!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          const SizedBox(height: 16),
          _buildAuthButton('Sign Up'),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    bool obscureText = false,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color.fromRGBO(55, 27, 52, 1)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide:
              BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide:
              BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide:
              BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide:
              BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildAuthButton(String text) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side:
              const BorderSide(color: Color.fromRGBO(55, 27, 52, 1), width: 2),
        ),
      ),
      onPressed: () async {
        if (_formKey.currentState!.validate()) {
          setState(() {
            _errorFeedback = null;
          });

          final email = _emailController.text.trim();
          final password = _passwordController.text.trim();

          try {
            await AuthService.signUp(email, password);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) => const ProfileSetupScreen(),
                ),
            );
          } catch (e) {
            setState(() {
              _errorFeedback = e.toString().split(']')[1];
            });
          }
        }
      },
      child: Text(text,
          style: GoogleFonts.poppins(
            color: const Color.fromRGBO(55, 27, 52, 1),
            fontWeight: FontWeight.bold,
          )),
    );
  }
}

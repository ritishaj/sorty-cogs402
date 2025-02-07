import 'package:flutter/material.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/shared/styled_button.dart';
import 'package:sorty/shared/styled_text.dart';
import 'package:google_fonts/google_fonts.dart';

class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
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
          Text('Welcome Back',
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
            validator: (value) =>
                value?.isEmpty ?? true ? 'Please enter your password' : null,
          ),
          const SizedBox(height: 24),
          if (_errorFeedback != null)
            Text(_errorFeedback!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          _buildAuthButton('Sign In'),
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
            final user = await AuthService.signIn(email, password);
            if (user != null) {
              Navigator.pop(context);
            } else {
              setState(() {
                _errorFeedback = 'Incorrect login credentials.';
              });
            }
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

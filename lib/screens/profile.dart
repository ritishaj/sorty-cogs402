import 'package:flutter/material.dart';
import 'package:sorty/models/app_user.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/shared/styled_button.dart';
import 'package:sorty/shared/styled_text.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const StyledAppBarText('Your Profile'),
        backgroundColor: Colors.blue[500],
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const StyledHeading('Profile'),
            const SizedBox(height: 16),

            // output user email here later#
            const StyledBodyText('Welcome to Sorty!'),
            StyledBodyText('Are you ready to start sorting, ${user.email}?'),
            const SizedBox(height: 16),

            StyledButton(
              onPressed: () {
                AuthService.signOut();
              } , 
              child: const StyledButtonText('Log out'),
            )
          ],
        ),
      ),
    );
  }
}
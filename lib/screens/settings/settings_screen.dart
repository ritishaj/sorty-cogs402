import 'package:flutter/material.dart';
import 'package:sorty/screens/settings/get_help_screen.dart';
import 'package:sorty/screens/settings/our_story_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/settings/terms_policies_screen.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/theme/figma.dart';

/// Settings, styled like Profile: serif heading, rounded pill rows.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Figma.ink),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          Text('Settings', style: Figma.heading(30)),
          const SizedBox(height: 18),
          _section('General'),
          _row(Icons.bar_chart_rounded, 'Your impact', 'Kg kept out of landfill, hangers freed', () => _open(context, const StatsScreen())),
          _row(Icons.auto_stories_outlined, 'Our story', 'Learn about DreamStill', () => _open(context, const OurStoryScreen())),
          _section('Support'),
          _row(Icons.help_outline_rounded, 'Get help', 'Contact us for support', () => _open(context, const GetHelpScreen())),
          _row(Icons.description_outlined, 'Terms & policies', 'Privacy and terms of service', () => _open(context, const TermsPoliciesScreen())),
          _section('Account'),
          _row(Icons.logout_rounded, 'Log out', 'Sign out of your account', () => _showLogoutDialog(context), color: Figma.pink),
          const SizedBox(height: 20),
          Center(child: Text('Sorty v1.0.0 · made by DreamStill', style: Figma.body(13, color: Figma.muted))),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 0, 8),
        child: Text(title, style: Figma.heading(20)),
      );

  Widget _row(IconData icon, String title, String subtitle, VoidCallback onTap, {Color color = Figma.cream}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: color,
        elevation: 1.5,
        shadowColor: Figma.shadow,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Icon(icon, size: 22, color: Figma.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: Figma.body(16, color: Figma.ink, weight: FontWeight.w600)),
                  Text(subtitle, style: Figma.body(13)),
                ]),
              ),
              const Icon(Icons.chevron_right, color: Figma.ink),
            ]),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Log out?', style: Figma.heading(22)),
        content: Text('You can sign back in any time.', style: Figma.body(15, color: Figma.ink)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: Figma.body(15, color: Figma.ink)),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Close Settings / Profile pages so the landing page shows after sign-out.
              Navigator.of(context).popUntil((route) => route.isFirst);
              AuthService.signOut();
            },
            style: FilledButton.styleFrom(backgroundColor: Figma.ink),
            child: Text('Log out', style: Figma.body(15, color: Colors.white, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

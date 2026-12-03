import 'package:flutter/material.dart';
import 'package:sorty/screens/settings/get_help_screen.dart';
import 'package:sorty/screens/settings/our_story_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/settings/terms_policies_screen.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/theme/figma.dart';
import 'package:sorty/widgets/soft_ui.dart';

/// Settings, laid out like `main`: big title, uppercase groups, white cards
/// with tinted icons.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Figma.page,
      appBar: pageAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const PageHeader('Settings', subtitle: 'Your impact, help and your account'),
          const GroupLabel('General'),
          _row(Icons.bar_chart_rounded, 'Your impact', 'Kg saved, hangers freed', const Color(0xFF4C8059),
              () => _open(context, const StatsScreen())),
          _row(Icons.auto_stories_outlined, 'Our story', 'Learn about DreamStill', Figma.lavenderDark, () => _open(context, const OurStoryScreen())),
          const GroupLabel('Support'),
          _row(Icons.help_outline_rounded, 'Get help', 'Contact us for support', const Color(0xFF4376BA), () => _open(context, const GetHelpScreen())),
          _row(Icons.description_outlined, 'Terms & policies', 'Privacy and terms of service', Figma.orangeText,
              () => _open(context, const TermsPoliciesScreen())),
          const GroupLabel('Account'),
          _row(Icons.logout_rounded, 'Log out', 'Sign out of your account', const Color(0xFFB3261E), () => _showLogoutDialog(context)),
          const SizedBox(height: 24),
          Center(child: Text('Sorty v1.0.0', style: Figma.body(13, color: Figma.muted))),
          const SizedBox(height: 2),
          Center(child: Text('Made with 💚 by DreamStill', style: Figma.body(13, color: Figma.muted))),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: LinkCard(icon: icon, title: title, subtitle: subtitle, color: color, onTap: onTap),
      );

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
              // The tab bar's pages sit inside the app's first page.
              Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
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

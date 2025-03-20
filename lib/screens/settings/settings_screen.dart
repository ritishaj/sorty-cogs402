import 'package:flutter/material.dart';
import 'package:sorty/screens/settings/terms_policies_screen.dart';
import 'package:sorty/screens/settings/get_help_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/settings/our_story_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(255, 243, 224, 1),
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(color: Color(0xFF2D2D2D)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2D2D2D)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2D2D),
              ),
            ),
            const SizedBox(height: 24),
            _buildSettingsCard(
              context,
              'Terms and Policies',
              Icons.description_outlined,
              'Learn about our terms of service and privacy policies',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TermsPoliciesScreen()),
              ),
              Colors.pink.shade200,
            ),
            const SizedBox(height: 16),
            _buildSettingsCard(
              context,
              'Get Help',
              Icons.help_outline,
              'Contact us for support or inquiries',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GetHelpScreen()),
              ),
              const Color.fromRGBO(243, 189, 126, 1),
            ),
            const SizedBox(height: 16),
            _buildSettingsCard(
              context,
              'Stats',
              Icons.bar_chart,
              'View your contribution to sustainability',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatsScreen()),
              ),
              Colors.pink.shade200,
            ),
            const SizedBox(height: 16),
            _buildSettingsCard(
              context,
              'Our Story',
              Icons.auto_stories,
              'Learn about DreamStill\'s journey',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OurStoryScreen()),
              ),
              const Color.fromRGBO(243, 189, 126, 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context,
    String title,
    IconData icon,
    String subtitle,
    VoidCallback onTap,
    Color backgroundColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: const Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D2D2D),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF2D2D2D),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Color(0xFF2D2D2D),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 
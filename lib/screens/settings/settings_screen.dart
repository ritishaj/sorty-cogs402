import 'package:sorty/screens/qr_check_in.dart';
import 'package:flutter/material.dart';
import 'package:sorty/screens/settings/terms_policies_screen.dart';
import 'package:sorty/screens/settings/get_help_screen.dart';
import 'package:sorty/screens/settings/stats_screen.dart';
import 'package:sorty/screens/settings/our_story_screen.dart';
import 'package:sorty/screens/admin_console.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sorty/services/auth_service.dart';
import 'package:sorty/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Manage your preferences',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 24),
              _buildSection('General', [
                _SettingsItem(
                  icon: Icons.bar_chart_rounded,
                  title: 'Your Impact',
                  subtitle: 'View sustainability stats',
                  color: AppColors.resell,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const StatsScreen())),
                ),
                _SettingsItem(
                  icon: Icons.auto_stories_rounded,
                  title: 'Our Story',
                  subtitle: 'Learn about DreamStill',
                  color: AppColors.primary,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const OurStoryScreen())),
                ),
              ]),
              const SizedBox(height: 20),
              _buildSection('Support', [
                _SettingsItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Get Help',
                  subtitle: 'Contact us for support',
                  color: AppColors.donate,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const GetHelpScreen())),
                ),
                _SettingsItem(
                  icon: Icons.description_outlined,
                  title: 'Terms & Policies',
                  subtitle: 'Privacy and terms of service',
                  color: AppColors.warning,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPoliciesScreen())),
                ),
              ]),
              const SizedBox(height: 20),
              _buildSection('Admin', [
                _SettingsItem(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'Admin Console',
                  subtitle: 'Manage events, challenges, facts',
                  color: AppColors.primary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminConsoleScreen())),
                ),
                _SettingsItem(
                  icon: Icons.qr_code_2_rounded,
                  title: 'Check-in QR codes',
                  subtitle: 'Demo codes for each drop-off spot',
                  color: AppColors.primary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PartnerCodesScreen())),
                ),
              ]),
              const SizedBox(height: 20),
              _buildSection('Account', [
                _SettingsItem(
                  icon: Icons.logout_rounded,
                  title: 'Log Out',
                  subtitle: 'Sign out of your account',
                  color: AppColors.error,
                  isDestructive: true,
                  onTap: () => _showLogoutDialog(context),
                ),
              ]),
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    Text(
                      'Sorty v1.0.0',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Made with 💚 by DreamStill',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<_SettingsItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textTertiary,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: List.generate(items.length, (index) {
              final item = items[index];
              return Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: item.onTap,
                      borderRadius: BorderRadius.circular(
                        index == 0 && index == items.length - 1
                            ? 16
                            : index == 0
                                ? 16
                                : index == items.length - 1
                                    ? 16
                                    : 0,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: item.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(item.icon,
                                  size: 20, color: item.color),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: item.isDestructive
                                          ? AppColors.error
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    item.subtitle,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: item.isDestructive
                                  ? AppColors.error.withValues(alpha: 0.5)
                                  : AppColors.textTertiary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (index < items.length - 1)
                    const Padding(
                      padding: EdgeInsets.only(left: 60),
                      child: Divider(height: 1, color: AppColors.divider),
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Log Out',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to log out?',
          style: GoogleFonts.poppins(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Close Settings / Profile pages so the landing page shows after sign-out.
              Navigator.of(context).popUntil((route) => route.isFirst);
              AuthService.signOut();
            },
            child: Text(
              'Log Out',
              style: GoogleFonts.poppins(
                  color: AppColors.error, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingsItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.isDestructive = false,
  });
}
